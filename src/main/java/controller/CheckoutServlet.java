package controller;

import dal.OrderDAO;
import model.Cart;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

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

            // 2. Gọi DAO để "in hóa đơn" lưu vào Database
            OrderDAO dao = new OrderDAO();
            dao.addOrder(account, cart, address, paymentMethod);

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