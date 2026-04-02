package controller;

import dal.OrderDAO;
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

        // 1. Lấy orderId từ tham số trên đường dẫn: ?id=...
        String idRaw = request.getParameter("id");
        int orderId = Integer.parseInt(idRaw);

        // 2. Gọi DAO để lấy danh sách chi tiết đơn hàng
        OrderDAO dao = new OrderDAO();
        List<model.OrderDetail> list = dao.getOrderDetailByOrderId(orderId);

        request.setAttribute("detailList", list);

        // 3. Đẩy dữ liệu sang JSP
        request.setAttribute("detailList", list);
        request.getRequestDispatcher("order_detail.jsp").forward(request, response);
    }
}