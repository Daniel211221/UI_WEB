package controller;

import model.User;
import java.io.IOException;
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

        // 1. Kiểm tra bảo mật (Chỉ cho Admin vào)
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");

        if (admin == null || admin.getRole_id() != 1) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Tạm thời chưa có dữ liệu thống kê, chúng ta chỉ mở trang lên thôi
        request.getRequestDispatcher("admin_dashboard.jsp").forward(request, response);
    }
}