package controller;

import dal.ProductDAO;
import model.Product;
import model.User;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "AdminProductServlet", urlPatterns = {"/admin-products"})
public class AdminProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Kiểm tra quyền Admin
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || admin.getRole_id() != 1) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Lấy danh sách sản phẩm từ DAO
        String txtSearch = request.getParameter("search");
        ProductDAO dao = new ProductDAO();
        List<Product> listP;

        if (txtSearch != null && !txtSearch.trim().isEmpty()) {
            // Nếu có từ khóa -> Tìm kiếm
            listP = dao.searchProductsByName(txtSearch);
            request.setAttribute("txtS", txtSearch); // Gửi ngược lại để hiển thị trên ô input
        } else {
            // Nếu không có -> Lấy tất cả
            listP = dao.getAllProducts();
        }

        // 3. Đẩy sang giao diện JSP
        request.setAttribute("listP", listP);
        request.getRequestDispatcher("admin_products.jsp").forward(request, response);
    }
}