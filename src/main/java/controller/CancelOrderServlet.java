package controller;

import dal.OrderDAO;
import model.User; // Đã đổi từ Account sang User
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "CancelOrderServlet", urlPatterns = {"/cancel-order"})
public class CancelOrderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User acc = (User) session.getAttribute("acc");

        if (acc == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String orderIdStr = request.getParameter("id");
        // Lấy lý do từ URL gửi sang
        String reason = request.getParameter("reason");

        // Nếu lý do bị trống (phòng trường hợp người dùng cố ý xóa trên URL)
        if (reason == null || reason.trim().isEmpty()) {
            reason = "Không còn nhu cầu";
        }

        try {
            int orderId = Integer.parseInt(orderIdStr);
            OrderDAO dao = new OrderDAO();
            int currentUserId = acc.getUser_id();

            if (dao.isOrderBelongToUser(orderId, currentUserId)) {
                // Sử dụng lý do khách hàng đã nhập (hoặc mặc định) để lưu vào DB
                dao.updateOrderStatusWithReason(orderId, "Đã hủy", reason);
                response.sendRedirect("account?msg=success");
            } else {
                response.sendRedirect("account?msg=error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("account?msg=error");
        }
    }
}