package service;

import dal.BehaviorTrackingDAO;
import dal.DBContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import model.Cart;
import model.Item;
import model.User;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Entry point for behavior telemetry. K5 model sessions are keyed by the persistent
 * visitor cookie and are independent of the authentication HttpSession.
 */
public final class BehaviorTrackingService {
    public static final String REQUEST_EVENT_ID_ATTRIBUTE = "behaviorEventId";
    private static final Logger LOGGER = Logger.getLogger(BehaviorTrackingService.class.getName());
    private static final ExecutorService VIEW_PREDICTION_EXECUTOR = Executors.newFixedThreadPool(2, runnable -> {
        Thread thread = new Thread(runnable, "behavior-k5-view-prediction");
        thread.setDaemon(true);
        return thread;
    });

    private BehaviorTrackingService() { }

    /** Stops background K5 prediction workers during Tomcat undeploy/redeploy. */
    public static void shutdown() {
        VIEW_PREDICTION_EXECUTOR.shutdown();
        try {
            if (!VIEW_PREDICTION_EXECUTOR.awaitTermination(5, TimeUnit.SECONDS)) {
                VIEW_PREDICTION_EXECUTOR.shutdownNow();
            }
        } catch (InterruptedException ex) {
            VIEW_PREDICTION_EXECUTOR.shutdownNow();
            Thread.currentThread().interrupt();
        }
    }

    /**
     * Compatibility no-op for any stale caller. Logout must not close a K5 behavior
     * session; the next canonical event starts a new session only after a >30-minute gap.
     */
    @Deprecated
    public static void closeCurrentSession(HttpSession ignored) {
        // Intentionally empty: authentication lifecycle is not behavior-session lifecycle.
    }

    public static boolean trackProductView(HttpServletRequest request, int productId) {
        // Persist the page-view event synchronously so a later cart action cannot
        // overtake it. Prediction itself runs on a bounded-purpose daemon pool.
        return trackEvent(request, "PRODUCT_VIEW", productId, null, null, null, null, true);
    }

    public static boolean trackAddToCart(HttpServletRequest request,
                                         int productId,
                                         int quantityAdded,
                                         Cart cart,
                                         String source) {
        BigDecimal cartValue = calculateCartValue(cart);
        boolean firstAttempt = trackEvent(request, "ADD_TO_CART", productId, null,
                Math.max(quantityAdded, 0), cartValue, source);
        if (firstAttempt) return true;

        // Reuse the exact same action ID once. If the event committed but the
        // prediction write failed, the DAO returns the existing session and the
        // coordinator retries the snapshot. If the event insert itself failed,
        // this is a bounded retry of that insert. No cart mutation happens here.
        return trackEvent(request, "ADD_TO_CART", productId, null,
                Math.max(quantityAdded, 0), cartValue, source);
    }

    public static boolean trackRemoveFromCart(HttpServletRequest request,
                                              int productId,
                                              int quantityRemoved,
                                              Cart cart,
                                              String source) {
        return trackEvent(request, "REMOVE_FROM_CART", productId, null,
                Math.max(quantityRemoved, 0), calculateCartValue(cart), source);
    }

    public static void trackCartView(HttpServletRequest request, Cart cart) {
        trackEvent(request, "CART_VIEW", null, null,
                countCartQuantity(cart), calculateCartValue(cart), null);
    }

    public static void trackCheckoutStart(HttpServletRequest request,
                                          int selectedQuantity,
                                          double selectedValue) {
        trackEvent(request, "CHECKOUT_START", null, null,
                Math.max(selectedQuantity, 0), money(selectedValue), null);
    }

    public static void trackPurchase(HttpServletRequest request,
                                     int orderId,
                                     int purchasedQuantity,
                                     double orderValue) {
        trackEvent(request, "PURCHASE", null, orderId,
                Math.max(purchasedQuantity, 0), money(orderValue), null);
    }

