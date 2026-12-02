package controller;

import dal.CartDAO;
import dal.OrderDAO;
import model.Cart;
import model.Item;
import model.User;
import utils.EmailUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import service.BehaviorTrackingService;

import java.io.IOException;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet(name = "CheckoutServlet", value = "/checkout")
public class CheckoutServlet extends HttpServlet {

    private static final String CHECKOUT_TOKENS_SESSION_KEY = "checkoutTokenRecords";
    private static final int MAX_RETAINED_CHECKOUT_TOKENS = 64;
    private static final long PENDING_TOKEN_TTL_MILLIS = 12L * 60L * 60L * 1000L;
    private static final long TERMINAL_TOKEN_TTL_MILLIS = 24L * 60L * 60L * 1000L;

    private enum CheckoutTokenStatus {
        PENDING,
        COMPLETED,
        INVALIDATED
    }

    /** Serializable because servlet containers may persist HttpSession attributes. */
    private static final class CheckoutTokenRecord implements Serializable {
        private static final long serialVersionUID = 1L;

        private CheckoutTokenStatus status;
        private long lastUpdatedAt;
        private int orderId;

        private CheckoutTokenRecord(long now) {
            this.status = CheckoutTokenStatus.PENDING;
            this.lastUpdatedAt = now;
            this.orderId = 0;
        }

        private void touch(long now) {
            this.lastUpdatedAt = now;
        }

        private void complete(int completedOrderId, long now) {
            this.status = CheckoutTokenStatus.COMPLETED;
            this.orderId = completedOrderId;
            this.lastUpdatedAt = now;
        }

        private void invalidate(long now) {
            this.status = CheckoutTokenStatus.INVALIDATED;
            this.lastUpdatedAt = now;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("cart");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String actionType = request.getParameter("action_type");

        if ("confirm_order".equals(actionType)) {
            // One Tomcat instance: serialize checkout requests belonging to this session.
            // The cart is read only after acquiring this lock.
            synchronized (session) {
                handleConfirmOrder(request, response, session);
            }
            return;
        }

        handleCheckoutStart(request, response, session);
    }

