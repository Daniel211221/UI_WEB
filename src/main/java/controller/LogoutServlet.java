package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import service.BehaviorTrackingService;
import java.io.IOException;

@WebServlet(name = "LogoutServlet", value = "/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null) {
            // Close the behavior-tracking session before invalidating the login session.
            // Tracking failures must never prevent logout itself.
            BehaviorTrackingService.closeCurrentSession(session);
            session.invalidate();
        }

        HttpSession newSession = request.getSession(true);
        newSession.setAttribute("successMsg", "Bạn đã đăng xuất khỏi tài khoản thành công!");

        // Chuyển hướng về trang chủ
        response.sendRedirect("home");
    }
}