    public static boolean trackEvent(HttpServletRequest request,
                                     String eventType,
                                     Integer productId,
                                     Integer orderId,
                                     Integer quantity,
                                     BigDecimal cartValue,
                                     String eventData) {
        return trackEvent(request, eventType, productId, orderId, quantity, cartValue, eventData, false);
    }

    private static boolean trackEvent(HttpServletRequest request,
                                      String eventType,
                                      Integer productId,
                                      Integer orderId,
                                      Integer quantity,
                                      BigDecimal cartValue,
                                      String eventData,
                                      boolean asyncPrediction) {
        if (request == null) return false;

        try {
            Object visitorValue = request.getAttribute(
                    controller.BehaviorVisitorIdentityFilter.REQUEST_ATTRIBUTE);
            if (!(visitorValue instanceof String visitorKey) || visitorKey.isBlank()) {
                LOGGER.fine("Bỏ qua behavior event vì request không có persistent visitor identity hợp lệ.");
                return false;
            }
            try {
                visitorKey = UUID.fromString(visitorKey).toString();
            } catch (IllegalArgumentException invalidVisitorKey) {
                LOGGER.warning("Bỏ qua behavior event vì visitor cookie không hợp lệ.");
                return false;
            }

            Integer userId = currentUserId(request.getSession(false));
            String requestEventId = requestEventId(request, eventType, productId, orderId);
            if (isModelEvent(eventType) && requestEventId == null) {
                LOGGER.warning("Bỏ qua canonical behavior event vì thiếu behavior_event_id hợp lệ: " + eventType);
                return false;
            }

            Long sessionToPredict = null;
            boolean eventAccepted;
            try (BehaviorTrackingDAO dao = new BehaviorTrackingDAO()) {
                if (!dao.isTrackingSchemaAvailable()) {
                    LOGGER.warning("Behavior SVM TEST schema chưa sẵn sàng; bỏ qua tracking để không chặn website.");
                    return false;
                }

                if (isModelEvent(eventType)) {
                    BehaviorTrackingDAO.TrackResult result = dao.recordModelEvent(
                            visitorKey, userId, eventType, productId, orderId, quantity,
                            cartValue, eventData, requestEventId);
                    if (!result.success()) return false;

                    eventAccepted = true;
                    // PURCHASE is the session outcome/target, never a model input trigger.
                    // Re-run inference for duplicate/retried prefix events as well: the
                    // event may have committed before an earlier prediction failed.
                    if (isPredictablePrefixEvent(eventType) && result.sessionId() != null) {
                        sessionToPredict = result.sessionId();
                    }
                } else if (isAuxiliaryEvent(eventType)) {
                    eventAccepted = dao.recordAuxiliaryEvent(visitorKey, userId, eventType,
                            productId, orderId, quantity, cartValue, eventData, requestEventId);
                } else {
                    return false;
                }
            }

            if (!eventAccepted) return false;
            if (sessionToPredict != null) {
                if (asyncPrediction) {
                    final long targetSessionId = sessionToPredict;
                    try {
                        VIEW_PREDICTION_EXECUTOR.execute(() -> {
                            try {
                                // Page rendering must not wait for model inference or a transient
                                // prediction-store failure. Retry the same session snapshot a
                                // small bounded number of times; revision checks in the DAO
                                // reject stale results if a newer prefix event has arrived.
                                for (int attempt = 1; attempt <= 3; attempt++) {
                                    if (BehaviorSessionPredictionCoordinator.predictAndStore(targetSessionId)) {
                                        return;
                                    }
                                    if (attempt < 3) {
                                        try {
                                            Thread.sleep(100L * attempt);
                                        } catch (InterruptedException interrupted) {
                                            Thread.currentThread().interrupt();
                                            return;
                                        }
                                    }
                                }
                                LOGGER.fine("K5 PRODUCT_VIEW prediction remains pending after bounded retry; a later canonical event can refresh it.");
                            } finally {
                                // This executor thread is outside the servlet filter chain.
                                DBContext.releaseThreadConnection();
                            }
                        });
                    } catch (java.util.concurrent.RejectedExecutionException overloaded) {
                        // The event is already committed. Do not block page rendering;
                        // a later canonical event will attempt the current session again.
                        LOGGER.warning("K5 view-prediction queue is full; event was retained and the next canonical event may retry.");
                    }
                    return true;
                }
                return BehaviorSessionPredictionCoordinator.predictAndStore(sessionToPredict);
            }
            return true;
        } catch (Exception ex) {
            LOGGER.log(Level.WARNING,
                    "Behavior tracking gặp lỗi nhưng request chính vẫn tiếp tục: {0}", ex.getMessage());
            return false;
        }
    }

