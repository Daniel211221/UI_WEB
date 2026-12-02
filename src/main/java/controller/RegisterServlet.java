package controller;

import dal.UserDAO;
import security.PasswordPolicy;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "RegisterServlet", value = "/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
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
        String confirmPassword = request.getParameter("confirm_password");

        request.setAttribute("fullname", fullname);
        request.setAttribute("email", email);
        request.setAttribute("phone", phone);
        request.setAttribute("address", address);
        request.setAttribute("username", username);

        boolean hasError = false;
        if (username == null || username.trim().length() < 8) {
            request.setAttribute("errorUser", "Tên đăng nhập phải dài từ 8 ký tự trở lên!");
            hasError = true;
        }
        if (password == null || confirmPassword == null || !password.equals(confirmPassword)) {
            request.setAttribute("errorPass", "Mật khẩu xác nhận không khớp!");
            hasError = true;
        }
        if (!PasswordPolicy.isValid(password)) {
            request.setAttribute("errorPass", PasswordPolicy.validationMessage());
            hasError = true;
        }

        UserDAO dao = new UserDAO();
        if (!hasError && dao.checkAccountExist(username, email)) {
            request.setAttribute("errorUser", "Tên đăng nhập hoặc Email đã được sử dụng!");
            hasError = true;
        }

        if (hasError) {
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        boolean registered = dao.register(username, password, fullname, email,
                phone, address, 0, 1);
        if (registered) {
            request.setAttribute("message", "Đăng ký thành công! Vui lòng nhấn vào 'Đăng nhập ngay' ở bên dưới.");
        } else {
            request.setAttribute("errorUser", "Không thể tạo tài khoản. Email hoặc tên đăng nhập có thể đã được sử dụng; vui lòng thử lại.");
        }
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }
}
