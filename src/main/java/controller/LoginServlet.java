package controller;

import dal.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "LoginServlet", value = "/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String redirectUrl = request.getParameter("redirectUrl");

        UserDAO dao = new UserDAO();
        User account = dao.checkLogin(username, password);

        if (account == null) {
            request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng!");
            request.setAttribute("url", redirectUrl);
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        if (account.getStatus_usr() == 0) {
            request.setAttribute("error", "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ Admin!");
            request.setAttribute("url", redirectUrl);
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // Rotate the session identifier after successful authentication.
        HttpSession session = request.getSession(false);
        if (session == null) {
            session = request.getSession(true);
        } else {
            request.changeSessionId();
        }

        // User no longer contains a password/hash field, so no credential enters the session.
        session.setAttribute("acc", account);

        dal.CartDAO cdao = new dal.CartDAO();
        model.Cart cart = cdao.getCartFromSql(account.getUser_id());
        session.setAttribute("cart", cart);
        session.setAttribute("cartSize", cart.getItems().size());
        session.setAttribute("successMsg", "Đăng nhập thành công! Chào mừng " + account.getUsername());

        if (redirectUrl != null && !redirectUrl.trim().isEmpty()) {
            response.sendRedirect(redirectUrl);
        } else {
            response.sendRedirect("home");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
}
