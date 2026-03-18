package controller;

import dal.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Product;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 1. Gọi DAO để lấy dữ liệu
        ProductDAO dao = new ProductDAO();
        List<Product> list = dao.getAllProducts();

        // 2. Đẩy dữ liệu vào request để gửi đi
        request.setAttribute("data", list);

        // 3. Chuyển hướng sang trang index.jsp
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }
}
