package controller;

import dal.UserDAO;
import model.User;
import security.PasswordResetTokens;
import utils.EmailUtils;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URI;
import java.util.Arrays;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgotPassword"})
public class ForgotPasswordServlet extends HttpServlet {
    private static final Logger LOGGER = Logger.getLogger(ForgotPasswordServlet.class.getName());
    private static final String GENERIC_MESSAGE = "Nếu email này đã được đăng ký, hướng dẫn đặt lại mật khẩu sẽ được gửi đến hộp thư. Liên kết có hiệu lực trong 15 phút.";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        setPrivateResponseHeaders(response);

        String email = request.getParameter("email");
        UserDAO dao = new UserDAO();
        User user = dao.findUserForPasswordReset(email);

        // Same outward response for existing, missing, disabled and throttled accounts.
        if (user != null) {
            String rawToken = PasswordResetTokens.generate();
            byte[] tokenHash = PasswordResetTokens.digest(rawToken);
            boolean tokenStored = false;
            try {
                tokenStored = dao.createPasswordResetToken(user.getUser_id(), tokenHash);
                if (tokenStored) {
                    String resetUrl = buildResetUrl(request, rawToken);
                    String subject = "Đặt lại mật khẩu tài khoản Technomous";
                    String content = "Xin chào " + safeName(user.getFullname()) + ",\n\n"
                            + "Hệ thống đã nhận được yêu cầu đặt lại mật khẩu.\n"
                            + "Mở liên kết sau để tạo mật khẩu mới (liên kết chỉ dùng một lần và hết hạn sau 15 phút):\n\n"
                            + resetUrl + "\n\n"
                            + "Nếu bạn không yêu cầu thao tác này, hãy bỏ qua email. Mật khẩu hiện tại chưa bị thay đổi.\n\n"
                            + "Technomous";
                    EmailUtils.sendEmail(user.getEmail(), subject, content);
                }
            } catch (Exception ex) {
                if (tokenStored) {
                    dao.revokePasswordResetToken(tokenHash);
                }
                // Do not log email addresses, raw reset tokens, token hashes or passwords.
                LOGGER.log(Level.WARNING, "Không thể phát hành/gửi email đặt lại mật khẩu: {0}", ex.getClass().getSimpleName());
            } finally {
                Arrays.fill(tokenHash, (byte) 0);
            }
        }

        request.setAttribute("message", GENERIC_MESSAGE);
        request.setAttribute("status", "success");
        request.getRequestDispatcher("forgot_password.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setPrivateResponseHeaders(response);
        request.getRequestDispatcher("forgot_password.jsp").forward(request, response);
    }

    private static void setPrivateResponseHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setHeader("Referrer-Policy", "no-referrer");
        response.setHeader("X-Content-Type-Options", "nosniff");
    }

    private static String buildResetUrl(HttpServletRequest request, String token) {
        String configuredOrigin = System.getenv("APP_PUBLIC_ORIGIN");
        if (configuredOrigin == null || configuredOrigin.isBlank()) {
            throw new IllegalStateException("APP_PUBLIC_ORIGIN is not configured.");
        }

        URI origin = URI.create(configuredOrigin.trim());
        String scheme = origin.getScheme();
        String host = origin.getHost();
        String path = origin.getPath();
        if (scheme == null || host == null || origin.getRawUserInfo() != null
                || origin.getRawQuery() != null || origin.getRawFragment() != null
                || (path != null && !path.isEmpty() && !"/".equals(path))) {
            throw new IllegalStateException("APP_PUBLIC_ORIGIN must contain only an origin (scheme and host/port).");
        }

        boolean loopback = "localhost".equalsIgnoreCase(host)
                || "127.0.0.1".equals(host) || "::1".equals(host);
        if (!"https".equalsIgnoreCase(scheme) && !("http".equalsIgnoreCase(scheme) && loopback)) {
            throw new IllegalStateException("A public reset link must use HTTPS; HTTP is allowed only for loopback QA.");
        }

        String base = scheme.toLowerCase() + "://" + origin.getRawAuthority();
        // The one-time token is placed in the URL fragment. Browsers do not send fragments
        // in HTTP requests or Referer headers; reset_password.jsp posts it in the form body.
        return base + request.getContextPath() + "/resetPassword#" + token;
    }

    private static String safeName(String name) {
        return name == null || name.isBlank() ? "bạn" : name;
    }
}
