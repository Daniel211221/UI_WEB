package service;

import dal.BehaviorTrackingDAO;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import model.Cart;
import model.Item;
import model.User;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Safe entry point for website behavior logging.
 * Tracking failures are logged but must never break normal shopping flows.
 */
public final class BehaviorTrackingService {
    private static final Logger LOGGER = Logger.getLogger(BehaviorTrackingService.class.getName());
    private static final String SESSION_KEY_ATTRIBUTE = "behaviorSessionKey";
    private static final String SESSION_LAST_ACTIVITY_ATTRIBUTE = "behaviorSessionLastActivityEpochMs";
    private static final long SESSION_TIMEOUT_MS = 30L * 60L * 1000L;

    private BehaviorTrackingService() {
    }

    /**
     * Close the current behavior session before the HTTP login session is invalidated.
     * Safe to call when the visitor did not generate any tracked behavior events.
     */
    public static void closeCurrentSession(HttpSession httpSession) {
        if (httpSession == null) {
            return;
        }
        Object keyValue = httpSession.getAttribute(SESSION_KEY_ATTRIBUTE);
        if (!(keyValue instanceof String sessionKey) || sessionKey.isBlank()) {
            return;
        }
        try {
            boolean closed = new BehaviorTrackingDAO().closeSessionByKey(sessionKey);
            if (!closed) {
                LOGGER.warning("Không thể đóng behavior session khi đăng xuất; website vẫn tiếp tục đăng xuất bình thường.");
            }
        } catch (Exception ex) {
            LOGGER.log(Level.WARNING,
                    "Đóng behavior session gặp lỗi nhưng không được chặn đăng xuất: {0}",
                    ex.getMessage());
        }
    }

    public static void trackProductView(HttpServletRequest request, int productId) {
        trackEvent(request, "PRODUCT_VIEW", productId, null, null, null, null);
    }

    public static void trackAddToCart(HttpServletRequest request,
                                      int productId,
                                      int quantityAdded,
                                      Cart cart,
                                      String source) {
        trackEvent(
                request,
                "ADD_TO_CART",
                productId,
                null,
                Math.max(quantityAdded, 0),
                calculateCartValue(cart),
                source
        );
    }

    public static void trackRemoveFromCart(HttpServletRequest request,
                                           int productId,
                                           int quantityRemoved,
                                           Cart cart,
                                           String source) {
        trackEvent(
                request,
                "REMOVE_FROM_CART",
                productId,
                null,
                Math.max(quantityRemoved, 0),
                calculateCartValue(cart),
                source
        );
    }

    public static void trackCartView(HttpServletRequest request, Cart cart) {
        trackEvent(
                request,
                "CART_VIEW",
                null,
                null,
                countCartQuantity(cart),
                calculateCartValue(cart),
                null
        );
    }

    public static void trackCheckoutStart(HttpServletRequest request,
                                          int selectedQuantity,
                                          double selectedValue) {
        trackEvent(
                request,
                "CHECKOUT_START",
                null,
                null,
                Math.max(selectedQuantity, 0),
                money(selectedValue),
                null
        );
    }

    public static void trackPurchase(HttpServletRequest request,
                                     int orderId,
                                     int purchasedQuantity,
                                     double orderValue) {
        trackEvent(
                request,
                "PURCHASE",
                null,
                orderId,
                Math.max(purchasedQuantity, 0),
                money(orderValue),
                null
        );
    }

