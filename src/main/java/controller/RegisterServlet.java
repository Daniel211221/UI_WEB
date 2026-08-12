package controller;

import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

// Mapping phải khớp với action="register" trong thẻ <form> của register.jsp
@WebServlet(name = "RegisterServlet", value = "/register")
public class RegisterServlet extends HttpServlet {


    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Tránh trường hợp người dùng gõ thẳng lên thanh URL chữ /register bị lỗi trắng trang
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String fullname = request.getParameter("fullname");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirm_password = request.getParameter("confirm_password");

        request.setAttribute("fullname", fullname);
        request.setAttribute("email", email);
        request.setAttribute("phone", phone);
        request.setAttribute("address", address);
        request.setAttribute("username", username);

        boolean hasError = false;

        // 1. Kiểm tra độ dài Username
        if (username == null || username.trim().length() < 8) {
            request.setAttribute("errorUser", "❌ Tên đăng nhập phải dài từ 8 ký tự trở lên!");
            hasError = true;
        }

        // 2. Bắt lỗi Mật khẩu không khớp
        if (!password.equals(confirm_password)) {
            request.setAttribute("errorPass", "❌ Mật khẩu xác nhận không khớp!");
            hasError = true;
        }

        // 3. Kiểm tra mật khẩu bằng Regex
        String passwordPattern = "^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$";
        if (!password.matches(passwordPattern)) {
            request.setAttribute("errorPass", "❌ Mật khẩu phải từ 8 ký tự, có số và ký tự đặc biệt!");
            hasError = true;
        }

        // 4. Bắt lỗi trùng lặp
        UserDAO dao = new UserDAO();
        if (!hasError && dao.checkAccountExist(username, email)) {
            request.setAttribute("errorUser", "❌ Tên đăng nhập hoặc Email đã được sử dụng!");
            hasError = true;
        }

        // 5. Nếu có lỗi, dừng lại và trả về form ngay
        if (hasError) {
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 6. Thực hiện lưu vào Database

        int role_id = 0;
        int status_usr = 1;
        dao.register(username, password, fullname, email, phone, address, role_id, status_usr);

        // Thành công
        request.setAttribute("message", "🎉 Đăng ký thành công! Vui lòng nhấn vào 'Đăng nhập ngay' ở bên dưới.");
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }
}