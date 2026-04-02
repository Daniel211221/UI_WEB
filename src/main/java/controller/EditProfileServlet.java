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

@WebServlet(name = "EditProfileServlet", urlPatterns = {"/edit-profile"})
public class EditProfileServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        // 1. Lấy dữ liệu từ form
        String fullname = request.getParameter("fullname");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // 2. Lấy account hiện tại từ session để biết ID
        HttpSession session = request.getSession();
        User acc = (User) session.getAttribute("acc");

        if (acc != null) {
            UserDAO dao = new UserDAO();
            dao.updateProfile(fullname, email, phone, address, acc.getUser_id());

            // 3. Cập nhật lại thông tin mới vào session để giao diện đổi theo ngay lập tức
            acc.setFullname(fullname);
            acc.setEmail(email);
            acc.setPhone(phone);
            acc.setAddress(address);
            session.setAttribute("acc", acc);
        }

        response.sendRedirect("account"); // Quay lại trang cá nhân
    }
}