    public static void trackEvent(HttpServletRequest request,
                                  String eventType,
                                  Integer productId,
                                  Integer orderId,
                                  Integer quantity,
                                  BigDecimal cartValue,
                                  String eventData) {
        if (request == null) {
            return;
        }

        try {
            HttpSession httpSession = request.getSession(true);
            String behaviorSessionKey = getOrCreateBehaviorSessionKey(httpSession);

            User loginUser = (User) httpSession.getAttribute("acc");
            Integer userId = loginUser == null ? null : loginUser.getUser_id();

            BehaviorTrackingDAO dao = new BehaviorTrackingDAO();
            if (!dao.isTrackingSchemaAvailable()) {
                LOGGER.warning("Behavior tracking schema chưa sẵn sàng; bỏ qua event để website vẫn hoạt động.");
                return;
            }

            Long sessionId = dao.getOrCreateSession(behaviorSessionKey, userId);
            if (sessionId == null) {
                return;
            }

            boolean recorded = dao.recordEvent(
                    sessionId, eventType, productId, orderId, quantity, cartValue, eventData
            );
            if (recorded && shouldRefreshPrediction(eventType)) {
                BehaviorSessionPredictionCoordinator.predictAndStoreAsync(sessionId);
            }
        } catch (Exception ex) {
            LOGGER.log(Level.WARNING,
                    "Behavior tracking gặp lỗi nhưng request chính vẫn tiếp tục: {0}",
                    ex.getMessage());
        }
    }

    private static String getOrCreateBehaviorSessionKey(HttpSession session) {
        long now = System.currentTimeMillis();
        Object existingKey = session.getAttribute(SESSION_KEY_ATTRIBUTE);
        Object previousActivity = session.getAttribute(SESSION_LAST_ACTIVITY_ATTRIBUTE);

        boolean expired = false;
        if (previousActivity instanceof Long previous) {
            expired = now - previous > SESSION_TIMEOUT_MS;
        }

        String key;
        if (!expired && existingKey instanceof String existing && !existing.isBlank()) {
            key = existing;
        } else {
            // If activity resumes after 30 minutes, explicitly close the previous
            // behavior row before assigning a fresh key. This keeps the inactivity
            // sessionization rule while making is_closed/ended_at accurate in SQL.
            if (expired && existingKey instanceof String previousKey && !previousKey.isBlank()) {
                try {
                    new BehaviorTrackingDAO().closeSessionByKey(previousKey);
                } catch (Exception ex) {
                    LOGGER.log(Level.WARNING,
                            "Không thể đóng behavior session đã hết hạn; tiếp tục mở phiên mới: {0}",
                            ex.getMessage());
                }
            }
            key = UUID.randomUUID().toString();
            session.setAttribute(SESSION_KEY_ATTRIBUTE, key);
        }

        // Keep website sessionization aligned with the Retailrocket preprocessing:
        // >30 minutes without tracked activity starts a new behavior session.
        session.setAttribute(SESSION_LAST_ACTIVITY_ATTRIBUTE, now);
        return key;
    }

    private static boolean shouldRefreshPrediction(String eventType) {
        // The v1 model consumes only view/add-to-cart features. PURCHASE is also
        // captured to store the final pre-purchase prediction for later evaluation.
        return "PRODUCT_VIEW".equals(eventType)
                || "ADD_TO_CART".equals(eventType)
                || "PURCHASE".equals(eventType);
    }

    private static int countCartQuantity(Cart cart) {
        if (cart == null || cart.getItems() == null) {
            return 0;
        }
        int total = 0;
        for (Item item : cart.getItems()) {
            if (item != null) {
                total += Math.max(item.getQuantity(), 0);
            }
        }
        return total;
    }

    private static BigDecimal calculateCartValue(Cart cart) {
        if (cart == null || cart.getItems() == null) {
            return BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        }

        double total = 0.0;
        for (Item item : cart.getItems()) {
            if (item == null || item.getProduct() == null) {
                continue;
            }
            double unitPrice = item.getPrice()
                    * (1 - item.getProduct().getDiscount_percent() / 100.0);
            total += unitPrice * item.getQuantity();
        }
        return money(total);
    }

    private static BigDecimal money(double value) {
        if (!Double.isFinite(value) || value < 0) {
            value = 0;
        }
        return BigDecimal.valueOf(value).setScale(2, RoundingMode.HALF_UP);
    }
}
