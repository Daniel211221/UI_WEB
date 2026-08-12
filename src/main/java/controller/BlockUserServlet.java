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

@WebServlet(name = "BlockUserServlet", urlPatterns = {"/block-user"})
public class BlockUserServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Kiểm tra Session đăng nhập & Quyền truy cập
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("acc");

        // Nếu chưa đăng nhập hoặc là Khách hàng (role_id = 0) -> Đuổi về trang login
        if (currentUser == null || currentUser.getRole_id() == 0) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 2. Lấy dữ liệu từ đường dẫn (URL)
        String idRaw = request.getParameter("id");
        String action = request.getParameter("action");

        try {
            int targetId = Integer.parseInt(idRaw);
            UserDAO dao = new UserDAO();
            
            // Lấy thông tin người dùng bị tác động
            User targetUser = dao.getUserById(targetId);

            if (targetUser != null) {
                // KIỂM TRA 1: Không được tự khóa/mở khóa chính mình
                if (currentUser.getUser_id() == targetUser.getUser_id()) {
                    response.sendRedirect("admin-users?error=self_action");
                    return;
                }

                // KIỂM TRA 2: Quản lý (role_id = 2) KHÔNG ĐƯỢC khóa/mở khóa Admin (1) hoặc Quản lý khác (2)
                if (currentUser.getRole_id() == 2 && targetUser.getRole_id() != 0) {
                    response.sendRedirect("admin-users?error=unauthorized");
                    return;
                }

                // 3. Thực hiện hành động nếu thỏa mãn điều kiện quyền hạn
                if ("block".equals(action)) {
                    dao.updateUserStatus(targetId, 0); // 0 = Khóa
                } else if ("unblock".equals(action)) {
                    dao.updateUserStatus(targetId, 1); // 1 = Hoạt động
                }
            }

        } catch (NumberFormatException e) {
            System.out.println("Lỗi định dạng ID: " + e.getMessage());
        }

        // 4. Điều hướng ngược lại trang quản lý người dùng
        response.sendRedirect("admin-users");
    }
}