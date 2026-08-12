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

        // 1. Lấy dữ liệu người dùng nhập từ form HTML
        String user = request.getParameter("username");
        String pass = request.getParameter("password");
        String redirectUrl = request.getParameter("redirectUrl");

        // 2. Gọi DAO để mang xuống hỏi SQL Server
        UserDAO dao = new UserDAO();
        User account = dao.checkLogin(user, pass);

        // 3. Xử lý kết quả
        if (account == null) {
            // Đăng nhập THẤT BẠI: Sai user hoặc pass
            request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng!");
            request.setAttribute("url", redirectUrl); // Giữ lại link để không bị mất khi forward lại trang login
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } else {
            // KIỂM TRA TRẠNG THÁI TÀI KHOẢN (0 là bị khóa, 1 là hoạt động)
            if (account.getStatus_usr() == 0) {
                // Nếu trạng thái là 0, ném lỗi về trang login và không cấp Session
                request.setAttribute("error", "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ Admin!");
                request.setAttribute("url", redirectUrl); // Giữ lại link ở đây nữa nhé
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            // Nếu vượt qua bước kiểm tra trên -> Đăng nhập THÀNH CÔNG
            HttpSession session = request.getSession();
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
            // =========================================================================
        }
    }
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
}