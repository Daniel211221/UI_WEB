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
        System.out.println("Web gửi về -> Tài khoản: [" + user + "] - Mật khẩu: [" + pass + "]");

        // 2. Gọi DAO để mang xuống hỏi SQL Server
        UserDAO dao = new UserDAO();
        User account = dao.checkLogin(user, pass);

        // 3. Xử lý kết quả
        if (account == null) {
            // Đăng nhập THẤT BẠI: Ném lỗi về lại trang login
            request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } else {
            // Đăng nhập THÀNH CÔNG: Cấp Session
            HttpSession session = request.getSession();
            session.setAttribute("acc", account);

            // --- PHẦN BỔ SUNG: Nạp lại giỏ hàng từ SQL ---
            dal.CartDAO cdao = new dal.CartDAO();
            model.Cart cart = cdao.getCartFromSql(account.getUser_id());

            // Đưa giỏ hàng vào Session để các trang JSP khác hiển thị được
            session.setAttribute("cart", cart);
            session.setAttribute("cartSize", cart.getItems().size());
            // --------------------------------------------

            session.setAttribute("successMsg", "Đăng nhập thành công! Chào mừng " + account.getUsername());
            response.sendRedirect("home");
        }
    }
}