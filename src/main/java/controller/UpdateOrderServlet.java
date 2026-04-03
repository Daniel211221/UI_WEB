package controller;

import dal.OrderDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "UpdateOrderServlet", urlPatterns = {"/update-order"})
public class UpdateOrderServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String trackingNum = request.getParameter("trackingNum");
            String status = "Đang giao hàng";

            OrderDAO dao = new OrderDAO();
            dao.updateStatusAndTracking(orderId, status, trackingNum);

            // Sau khi cập nhật, quay về trang danh sách để thấy thay đổi
            response.sendRedirect("admin-orders");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin-orders"); // Hoặc trang báo lỗi
        }
    }
}