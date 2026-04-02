package controller;

import dal.UserDAO;
import model.User;
import utils.EmailUtils; // Đã sửa: Thêm chữ 's' cho đúng với tên class bạn viết
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.security.SecureRandom;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgotPassword"})
public class ForgotPasswordServlet extends HttpServlet {

    // Thay thế printStackTrace bằng Logger để fix cảnh báo "robust logging"
    private static final Logger LOGGER = Logger.getLogger(ForgotPasswordServlet.class.getName());

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        UserDAO dao = new UserDAO();

        User user = dao.checkEmailExist(email);

        if (user == null) {
            request.setAttribute("message", "Email này chưa được đăng ký trong hệ thống!");
            request.setAttribute("status", "error");
        } else {
            // 1. Tạo mật khẩu tạm thời
            String tempPassword = generateRandomPassword(8);

            // 2. Cập nhật mật khẩu mới vào database
            dao.changePassword(email, tempPassword);

            // 3. Nội dung email
            String subject = "Khôi phục mật khẩu tài khoản của bạn";
            String content = "Chào " + user.getFullname() + ",\n\n"
                    + "Hệ thống đã nhận được yêu cầu khôi phục mật khẩu của bạn.\n"
                    + "Mật khẩu tạm thời của bạn là: " + tempPassword + "\n\n"
                    + "Vui lòng đăng nhập bằng mật khẩu này và đổi mật khẩu mới để bảo mật tài khoản.\n"
                    + "Trân trọng!";

            // 4. Gửi mail bằng class EmailUtils (có chữ s)
            try {
                EmailUtils.sendEmail(email, subject, content); // Đã sửa tên class
                request.setAttribute("message", "Mật khẩu mới đã được gửi tới email của bạn!");
                request.setAttribute("status", "success");
            } catch (Exception e) {
                LOGGER.log(Level.SEVERE, "Lỗi gửi email cho: " + email, e);
                request.setAttribute("message", "Có lỗi xảy ra khi gửi email, vui lòng thử lại sau.");
                request.setAttribute("status", "error");
            }
        }

        request.getRequestDispatcher("forgot_password.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("forgot_password.jsp").forward(request, response);
    }
    public String generateRandomPassword(int len) {
        // Định nghĩa các tập ký tự
        String charsCaps = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        String charsLower = "abcdefghijklmnopqrstuvwxyz";
        String nums = "0123456789";
        String symbols = "!@#$%^&*";

        String combinedChars = charsCaps + charsLower + nums + symbols;
        SecureRandom random = new SecureRandom();
        StringBuilder password = new StringBuilder();

        // Đảm bảo có ít nhất 1 ký tự cho mỗi loại để thỏa mãn yêu cầu
        password.append(charsCaps.charAt(random.nextInt(charsCaps.length())));
        password.append(charsLower.charAt(random.nextInt(charsLower.length())));
        password.append(nums.charAt(random.nextInt(nums.length())));
        password.append(symbols.charAt(random.nextInt(symbols.length())));

        // Các ký tự còn lại lấy ngẫu nhiên từ tập hợp chung
        for (int i = 4; i < len; i++) {
            password.append(combinedChars.charAt(random.nextInt(combinedChars.length())));
        }

        // Trộn ngẫu nhiên lại một lần nữa để các ký tự bắt buộc không luôn nằm ở đầu
        char[] passwordArray = password.toString().toCharArray();
        for (int i = 0; i < passwordArray.length; i++) {
            int randomIndex = random.nextInt(passwordArray.length);
            char temp = passwordArray[i];
            passwordArray[i] = passwordArray[randomIndex];
            passwordArray[randomIndex] = temp;
        }

        return new String(passwordArray);
    }

}