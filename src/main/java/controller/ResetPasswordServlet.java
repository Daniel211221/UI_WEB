package controller;

import dal.UserDAO;
import security.PasswordPolicy;
import security.PasswordResetTokens;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Arrays;

@WebServlet(name = "ResetPasswordServlet", urlPatterns = {"/resetPassword"})
public class ResetPasswordServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setPrivateResponseHeaders(response);
        request.getRequestDispatcher("reset_password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        setPrivateResponseHeaders(response);

        String token = request.getParameter("token");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        if (!PasswordResetTokens.isValidFormat(token)) {
            showError(request, response, "Liên kết đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.");
            return;
        }
        if (!PasswordPolicy.isValid(password)) {
            showError(request, response, PasswordPolicy.validationMessage());
            return;
        }
        if (!password.equals(confirmPassword)) {
            showError(request, response, "Xác nhận mật khẩu mới không khớp.");
            return;
        }

        byte[] tokenHash = PasswordResetTokens.digest(token);
        try {
            boolean completed = new UserDAO().completePasswordReset(tokenHash, password);
            if (completed) {
                HttpSession existingSession = request.getSession(false);
                if (existingSession != null) {
                    existingSession.invalidate();
                }
                request.setAttribute("resetDone", Boolean.TRUE);
                request.setAttribute("message", "Đặt lại mật khẩu thành công. Bạn có thể đăng nhập bằng mật khẩu mới.");
                request.getRequestDispatcher("reset_password.jsp").forward(request, response);
            } else {
                showError(request, response, "Liên kết đặt lại mật khẩu không hợp lệ, đã được sử dụng hoặc đã hết hạn.");
            }
        } finally {
            Arrays.fill(tokenHash, (byte) 0);
        }
    }

    private static void showError(HttpServletRequest request, HttpServletResponse response, String message)
            throws ServletException, IOException {
        request.setAttribute("message", message);
        request.setAttribute("status", "error");
        request.getRequestDispatcher("reset_password.jsp").forward(request, response);
    }

    private static void setPrivateResponseHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setHeader("Referrer-Policy", "no-referrer");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("Content-Security-Policy",
                "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; "
                        + "form-action 'self'; base-uri 'none'; frame-ancestors 'none'");
    }
}
