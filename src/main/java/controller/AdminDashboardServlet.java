package controller;

import dal.OrderDAO;
import dal.ProductDAO;
import dal.UserDAO;
import model.Order;
import model.User;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin"})
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Kiểm tra bảo mật
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");

        if (admin == null || admin.getRole_id() != 1) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Lấy dữ liệu thống kê từ Database
        OrderDAO orderDAO = new OrderDAO();
        ProductDAO productDAO = new ProductDAO();
        UserDAO userDAO = new UserDAO();

        request.setAttribute("totalRevenue", orderDAO.getTotalRevenue());
        request.setAttribute("newOrders", orderDAO.countNewOrders());
        request.setAttribute("totalProducts", productDAO.countTotalProducts());
        request.setAttribute("totalUsers", userDAO.countTotalUsers());

        // Lấy dữ liệu cho biểu đồ
        double[] monthlyRevenue = orderDAO.getMonthlyRevenue();
        StringBuilder chartData = new StringBuilder();
        for (int i = 0; i < monthlyRevenue.length; i++) {
            chartData.append(monthlyRevenue[i]);
            if (i < monthlyRevenue.length - 1) chartData.append(",");
        }
        request.setAttribute("chartData", chartData.toString());

        // 3. Đẩy sang JSP
        request.getRequestDispatcher("admin_dashboard.jsp").forward(request, response);
    }
}