    private void handleConfirmOrder(HttpServletRequest request,
                                    HttpServletResponse response,
                                    HttpSession session) throws IOException {

        User account = (User) session.getAttribute("acc");
        if (account == null) {
            session.setAttribute("errorMsg", "Vui lòng đăng nhập trước khi đặt hàng.");
            response.sendRedirect("login");
            return;
        }

        String checkoutToken = request.getParameter("checkout_token");
        if (checkoutToken == null || checkoutToken.trim().isEmpty()) {
            rejectCheckout(session, response,
                    "Yêu cầu đặt hàng thiếu mã xác nhận. Vui lòng quay lại giỏ hàng.");
            return;
        }
        checkoutToken = checkoutToken.trim();

        long now = System.currentTimeMillis();
        LinkedHashMap<String, CheckoutTokenRecord> tokenRecords = getCheckoutTokenRecords(session);
        pruneCheckoutTokenRecords(tokenRecords, now);
        CheckoutTokenRecord tokenRecord = tokenRecords.get(checkoutToken);

        // A token is accepted only when it was issued into this exact HttpSession.
        if (tokenRecord == null) {
            rejectCheckout(session, response,
                    "Mã xác nhận không hợp lệ hoặc đã hết hạn. Vui lòng quay lại giỏ hàng.");
            return;
        }

        // Replays return the original order result and never repeat post-commit side effects.
        if (tokenRecord.status == CheckoutTokenStatus.COMPLETED) {
            tokenRecord.touch(System.currentTimeMillis());
            session.setAttribute(CHECKOUT_TOKENS_SESSION_KEY, tokenRecords);
            session.setAttribute("successMsg",
                    "Đơn hàng đã được xác nhận trước đó. Mã đơn: #" + tokenRecord.orderId);
            response.sendRedirect("home");
            return;
        }

        if (tokenRecord.status != CheckoutTokenStatus.PENDING) {
            rejectCheckout(session, response,
                    "Phiên thanh toán này không còn hiệu lực. Vui lòng kiểm tra lại giỏ hàng.");
            return;
        }
        tokenRecord.touch(now);

        String[] selectedIds = request.getParameterValues("selectedIds");
        Cart cart = (Cart) session.getAttribute("cart");
        if (cart == null || selectedIds == null || selectedIds.length == 0) {
            tokenRecord.invalidate(now);
            rejectCheckout(session, response,
                    "Giỏ hàng đã thay đổi hoặc không còn sản phẩm được chọn. Vui lòng kiểm tra lại.");
            return;
        }

        String fullname = request.getParameter("fullname");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String paymentMethod = request.getParameter("payment_method");

        List<Integer> idsToRemove = new ArrayList<>();
        List<Item> checkoutItems = new ArrayList<>();
        Cart checkoutCart = new Cart();
        double totalMoneyToPay = 0;

        // Re-read the session cart under the lock. A different checkout tab may
        // already have purchased and removed these products.
        for (String idStr : selectedIds) {
            final int productId;
            try {
                productId = Integer.parseInt(idStr);
            } catch (NumberFormatException invalidId) {
                continue;
            }

            Item item = cart.getItemById(productId);
            if (item != null && item.getProduct() != null) {
                idsToRemove.add(productId);
                checkoutItems.add(item);
                checkoutCart.addItem(item);

                double itemPrice = item.getPrice()
                        * (1 - item.getProduct().getDiscount_percent() / 100.0);
                totalMoneyToPay += itemPrice * item.getQuantity();
            }
        }

        if (checkoutItems.isEmpty()) {
            // A second tab with a different token reaches this branch after the
            // first tab has emptied the shared cart. Invalidate this stale token.
            tokenRecord.invalidate(System.currentTimeMillis());
            session.setAttribute("errorMsg",
                    "Không còn sản phẩm hợp lệ trong giỏ hàng. Có thể đơn hàng đã được đặt ở tab khác.");
            response.sendRedirect("cart");
            return;
        }

        int generatedOrderId;
        try {
            OrderDAO orderDAO = new OrderDAO();
            generatedOrderId = orderDAO.addOrder(
                    account,
                    checkoutItems,
                    totalMoneyToPay,
                    address,
                    paymentMethod
            );
        } catch (Exception orderError) {
            orderError.printStackTrace();
            generatedOrderId = 0;
        }

        if (generatedOrderId <= 0) {
            // Keep the token PENDING so the customer can retry after a failed
            // transaction (OrderDAO returns 0 when its transaction fails).
            session.setAttribute(
                    "errorMsg",
                    "Đặt hàng thất bại. Có thể tồn kho vừa thay đổi, vui lòng kiểm tra giỏ hàng và thử lại."
            );
            response.sendRedirect("cart");
            return;
        }

        // addOrder returns a positive ID only after its Orders + OrderDetails
        // transaction has committed. Persist COMPLETED before any fallible side effect.
        tokenRecord.complete(generatedOrderId, System.currentTimeMillis());
        session.setAttribute(CHECKOUT_TOKENS_SESSION_KEY, tokenRecords);

        // Clear the in-session cart first, then attempt each persistent cart-row
        // deletion independently. Tracking/email failures cannot skip this step.
        try {
            removePurchasedItemsFromCart(session, cart, idsToRemove, account.getUser_id());
        } catch (Exception cartCleanupError) {
            cartCleanupError.printStackTrace();
            // At minimum, publish the in-memory cart object and its current size.
            session.setAttribute("cart", cart);
            session.setAttribute("cartSize", cart.getItems().size());
        }

        int purchasedQuantity = 0;
        for (Item purchasedItem : checkoutItems) {
            purchasedQuantity += purchasedItem.getQuantity();
        }

        // PURCHASE remains strictly post-COMMIT and is isolated from cart cleanup.
        try {
            BehaviorTrackingService.trackPurchase(
                    request,
                    generatedOrderId,
                    purchasedQuantity,
                    totalMoneyToPay
            );
        } catch (Exception trackingError) {
            System.err.println("Không ghi được Behavior PURCHASE cho order #"
                    + generatedOrderId + ": " + trackingError.getMessage());
        }

        // Email is also best-effort and runs only on the first successful request.
        try {
            if (account.getEmail() != null && !account.getEmail().trim().isEmpty()) {
                final int orderIdForEmail = generatedOrderId;
                final double finalTotalMoney = totalMoneyToPay;
                final User userForEmail = account;
                final Cart cartForEmail = checkoutCart;
                final String emailAddress = address;
                final String emailPaymentMethod = paymentMethod;

                userForEmail.setFullname(fullname);
                userForEmail.setPhone(phone);

                Thread emailThread = new Thread(() -> {
                    try {
                        EmailUtils.sendOrderEmail(
                                userForEmail,
                                cartForEmail,
                                orderIdForEmail,
                                emailAddress,
                                emailPaymentMethod,
                                finalTotalMoney
                        );
                    } catch (Exception emailError) {
                        System.err.println("Lỗi gửi mail cho order #"
                                + orderIdForEmail + ": " + emailError.getMessage());
                    }
                });
                emailThread.start();
            }
        } catch (Exception emailStartError) {
            System.err.println("Không khởi chạy được email cho order #"
                    + generatedOrderId + ": " + emailStartError.getMessage());
        }

        session.setAttribute(
                "successMsg",
                "Chúc mừng! Bạn đã đặt hàng thành công. Mã đơn: #" + generatedOrderId
        );
        response.sendRedirect("home");
    }

