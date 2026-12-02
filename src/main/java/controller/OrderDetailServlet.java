package controller;

import dal.OrderDAO;
import model.Order;
import model.OrderDetail;
import model.User; // Đã đổi từ Account sang User
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "OrderDetailServlet", urlPatterns = {"/order_detail"})
public class OrderDetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy thông tin tài khoản đang đăng nhập từ Session
        HttpSession session = request.getSession();
        User acc = (User) session.getAttribute("acc"); // Đã đổi từ Account sang User

        // 2. Xác định trang sẽ quay về nếu gặp lỗi
        String fallbackUrl = "account";
        // Sử dụng phương thức getRole_id() của đối tượng User
        if (acc != null && (acc.getRole_id() == 1 || acc.getRole_id() == 2)) {
            fallbackUrl = "admin-orders";
        }

        try {
            String idRaw = request.getParameter("id");

            if (idRaw == null || idRaw.trim().isEmpty()) {
                response.sendRedirect(fallbackUrl);
                return;
            }

            int orderId = Integer.parseInt(idRaw);
            OrderDAO dao = new OrderDAO();

            Order order = dao.getOrderWithCustomerById(orderId);
            List<OrderDetail> details = dao.getOrderDetailByOrderId(orderId);

            if (order != null) {
                request.setAttribute("order", order);
                request.setAttribute("details", details);
                request.getRequestDispatcher("order_detail.jsp").forward(request, response);
            } else {
                response.sendRedirect(fallbackUrl);
            }

        } catch (NumberFormatException e) {
            response.sendRedirect(fallbackUrl);
        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().print("<h3>Lỗi hệ thống: " + e.getMessage() + "</h3>");
        }
    }
}