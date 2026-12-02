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

@WebServlet(name = "ProcessCartServlet", value = "/process-cart")
public class ProcessCartServlet extends HttpServlet {
    private static final String CART_ACTION_REGISTRY = AddToCartServlet.class.getName() + ".completedActions";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        final int productId;
        final int delta;
        final String actionId;
        try {
            productId = Integer.parseInt(request.getParameter("id"));
            delta = Integer.parseInt(request.getParameter("num"));
            actionId = normalizeActionId(request);
            if (productId <= 0 || (delta != -1 && delta != 1)) throw new IllegalArgumentException("invalid cart operation");
        } catch (RuntimeException invalid) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thao tác giỏ hàng không hợp lệ hoặc thiếu action ID.");
            return;
        }

        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("acc");
        Cart currentCart;
        CartActionRegistry.ActionSnapshot action;
        String fingerprint = "PROCESS_CART:QUANTITY:" + productId + ":" + delta;

        synchronized (session) {
            CartActionRegistry registry = registry(session);
            action = registry.inspectAction(actionId, fingerprint);
            if (action.status() == CartActionRegistry.Status.KEY_REUSED_FOR_DIFFERENT_PRODUCT) {
                response.sendError(HttpServletResponse.SC_CONFLICT, "Action ID đã được dùng cho thao tác khác.");
                return;
            }

            currentCart = (Cart) session.getAttribute("cart");
            if (currentCart == null) currentCart = new Cart();

            if (action.status() == CartActionRegistry.Status.NEW_ACTION) {
                Item existing = currentCart.getItemById(productId);
                if (existing == null) {
                    response.sendRedirect("cart");
                    return;
                }
                int oldQuantity = existing.getQuantity();
                int targetQuantity = oldQuantity + delta;
                String eventType = null;
                int eventQuantity = 0;
                String eventData = null;

                Cart updated = copyCart(currentCart);
                Item updatedItem = updated.getItemById(productId);

                if (targetQuantity <= 0) {
                    updated.removeItem(productId);
                    if (account != null) {
                        try (CartDAO dao = new CartDAO()) {
                            if (!dao.removeItemFromSql(account.getUser_id(), productId)) {
                                response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                                        "Không thể cập nhật giỏ hàng. Thao tác chưa được xác nhận.");
                                return;
                            }
                        }
                    }
                    eventType = "REMOVE_FROM_CART";
                    eventQuantity = oldQuantity;
                    eventData = "cart-quantity-to-zero";
                } else {
                    Product stockProduct;
                    try (ProductDAO dao = new ProductDAO()) {
                        stockProduct = dao.getProductById(productId);
                    }
                    int maxStock = stockProduct == null ? 0 : Math.max(0, stockProduct.getQuantity());
                    int appliedQuantity = Math.min(targetQuantity, maxStock);
                    if (appliedQuantity <= 0) {
                        session.setAttribute("errorMsg", "Sản phẩm hiện không còn tồn kho.");
                        response.sendRedirect("cart");
                        return;
                    }
                    updatedItem.setQuantity(appliedQuantity);
                    if (account != null) {
                        try (CartDAO dao = new CartDAO()) {
                            if (!dao.saveCartToDatabase(account.getUser_id(), updated)) {
                                response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                                        "Không thể cập nhật giỏ hàng. Thao tác chưa được xác nhận.");
                                return;
                            }
                        }
                    }
                    int appliedDelta = appliedQuantity - oldQuantity;
                    if (appliedDelta > 0) {
                        eventType = "ADD_TO_CART";
                        eventQuantity = appliedDelta;
                        eventData = appliedQuantity < targetQuantity ? "cart-plus-stock-cap" : "cart-plus";
                    } else if (appliedDelta < 0) {
                        eventType = "REMOVE_FROM_CART";
                        eventQuantity = -appliedDelta;
                        eventData = "cart-minus";
                    }
                    if (appliedQuantity < targetQuantity) {
                        session.setAttribute("errorMsg", "Số lượng sản phẩm trong kho chỉ còn " + maxStock + " cái!");
                    }
                }

                currentCart = updated;
                session.setAttribute("cart", currentCart);
                session.setAttribute("cartSize", currentCart.getItems().size());
                registry.markCompleted(actionId, fingerprint, eventType, eventQuantity, eventData);
                action = registry.inspectAction(actionId, fingerprint);
            }
        }

        replayBehaviorEvent(request, action, productId, currentCart);
        response.sendRedirect("cart");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        final int productId;
        final String actionId;
        try {
            productId = Integer.parseInt(request.getParameter("id"));
            actionId = normalizeActionId(request);
            if (productId <= 0) throw new IllegalArgumentException("invalid product id");
        } catch (RuntimeException invalid) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thao tác xóa sản phẩm không hợp lệ hoặc thiếu action ID.");
            return;
        }

        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("acc");
        Cart currentCart;
        CartActionRegistry.ActionSnapshot action;
        String fingerprint = "PROCESS_CART:REMOVE:" + productId;

        synchronized (session) {
            CartActionRegistry registry = registry(session);
            action = registry.inspectAction(actionId, fingerprint);
            if (action.status() == CartActionRegistry.Status.KEY_REUSED_FOR_DIFFERENT_PRODUCT) {
                response.sendError(HttpServletResponse.SC_CONFLICT, "Action ID đã được dùng cho thao tác khác.");
                return;
            }
            currentCart = (Cart) session.getAttribute("cart");
            if (currentCart == null) currentCart = new Cart();

            if (action.status() == CartActionRegistry.Status.NEW_ACTION) {
                Item removed = currentCart.getItemById(productId);
                if (removed == null) {
                    response.sendRedirect("cart");
                    return;
                }
                int removedQuantity = removed.getQuantity();
                Cart updated = copyCart(currentCart);
                updated.removeItem(productId);
                if (account != null) {
                    try (CartDAO dao = new CartDAO()) {
                        if (!dao.removeItemFromSql(account.getUser_id(), productId)) {
                            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                                    "Không thể xóa sản phẩm khỏi giỏ hàng. Thao tác chưa được xác nhận.");
                            return;
                        }
                    }
                }
                currentCart = updated;
                session.setAttribute("cart", currentCart);
                session.setAttribute("cartSize", currentCart.getItems().size());
                registry.markCompleted(actionId, fingerprint, "REMOVE_FROM_CART", removedQuantity, "cart-remove");
                action = registry.inspectAction(actionId, fingerprint);
            }
        }

        replayBehaviorEvent(request, action, productId, currentCart);
        response.sendRedirect("cart");
    }

    private void replayBehaviorEvent(HttpServletRequest request,
                                     CartActionRegistry.ActionSnapshot action,
                                     int productId,
                                     Cart cart) {
        if (action.eventType() == null || action.eventQuantity() <= 0) return;
        if ("ADD_TO_CART".equals(action.eventType())) {
            BehaviorTrackingService.trackAddToCart(request, productId,
                    action.eventQuantity(), cart, action.eventData());
        } else if ("REMOVE_FROM_CART".equals(action.eventType())) {
            BehaviorTrackingService.trackRemoveFromCart(request, productId,
                    action.eventQuantity(), cart, action.eventData());
        }
    }

    private CartActionRegistry registry(HttpSession session) {
        CartActionRegistry registry = (CartActionRegistry) session.getAttribute(CART_ACTION_REGISTRY);
        if (registry == null) {
            registry = new CartActionRegistry();
            session.setAttribute(CART_ACTION_REGISTRY, registry);
        }
        return registry;
    }

    private String normalizeActionId(HttpServletRequest request) {
        String raw = request.getHeader("X-Cart-Action-Id");
        if (raw == null || raw.isBlank()) raw = request.getParameter("behavior_event_id");
        return UUID.fromString(raw == null ? "" : raw.trim()).toString();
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