    private void handleCheckoutStart(HttpServletRequest request,
                                     HttpServletResponse response,
                                     HttpSession session) throws ServletException, IOException {
        String[] selectedIds = request.getParameterValues("selectedIds");
        List<Item> checkoutItems = new ArrayList<>();
        double totalMoneyToPay = 0;
        String checkoutToken;
        int selectedQuantity = 0;

        synchronized (session) {
            Cart cart = (Cart) session.getAttribute("cart");
            if (cart == null || selectedIds == null || selectedIds.length == 0) {
                response.sendRedirect("cart");
                return;
            }

            for (String idStr : selectedIds) {
                final int productId;
                try {
                    productId = Integer.parseInt(idStr);
                } catch (NumberFormatException invalidId) {
                    continue;
                }

                Item item = cart.getItemById(productId);
                if (item != null && item.getProduct() != null) {
                    checkoutItems.add(item);
                    double itemPrice = item.getPrice()
                            * (1 - item.getProduct().getDiscount_percent() / 100.0);
                    totalMoneyToPay += itemPrice * item.getQuantity();
                }
            }

            if (checkoutItems.isEmpty()) {
                response.sendRedirect("cart");
                return;
            }

            for (Item checkoutItem : checkoutItems) {
                selectedQuantity += checkoutItem.getQuantity();
            }

            checkoutToken = issueCheckoutToken(session);
            request.setAttribute("checkoutItems", checkoutItems);
            request.setAttribute("selectedIds", selectedIds);
            request.setAttribute("totalMoneyToPay", totalMoneyToPay);
            request.setAttribute("checkoutToken", checkoutToken);
        }

        // User chose products and reached the payment step. Tracking is best-effort
        // so a tracking outage does not prevent rendering the checkout form.
        try {
            BehaviorTrackingService.trackCheckoutStart(
                    request,
                    selectedQuantity,
                    totalMoneyToPay
            );
        } catch (Exception trackingError) {
            System.err.println("Không ghi được Behavior CHECKOUT_START: "
                    + trackingError.getMessage());
        }

        request.getRequestDispatcher("checkout.jsp").forward(request, response);
    }

    private LinkedHashMap<String, CheckoutTokenRecord> getCheckoutTokenRecords(HttpSession session) {
        Object existing = session.getAttribute(CHECKOUT_TOKENS_SESSION_KEY);
        if (existing instanceof LinkedHashMap<?, ?>) {
            @SuppressWarnings("unchecked")
            LinkedHashMap<String, CheckoutTokenRecord> records =
                    (LinkedHashMap<String, CheckoutTokenRecord>) existing;
            return records;
        }

        LinkedHashMap<String, CheckoutTokenRecord> records = new LinkedHashMap<>();
        session.setAttribute(CHECKOUT_TOKENS_SESSION_KEY, records);
        return records;
    }

