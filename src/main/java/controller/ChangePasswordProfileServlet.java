package controller;

import dal.UserDAO;
import security.PasswordPolicy;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

import java.io.IOException;

@WebServlet("/changePasswordProfile")
public class ChangePasswordProfileServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User account = session == null ? null : (User) session.getAttribute("acc");

        if (account == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String oldPassword = request.getParameter("oldPass");
        String newPassword = request.getParameter("newPass");
        String confirmPassword = request.getParameter("confirmPass");
        String message;
        String status = "error";

        if (oldPassword == null || oldPassword.isEmpty()) {
            message = "Vui lòng nhập mật khẩu hiện tại.";
        } else if (!PasswordPolicy.isValid(newPassword)) {
            message = PasswordPolicy.validationMessage();
        } else if (!newPassword.equals(confirmPassword)) {
            message = "Xác nhận mật khẩu mới không khớp!";
        } else if (newPassword.equals(oldPassword)) {
            message = "Mật khẩu mới không được giống mật khẩu hiện tại!";
        } else if (new UserDAO().changePassword(account.getUser_id(), oldPassword, newPassword)) {
            message = "Đổi mật khẩu thành công!";
            status = "success";
            request.changeSessionId();
        } else {
            message = "Không thể đổi mật khẩu. Mật khẩu hiện tại có thể không đúng hoặc hệ thống đang gặp lỗi.";
        }

        request.setAttribute("message", message);
        request.setAttribute("status", status);
        request.getRequestDispatcher("edit_profile.jsp").forward(request, response);
    }
}
