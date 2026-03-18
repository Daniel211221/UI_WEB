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

        // Ép kiểu UTF-8 để nhận Tiếng Việt (Họ tên, Địa chỉ) không bị lỗi font
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // Lấy toàn bộ 7 mảnh dữ liệu từ Form gửi lên
        String fullname = request.getParameter("fullname");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirm_password = request.getParameter("confirm_password");

        // Gửi ngược lại JSP để điền vào thuộc tính 'value'
        request.setAttribute("fullname", fullname);
        request.setAttribute("email", email);
        request.setAttribute("phone", phone);
        request.setAttribute("address", address);
        request.setAttribute("username", username);
        // Chú ý: TUYỆT ĐỐI KHÔNG gửi ngược lại password để bảo mật

        boolean hasError = false;

        // Bắt lỗi Mật khẩu
        if (!password.equals(confirm_password)) {
            request.setAttribute("errorPass", "❌ Mật khẩu xác nhận không khớp!");
            hasError = true;
        }

        // Bắt lỗi Trùng lặp
        UserDAO dao = new UserDAO();
        if (dao.checkAccountExist(username, email)) {
            request.setAttribute("errorUser", "❌ Tên đăng nhập hoặc Email đã được sử dụng!");
            hasError = true;
        }

        // Nếu có BẤT KỲ lỗi nào, dừng lại và trả về form ngay
        if (hasError) {
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // Vượt qua mọi rào chắn -> Lệnh cho Database lưu tài khoản mới này lại
        dao.register(username, password, fullname, email, phone, address);

        // Kiểm tra mật khẩu bằng Regex ở Java
        String passwordPattern = "^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$";
        if (!password.matches(passwordPattern)) {
            request.setAttribute("errorPass", "❌ Mật khẩu phải từ 8 ký tự, có số và ký tự đặc biệt!");
            hasError = true;
        }

        // Thành công! Báo ra màn hình (Xóa sạch dữ liệu cũ để form trống trải)
        request.setAttribute("message", "🎉 Đăng ký thành công! Vui lòng nhấn vào 'Đăng nhập ngay' ở bên dưới.");
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }
}