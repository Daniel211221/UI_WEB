package controller;

import dal.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "QuickUpdateServlet", urlPatterns = {"/quick-update"})
public class QuickUpdateServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String statusParam = request.getParameter("status");
        String reason = request.getParameter("reason"); // Lấy lý do hủy gửi từ JSP

        OrderDAO dao = new OrderDAO();

        if (statusParam.equals("delivered")) {
            // Nếu là giao hàng thành công, xóa lý do hủy cũ (nếu có) và đổi trạng thái
            dao.updateOrderStatusWithReason(id, "Đã giao", null);
        } else if (statusParam.equals("canceled")) {
            // Nếu là hủy đơn, lưu trạng thái và lý do
            dao.updateOrderStatusWithReason(id, "Đã hủy", reason);
        }

        response.sendRedirect("admin-orders");
    }
}