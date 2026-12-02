package controller;

import dal.UserDAO;
import model.User;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.CsrfTokenUtil;

@WebServlet(name = "AdminUserServlet", urlPatterns = {"/admin-users"})
public class AdminUserServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Kiểm tra xem có phải Admin không mới cho vào
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || admin.getRole_id() != 1 && admin.getRole_id() != 2) { //role 1 là admin
            response.sendRedirect("login.jsp");
            return;
        }

        CsrfTokenUtil.ensureToken(session);

        // Gọi DAO lấy danh sách
        UserDAO dao = new UserDAO();
        List<User> listU = dao.getAllUsers();

        // Đẩy sang JSP
        request.setAttribute("listU", listU);
        request.getRequestDispatcher("admin_users.jsp").forward(request, response);
    }
}