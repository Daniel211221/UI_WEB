package controller;

import dal.CartDAO;
import dal.OrderDAO; // Thêm OrderDAO nếu bạn có class tạo order trong DB
import model.Cart;
import model.Item;
import model.User;
import utils.EmailUtils; // 🔥 Import EmailUtils
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import service.BehaviorTrackingService;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "CheckoutServlet", value = "/checkout")
public class CheckoutServlet extends HttpServlet {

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
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc");

        String actionType = request.getParameter("action_type");
        String[] selectedIds = request.getParameterValues("selectedIds");

        // =========================================================================
        // BƯỚC 2: KHÁCH BẤM "XÁC NHẬN ĐẶT HÀNG" TRÊN TRANG CHECKOUT.JSP
        // =========================================================================
        if ("confirm_order".equals(actionType)) {
            if (account == null) {
                session.setAttribute("errorMsg", "Vui lòng đăng nhập trước khi đặt hàng.");
                response.sendRedirect("login");
                return;
            }

            if (cart != null && selectedIds != null && selectedIds.length > 0) {
                String fullname = request.getParameter("fullname");
                String phone = request.getParameter("phone");
                String address = request.getParameter("address");
                String paymentMethod = request.getParameter("payment_method");

                CartDAO cdao = new CartDAO();
                OrderDAO orderDAO = new OrderDAO();

                List<Integer> idsToRemove = new ArrayList<>();
                List<Item> checkoutItems = new ArrayList<>();
                Cart checkoutCart = new Cart();
                double totalMoneyToPay = 0;

                for (String idStr : selectedIds) {
                    int pId = Integer.parseInt(idStr);
                    Item item = cart.getItemById(pId);

                    if (item != null) {
                        idsToRemove.add(pId);
                        checkoutItems.add(item);
                        checkoutCart.addItem(item);

                        double itemPrice = item.getPrice()
                                * (1 - item.getProduct().getDiscount_percent() / 100.0);
                        totalMoneyToPay += itemPrice * item.getQuantity();
                    }
                }

                if (checkoutItems.isEmpty()) {
                    session.setAttribute("errorMsg", "Không có sản phẩm hợp lệ để đặt hàng.");
                    response.sendRedirect("cart");
                    return;
                }

                // Tạo đơn hàng THẬT. OrderDAO đồng thời trừ tồn kho trong cùng transaction.
                int generatedOrderId = orderDAO.addOrder(
                        account,
                        checkoutItems,
                        totalMoneyToPay,
                        address,
                        paymentMethod
                );

                if (generatedOrderId <= 0) {
                    session.setAttribute(
                            "errorMsg",
                            "Đặt hàng thất bại. Có thể tồn kho vừa thay đổi, vui lòng kiểm tra giỏ hàng và thử lại."
                    );
                    response.sendRedirect("cart");
                    return;
                }

                int purchasedQuantity = 0;
                for (Item purchasedItem : checkoutItems) {
                    purchasedQuantity += purchasedItem.getQuantity();
                }

                // PURCHASE chỉ được ghi sau khi Orders + OrderDetails đã COMMIT thành công.
                BehaviorTrackingService.trackPurchase(
                        request,
                        generatedOrderId,
                        purchasedQuantity,
                        totalMoneyToPay
                );

                // Chỉ xóa giỏ sau khi transaction tạo order đã COMMIT thành công.
                for (int pId : idsToRemove) {
                    cart.removeItem(pId);
                    cdao.removeItemFromSql(account.getUser_id(), pId);
                }

                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

                if (account.getEmail() != null && !account.getEmail().trim().isEmpty()) {
                    final int orderIdForEmail = generatedOrderId;
                    final double finalTotalMoney = totalMoneyToPay;
                    final User userForEmail = account;
                    final Cart cartForEmail = checkoutCart;

                    userForEmail.setFullname(fullname);
                    userForEmail.setPhone(phone);

                    new Thread(() -> {
                        try {
                            EmailUtils.sendOrderEmail(
                                    userForEmail,
                                    cartForEmail,
                                    orderIdForEmail,
                                    address,
                                    paymentMethod,
                                    finalTotalMoney
                            );
                        } catch (Exception e) {
                            System.err.println("Lỗi gửi mail: " + e.getMessage());
                        }
                    }).start();
                }

                session.setAttribute(
                        "successMsg",
                        "Chúc mừng! Bạn đã đặt hàng thành công. Mã đơn: #" + generatedOrderId
                );
                response.sendRedirect("home");
                return;
            }
        }

        else {
            if (cart != null && selectedIds != null && selectedIds.length > 0) {
                List<Item> checkoutItems = new ArrayList<>();
                double totalMoneyToPay = 0;

                for (String idStr : selectedIds) {
                    int pId = Integer.parseInt(idStr);
                    Item item = cart.getItemById(pId);
                    if (item != null) {
                        checkoutItems.add(item);
                        double itemPrice = item.getPrice() * (1 - item.getProduct().getDiscount_percent() / 100.0);
                        totalMoneyToPay += itemPrice * item.getQuantity();
                    }
                }

                int selectedQuantity = 0;
                for (Item checkoutItem : checkoutItems) {
                    selectedQuantity += checkoutItem.getQuantity();
                }

                // Người dùng đã chọn hàng và thực sự chuyển sang bước thanh toán.
                BehaviorTrackingService.trackCheckoutStart(
                        request,
                        selectedQuantity,
                        totalMoneyToPay
                );

                // Đẩy dữ liệu sang file checkout.jsp
                request.setAttribute("checkoutItems", checkoutItems);
                request.setAttribute("selectedIds", selectedIds);
                request.setAttribute("totalMoneyToPay", totalMoneyToPay);
                request.getRequestDispatcher("checkout.jsp").forward(request, response);
                return;
            }
        }

        response.sendRedirect("cart");
    }
}