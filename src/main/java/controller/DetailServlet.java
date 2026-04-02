package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import model.Category;
import model.Product;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "DetailServlet", urlPatterns = {"/detail"})
public class DetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pidRaw = request.getParameter("pid");

        ProductDAO pdao = new ProductDAO();
        CategoryDAO cdao = new CategoryDAO();

        try {
            int id = Integer.parseInt(pidRaw);

            // 1. Lấy thông tin chi tiết sản phẩm
            Product p = pdao.getProductById(id);

            if (p != null) {
                // 2. Lấy danh sách ảnh phụ của sản phẩm
                List<String> productImages = pdao.getProductImages(id);
                request.setAttribute("productImages", productImages);

                // --- PHẦN QUAN TRỌNG: LẤY BREADCRUMB ĐA CẤP ---
                // Gọi hàm getAncestors để lấy từ Cha cao nhất -> Cấp hiện tại
                List<Category> breadcrumbList = cdao.getAncestors(p.getCategory_id());
                request.setAttribute("breadcrumbList", breadcrumbList);

                // 4. Lấy danh sách sản phẩm tương tự
                List<Product> listRelated = pdao.getRelatedProducts(p.getCategory_id(), id);

                // Đẩy các dữ liệu còn lại sang JSP
                request.setAttribute("detail", p);
                request.setAttribute("listRelated", listRelated);

                // Giữ lại currCate nếu các phần khác trong JSP của bạn vẫn đang dùng nó
                Category currCate = cdao.getCategoryById(p.getCategory_id());
                request.setAttribute("currCate", currCate);
            }

        } catch (NumberFormatException e) {
            System.err.println("Lỗi định dạng ID: " + e.getMessage());
        }

        // Luôn lấy menu để hiển thị header/sidebar
        List<Category> listC = cdao.getMenuCategories();
        request.setAttribute("listC", listC);

        request.getRequestDispatcher("detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}