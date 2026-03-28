package controller;

import dal.OrderDAO;
import model.Cart;
import model.User;
import model.Item;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import utils.EmailUtils;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Hỗ trợ gõ tiếng Việt có dấu ở ô Địa chỉ
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc"); // Lấy account đăng nhập hiện tại

        // Kiểm tra an toàn bảo mật: Phải có giỏ hàng, giỏ phải có đồ, và khách phải đăng nhập
        if (cart != null && account != null && !cart.getItems().isEmpty()) {

            // 1. Lấy dữ liệu khách hàng vừa điền từ Form
            String address = request.getParameter("address");
            String paymentMethod = request.getParameter("payment_method");

            // 2. Gọi DAO để in hóa đơn lưu vào Database
            OrderDAO dao = new OrderDAO();
            int orderId = dao.addOrder(account, cart, address, paymentMethod);
            if (orderId > 0) { // Nếu lưu DB thành công mới gửi mail
                try {
                    String toEmail = account.getEmail(); // Lấy email từ model User
                    String subject = "Technomous - Xác nhận đơn hàng #" + orderId;

                    // Nội dung email
                    // Bắt đầu tạo nội dung email
                    String content = "<h3>Chào " + account.getFullname() + ",</h3>"
                            + "<p>Cảm ơn bạn đã đặt hàng tại <b>Technomous</b>.</p>"
                            + "<p><b>Mã đơn hàng:</b> #" + orderId + "</p>"
                            + "<p><b>Chi tiết sản phẩm:</b></p>"
                            + "<ul>"; // Mở thẻ danh sách

                    // Vòng lặp lấy từng sản phẩm trong giỏ hàng thêm vào chuỗi
                    for (Item i : cart.getItems()) {
                        content += "<li>"
                                + "<b>" + i.getProduct().getProduct_name() + "</b> "
                                + "(Số lượng: " + i.getQuantity() + ") - "
                                + String.format("%,.0f", i.getPrice()) + " VNĐ"
                                + "</li>";
                    }
                    content += "</ul>"
                            + "<p><b>Tổng tiền:</b> " + String.format("%,.0f", cart.getTotalMoney()) + " VNĐ</p>"
                            + "<p><b>Địa chỉ giao hàng:</b> " + address + "</p>"
                            + "<p>Đơn hàng của bạn đang được xử lý và sẽ sớm được giao.</p>";

                    // Gọi hàm gửi mail từ package utils
                    EmailUtils.sendEmail(toEmail, subject, content);
                } catch (Exception e) {
                    // Nếu lỗi gửi mail thì in ra console để debug, không làm dừng chương trình
                    System.out.println("Lỗi gửi mail: " + e.getMessage());
                }
            }

            // 3. Đặt hàng xong thì phải "Đổ rác": Xóa trắng giỏ hàng cũ để mua đợt mới
            session.removeAttribute("cart");
            session.removeAttribute("cartSize");

            // 4. Tạo một câu thông báo siêu to khổng lồ để chúc mừng (hiện ở trang home)
            session.setAttribute("successMsg", "🎉 Đặt hàng thành công! Hóa đơn của bạn đã được ghi nhận bằng " + paymentMethod + ".");

            // 5. Đá khách hàng về trang chủ
            response.sendRedirect("home");

        } else {
            // Nếu có ai đó cố tình vào thẳng link /checkout mà không qua giỏ hàng -> Đuổi về
            response.sendRedirect("home");
        }
    }
}