    private static Integer currentUserId(HttpSession session) {
        if (session == null) return null;
        Object account = session.getAttribute("acc");
        return account instanceof User user ? user.getUser_id() : null;
    }

    /**
     * Derives a stable key from one browser action. The same ID can be reused by AJAX,
     * browser fallback, or an explicit retry without changing the resulting DB key.
     */
    private static String requestEventId(HttpServletRequest request,
                                         String eventType,
                                         Integer productId,
                                         Integer orderId) {
        if ("PURCHASE".equals(eventType) && orderId != null && orderId > 0) {
            return "MODEL:PURCHASE:ORDER:" + orderId;
        }

        Object requestAttributeId = request.getAttribute(REQUEST_EVENT_ID_ATTRIBUTE);
        String actionId = requestAttributeId instanceof String value ? value : null;
        if (actionId == null || actionId.isBlank()) actionId = request.getHeader("X-Behavior-Event-Id");
        if (actionId == null || actionId.isBlank()) actionId = request.getParameter("behavior_event_id");
        if (actionId == null || actionId.isBlank()) return null;

        try {
            actionId = UUID.fromString(actionId.trim()).toString();
        } catch (IllegalArgumentException invalid) {
            LOGGER.fine("Bỏ qua idempotency key không phải UUID.");
            return null;
        }

        String type = eventType == null ? "UNKNOWN" : eventType;
        String product = productId == null ? "none" : productId.toString();
        String order = orderId == null ? "none" : orderId.toString();
        return (isModelEvent(eventType) ? "MODEL:" : "AUX:")
                + actionId + ":" + type + ":" + product + ":" + order;
    }

    private static boolean isModelEvent(String eventType) {
        return "PRODUCT_VIEW".equals(eventType)
                || "ADD_TO_CART".equals(eventType)
                || "PURCHASE".equals(eventType);
    }

    private static boolean isPredictablePrefixEvent(String eventType) {
        return "PRODUCT_VIEW".equals(eventType) || "ADD_TO_CART".equals(eventType);
    }

    private static boolean isAuxiliaryEvent(String eventType) {
        return "REMOVE_FROM_CART".equals(eventType)
                || "CART_VIEW".equals(eventType)
                || "CHECKOUT_START".equals(eventType);
    }

    private static int countCartQuantity(Cart cart) {
        if (cart == null || cart.getItems() == null) return 0;
        int total = 0;
        for (Item item : cart.getItems()) {
            if (item != null) total += Math.max(item.getQuantity(), 0);
        }
        return total;
    }

    private static BigDecimal calculateCartValue(Cart cart) {
        if (cart == null || cart.getItems() == null) {
            return BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        }
        double total = 0.0;
        for (Item item : cart.getItems()) {
            if (item == null || item.getProduct() == null) continue;
            double unitPrice = item.getPrice()
                    * (1 - item.getProduct().getDiscount_percent() / 100.0);
            total += unitPrice * item.getQuantity();
        }
        return money(total);
    }

    private static BigDecimal money(double value) {
        if (!Double.isFinite(value) || value < 0) value = 0;
        return BigDecimal.valueOf(value).setScale(2, RoundingMode.HALF_UP);
    }
}
