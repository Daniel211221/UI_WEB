package controller;

import dal.UserDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "BlockUserServlet", urlPatterns = {"/block-user"})
public class BlockUserServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy dữ liệu từ đường dẫn (URL) truyền sang
        String idRaw = request.getParameter("id");
        String action = request.getParameter("action");

        try {
            int id = Integer.parseInt(idRaw);
            UserDAO dao = new UserDAO();

            // 2. Kiểm tra hành động là khóa hay mở khóa
            if (action != null && action.equals("block")) {
                dao.updateUserStatus(id, 0); // 0 = Blocked
            } else if (action != null && action.equals("unblock")) {
                dao.updateUserStatus(id, 1); // 1 = Active
            }

        } catch (NumberFormatException e) {
            System.out.println("Lỗi định dạng ID: " + e.getMessage());
        }

        // 3. Sau khi xử lý xong, điều hướng ngược lại trang danh sách để thấy kết quả
        response.sendRedirect("admin-users");
    }
}