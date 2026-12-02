package controller;

import dal.UserDAO;
import model.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.CsrfTokenUtil;

@WebServlet(name = "UpdateRoleServlet", urlPatterns = {"/update-role"})
public class UpdateRoleServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Kiểm tra Session đăng nhập & Quyền Admin
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("acc");

        // CHỈ ADMIN (role_id = 1) MỚI CÓ QUYỀN ĐỔI ROLE CỦA TÀI KHOẢN KHÁC
        if (currentUser == null || currentUser.getRole_id() != 1) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        if (CsrfTokenUtil.rejectIfInvalid(request, response)) {
            return;
        }

        // 2. Lấy tham số từ Form trong JSP (userId & roleId)
        String userIdRaw = request.getParameter("userId");
        String roleIdRaw = request.getParameter("roleId");

        try {
            int targetUserId = Integer.parseInt(userIdRaw);
            int newRoleId = Integer.parseInt(roleIdRaw);

            // RÀO CHẮN BẢO MẬT: Không cho phép Admin tự hạ cấp Role của chính mình
            if (currentUser.getUser_id() == targetUserId) {
                response.sendRedirect("admin-users?error=self_role_change");
                return;
            }

            // 3. Thực hiện cập nhật Role vào Database
            UserDAO dao = new UserDAO();
            dao.updateUserRole(targetUserId, newRoleId);

        } catch (NumberFormatException e) {
            System.out.println("Lỗi định dạng tham số truyền sang: " + e.getMessage());
        }

        // 4. Quay lại trang quản lý người dùng để hiển thị giao diện mới
        response.sendRedirect("admin-users");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Nếu người dùng cố tình truy cập trực tiếp bằng phương thức GET -> Chuyển hướng về trang danh sách
        response.sendRedirect("admin-users");
    }
}