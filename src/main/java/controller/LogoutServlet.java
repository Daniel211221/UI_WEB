package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "LogoutServlet", value = "/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null) {
            // Login/session invalidation is independent from the persistent visitor's
            // K5 behavior session. Logout must not create a model-session boundary.
            session.invalidate();
        }

        HttpSession newSession = request.getSession(true);
        newSession.setAttribute("successMsg", "Bạn đã đăng xuất khỏi tài khoản thành công!");

        // Chuyển hướng về trang chủ
        response.sendRedirect("home");
    }
}