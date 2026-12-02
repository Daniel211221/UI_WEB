package controller;

import dal.CartDAO;
import dal.ProductDAO;
import model.Cart;
import model.Item;
import model.Product;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import service.BehaviorTrackingService;
import service.CartActionRegistry;

import java.io.IOException;
import java.util.UUID;

@WebServlet(name = "AddToCartServlet", value = "/add-to-cart")
public class AddToCartServlet extends HttpServlet {
    private static final String CART_ACTION_REGISTRY = AddToCartServlet.class.getName() + ".completedActions";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idRaw = request.getParameter("id");
        String action = request.getParameter("action");
        String actionId = request.getParameter("behavior_event_id");

        final int productId;
        final String normalizedActionId;
        try {
            productId = Integer.parseInt(idRaw);
            if (productId <= 0) throw new NumberFormatException("product id must be positive");
            normalizedActionId = UUID.fromString(actionId == null ? "" : actionId.trim()).toString();
        } catch (IllegalArgumentException invalid) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Thiếu hoặc sai product id / behavior_event_id. Hãy gửi lại thao tác với action ID mới.");
            return;
        }

        Product product;
        try (ProductDAO productDAO = new ProductDAO()) {
            product = productDAO.getProductById(productId);
        }
        if (product == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy sản phẩm.");
            return;
        }

        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("acc");
        Cart cart;
        boolean alreadyApplied;
        CartActionRegistry.ActionSnapshot actionSnapshot;

        // Synchronize the entire check -> copy -> persist -> publish -> mark sequence.
        // AJAX and its navigation fallback share the same HttpSession and same action ID.
        synchronized (session) {
            CartActionRegistry registry = (CartActionRegistry) session.getAttribute(CART_ACTION_REGISTRY);
            if (registry == null) {
                registry = new CartActionRegistry();
                session.setAttribute(CART_ACTION_REGISTRY, registry);
            }

            String fingerprint = "ADD_TO_CART:" + productId;
            actionSnapshot = registry.inspectAction(normalizedActionId, fingerprint);
            CartActionRegistry.Status status = actionSnapshot.status();
            if (status == CartActionRegistry.Status.KEY_REUSED_FOR_DIFFERENT_PRODUCT) {
                response.sendError(HttpServletResponse.SC_CONFLICT,
                        "Action ID đã được dùng cho một sản phẩm khác.");
                return;
            }

            alreadyApplied = status == CartActionRegistry.Status.ALREADY_COMPLETED;
            cart = (Cart) session.getAttribute("cart");
            if (cart == null) cart = new Cart();

            if (!alreadyApplied) {
                Cart updatedCart = copyCart(cart);
                updatedCart.addItem(new Item(product, 1, product.getPrice()));

                if (account != null) {
                    try (CartDAO cartDAO = new CartDAO()) {
                        if (!cartDAO.saveCartToDatabase(account.getUser_id(), updatedCart)) {
                            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                                    "Không thể lưu giỏ hàng. Thao tác chưa được xác nhận; có thể thử lại cùng action ID.");
                            return;
                        }
                    }
                }

                cart = updatedCart;
                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());
                registry.markCompleted(normalizedActionId, fingerprint,
                        "ADD_TO_CART", 1, "add-to-cart");
                actionSnapshot = registry.inspectAction(normalizedActionId, fingerprint);
            }
        }

        // Replay the exact telemetry payload from the first successful cart mutation.
        // This lets a same-ID browser retry recover a failed K5 event/prediction without
        // changing the cart or changing the event's quantity/source metadata.
        boolean behaviorReady = actionSnapshot.eventType() == null
                || BehaviorTrackingService.trackAddToCart(request, productId,
                    actionSnapshot.eventQuantity(), cart, actionSnapshot.eventData());
        if (!behaviorReady) {
            response.setHeader("X-Behavior-Tracking", "pending");
        } else {
            response.setHeader("X-Behavior-Tracking", "complete");
        }

        if ("ajax".equals(action)) {
            if (!behaviorReady) {
                // The cart mutation is already protected by actionId. The browser
                // can navigate to the same URL without action=ajax; that retry will
                // not increment the cart again and can retry the K5 prediction.
                response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                        "Cart action accepted; behavior prediction pending. Retry with the same action ID.");
                return;
            }
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("text/plain");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write(alreadyApplied ? "already-added" : "added");
        } else if ("buynow".equals(action)) {
            response.sendRedirect("cart");
        } else {
            response.sendRedirect("home");
        }
    }

    private Cart copyCart(Cart source) {
        Cart copy = new Cart();
        if (source == null || source.getItems() == null) return copy;
        for (Item item : source.getItems()) {
            if (item != null && item.getProduct() != null) {
                copy.addItem(new Item(item.getProduct(), item.getQuantity(), item.getPrice()));
            }
        }
        return copy;
    }
}
