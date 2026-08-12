package controller;

import dal.CartDAO;
import dal.OrderDAO; // Thêm OrderDAO nếu bạn có class tạo order trong DB
import dal.ProductDAO;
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
            if (cart != null && selectedIds != null && selectedIds.length > 0) {

                // Lấy thêm các thông tin giao hàng từ form checkout.jsp
                String fullname = request.getParameter("fullname");
                String phone = request.getParameter("phone");
                String address = request.getParameter("address");
                String paymentMethod = request.getParameter("payment_method");

                ProductDAO pdao = new ProductDAO();
                CartDAO cdao = new CartDAO();

                List<Integer> idsToRemove = new ArrayList<>();
                Cart checkoutCart = new Cart(); // Giỏ hàng phụ chứa các món mua đợt này để gửi Email
                double totalMoneyToPay = 0;

                for (String idStr : selectedIds) {
                    int pId = Integer.parseInt(idStr);
                    Item item = cart.getItemById(pId);

                    if (item != null) {
                        // 1. Trừ số lượng tồn kho thực tế trong CSDL
                        pdao.updateProductQuantity(pId, item.getQuantity());
                        idsToRemove.add(pId);

                        // Lấy món đưa vào giỏ thanh toán để tính tổng tiền và gửi email
                        checkoutCart.addItem(item);
                        double itemPrice = item.getPrice() * (1 - item.getProduct().getDiscount_percent() / 100.0);
                        totalMoneyToPay += itemPrice * item.getQuantity();
                    }
                }

                // 2. Tạo ID Đơn hàng giả lập hoặc lấy từ OrderDAO (ví dụ lấy theo timestamp/random nếu chưa có order_id)
                int generatedOrderId = (int) (System.currentTimeMillis() % 1000000);




                if (account != null && account.getEmail() != null && !account.getEmail().trim().isEmpty()) {
                    final int orderIdForEmail = generatedOrderId;
                    final double finalTotalMoney = totalMoneyToPay;
                    final User userForEmail = account;
                    final Cart cartForEmail = checkoutCart;

                    // Cập nhật thông tin nhận hàng tạm thời vào object user để render email đầy đủ
                    userForEmail.setFullname(fullname);
                    userForEmail.setPhone(phone);

                    // Chạy thread riêng gửi mail để không làm đơ trang web của người dùng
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

                // 4. Xóa các sản phẩm đã thanh toán thành công khỏi giỏ hàng
                for (int pId : idsToRemove) {
                    cart.removeItem(pId);
                    if (account != null) {
                        cdao.removeItemFromSql(account.getUser_id(), pId);
                    }
                }

                // Cập nhật lại Session giỏ hàng
                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

                // ĐẶT HÀNG THÀNH CÔNG -> Chuyển hướng về Trang Chủ
                session.setAttribute("successMsg", "Chúc mừng! Bạn đã đặt hàng thành công. Vui lòng kiểm tra email!");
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