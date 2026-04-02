package controller;

import dal.UserDAO;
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
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User acc = (User) session.getAttribute("acc");

        if (acc == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String oldPass = request.getParameter("oldPass");
        String newPass = request.getParameter("newPass");
        String confirmPass = request.getParameter("confirmPass");

        UserDAO dao = new UserDAO();
        String msg = "";
        String status = "error"; // Mặc định là lỗi (màu đỏ)

        // 1. Kiểm tra mật khẩu cũ có đúng không
        if (!oldPass.equals(acc.getPassword())) {
            msg = "Mật khẩu cũ không chính xác!";
        }
        // 2. Kiểm tra mật khẩu mới không được trùng mật khẩu cũ
        else if (newPass.equals(oldPass)) {
            msg = "Mật khẩu mới không được giống mật khẩu cũ!";
        }
        // 3. Kiểm tra xác nhận mật khẩu mới
        else if (!newPass.equals(confirmPass)) {
            msg = "Xác nhận mật khẩu mới không khớp!";
        }
        // 4. Thực hiện đổi nếu các bước trên hợp lệ
        else {
            boolean success = dao.updatePassword(acc.getUser_id(), newPass);
            if (success) {
                acc.setPassword(newPass);
                session.setAttribute("acc", acc);
                msg = "Đổi mật khẩu thành công!";
                status = "success"; // Thành công (màu xanh)
            } else {
                msg = "Lỗi hệ thống, vui lòng thử lại!";
            }
        }

        request.setAttribute("message", msg);
        request.setAttribute("status", status); // Gửi trạng thái về JSP
        request.getRequestDispatcher("edit_profile.jsp").forward(request, response);
    }
}