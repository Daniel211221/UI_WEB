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
import java.util.List;

import utils.EmailUtils;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc");

        if (cart != null && account != null && !cart.getItems().isEmpty()) {
            String address = request.getParameter("address");
            String paymentMethod = request.getParameter("payment_method");
            OrderDAO dao = new OrderDAO();
            int orderId = dao.addOrder(account, cart, address, paymentMethod);

            if (orderId > 0) {
                new Thread(() -> {
                    try {
                        EmailUtils.sendOrderEmail(account, cart, orderId, address, paymentMethod);
                    } catch (Exception e) {
                        System.err.println("Lỗi gửi mail: " + e.getMessage());
                    }
                }).start();
            }

            // 3. Xóa giỏ hàng sau khi đặt thành công
            session.removeAttribute("cart");
            session.removeAttribute("cartSize");

            // 4. Chuyển hướng về trang chủ
            // (SuccessMsg có thể dùng để hiện Toast ở trang Home nếu muốn)
            session.setAttribute("successMsg", "Đặt hàng thành công!");
            response.sendRedirect("home");

        } else {
            response.sendRedirect("home");
        }
    }
}