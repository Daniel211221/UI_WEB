package controller;

import dal.OrderDAO;
import model.Order;
import model.OrderDetail;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "OrderDetailServlet", urlPatterns = {"/order_detail"})
public class OrderDetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String idRaw = request.getParameter("id");

            // Kiểm tra cả null và chuỗi rỗng
            if (idRaw == null || idRaw.trim().isEmpty()) {
                response.sendRedirect("admin-orders");
                return;
            }

            int orderId = Integer.parseInt(idRaw);
            OrderDAO dao = new OrderDAO();

            // 1. Lấy thông tin đơn hàng kèm User
            Order order = dao.getOrderWithCustomerById(orderId);

            // 2. Lấy danh sách sản phẩm chi tiết
            List<OrderDetail> details = dao.getOrderDetailByOrderId(orderId);

            if (order != null) {
                // Đẩy dữ liệu sang JSP
                request.setAttribute("order", order);
                request.setAttribute("details", details);

                // Chuyển hướng đến file JSP
                request.getRequestDispatcher("order_detail.jsp").forward(request, response);
            } else {
                // Nếu ID không tồn tại trong DB, quay về danh sách
                response.sendRedirect("admin-orders");
            }

        } catch (NumberFormatException e) {
            // Nếu ID không phải là số (ví dụ: ?id=abc)
            response.sendRedirect("admin-orders");
        } catch (Exception e) {
            // In lỗi chi tiết ra Console để dễ sửa bài
            e.printStackTrace();
            response.setContentType("text/html;charset=UTF-8");
            response.getWriter().print("<h3>Lỗi hệ thống: " + e.getMessage() + "</h3>");
        }
    }
}