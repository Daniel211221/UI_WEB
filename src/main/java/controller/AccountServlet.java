package controller;


import dal.OrderDAO;

import model.Order;
import model.User;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "AccountServlet", urlPatterns = {"/account"})
public class AccountServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User a = (User) session.getAttribute("acc");

        // Nếu chưa đăng nhập thì đẩy về trang login
        if (a == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        OrderDAO dao = new OrderDAO();
        // Lấy danh sách đơn hàng dựa trên user_id của người dùng đang đăng nhập
        List<Order> list = dao.getOrdersByUserId(a.getUser_id());

        // --- ĐOẠN DEBUG NẰM Ở ĐÂY ---
        System.out.println("--- DEBUG ACCOUNT ---");
        System.out.println("User đang login: " + a.getUsername() + " (ID: " + a.getUser_id() + ")");
        System.out.println("Số lượng đơn hàng tìm thấy trong DB: " + (list != null ? list.size() : "null"));
        // ----------------------------

        request.setAttribute("listOrders", list);
        request.getRequestDispatcher("account.jsp").forward(request, response);
    }
}