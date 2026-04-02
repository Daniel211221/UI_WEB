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

        // Sửa ở đây: dùng class User của bạn
        User acc = (User) session.getAttribute("acc");

        if (acc == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String orderIdStr = request.getParameter("id");

        try {
            int orderId = Integer.parseInt(orderIdStr);
            OrderDAO dao = new OrderDAO();

            // Kiểm tra tên hàm trong class User của bạn.
            // Nếu bạn đặt là getId() thì sửa lại cho đúng nhé.
            int currentUserId = acc.getUser_id();

            if (dao.isOrderBelongToUser(orderId, currentUserId)) {
                dao.updateOrderStatus(orderId, "Đã hủy");
                response.sendRedirect("account?msg=success");
            } else {
                response.sendRedirect("account?msg=error");
            }

        } catch (Exception e) {
            response.sendRedirect("account?msg=error");
        }
    }
}