    private String issueCheckoutToken(HttpSession session) {
        long now = System.currentTimeMillis();
        LinkedHashMap<String, CheckoutTokenRecord> records = getCheckoutTokenRecords(session);
        pruneCheckoutTokenRecords(records, now);

        String token = UUID.randomUUID().toString();
        records.put(token, new CheckoutTokenRecord(now));
        pruneCheckoutTokenRecords(records, now);
        session.setAttribute(CHECKOUT_TOKENS_SESSION_KEY, records);
        return token;
    }

    private void pruneCheckoutTokenRecords(LinkedHashMap<String, CheckoutTokenRecord> records,
                                           long now) {
        Iterator<Map.Entry<String, CheckoutTokenRecord>> iterator = records.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, CheckoutTokenRecord> entry = iterator.next();
            CheckoutTokenRecord record = entry.getValue();
            if (record == null) {
                iterator.remove();
                continue;
            }

            long ttl = record.status == CheckoutTokenStatus.PENDING
                    ? PENDING_TOKEN_TTL_MILLIS
                    : TERMINAL_TOKEN_TTL_MILLIS;
            if (now - record.lastUpdatedAt > ttl) {
                iterator.remove();
            }
        }

        // Soft cap: evict only terminal records. Never evict a live PENDING token
        // just because another checkout tab is still open. The map may temporarily
        // exceed the cap while more than the configured number of live tabs exist.
        while (records.size() > MAX_RETAINED_CHECKOUT_TOKENS) {
            String oldestTerminalToken = null;
            long oldestTerminalUpdate = Long.MAX_VALUE;
            for (Map.Entry<String, CheckoutTokenRecord> entry : records.entrySet()) {
                CheckoutTokenRecord record = entry.getValue();
                if (record == null) {
                    oldestTerminalToken = entry.getKey();
                    oldestTerminalUpdate = Long.MIN_VALUE;
                    break;
                }
                if (record.status != CheckoutTokenStatus.PENDING
                        && record.lastUpdatedAt < oldestTerminalUpdate) {
                    oldestTerminalToken = entry.getKey();
                    oldestTerminalUpdate = record.lastUpdatedAt;
                }
            }
            if (oldestTerminalToken == null) {
                break;
            }
            records.remove(oldestTerminalToken);
        }
    }

    private void removePurchasedItemsFromCart(HttpSession session,
                                              Cart cart,
                                              List<Integer> idsToRemove,
                                              int userId) {
        try {
            for (int productId : idsToRemove) {
                try {
                    cart.removeItem(productId);
                } catch (Exception removeError) {
                    System.err.println("Không xóa được product #" + productId
                            + " khỏi cart trong session: " + removeError.getMessage());
                }
            }
        } finally {
            session.setAttribute("cart", cart);
            session.setAttribute("cartSize", cart.getItems().size());
        }

        // CartDAO returns false on a SQL deletion failure; isolate each row so
        // one failed deletion does not prevent attempts for the remaining products.
        CartDAO cartDAO;
        try {
            cartDAO = new CartDAO();
        } catch (Exception daoError) {
            System.err.println("Không khởi tạo được CartDAO khi dọn giỏ sau order: "
                    + daoError.getMessage());
            return;
        }

        for (int productId : idsToRemove) {
            try {
                if (!cartDAO.removeItemFromSql(userId, productId)) {
                    System.err.println("Chưa xóa được product #" + productId
                            + " khỏi Cart trong SQL sau khi order đã commit.");
                }
            } catch (Exception sqlCleanupError) {
                System.err.println("Lỗi dọn Cart SQL cho product #" + productId
                        + ": " + sqlCleanupError.getMessage());
            }
        }
    }

    private void rejectCheckout(HttpSession session,
                                HttpServletResponse response,
                                String message) throws IOException {
        session.setAttribute("errorMsg", message);
        response.sendRedirect("cart");
    }
}
