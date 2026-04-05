package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import model.Category;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@WebServlet(name = "AddProductServlet", urlPatterns = {"/add-product"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
        maxFileSize = 1024 * 1024 * 10,       // 10MB
        maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class AddProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        CategoryDAO cDao = new CategoryDAO();
        List<Category> listC = cDao.getAll();
        request.setAttribute("listC", listC);
        request.getRequestDispatcher("admin_add_product.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String priceRaw = request.getParameter("price");
        String quantityRaw = request.getParameter("quantity");
        String description = request.getParameter("description");
        String categoryIdRaw = request.getParameter("category");
        String discountRaw = request.getParameter("discount");

        try {
            double price = Double.parseDouble(priceRaw);
            int quantity = Integer.parseInt(quantityRaw);
            int categoryId = Integer.parseInt(categoryIdRaw);
            int discount = (discountRaw != null && !discountRaw.isEmpty()) ? Integer.parseInt(discountRaw) : 0;

            // --- ĐOẠN XỬ LÝ UPLOAD FILE ẢNH ---
            Part part = request.getPart("image"); // Lấy file từ Form

            // Lấy tên gốc của file
            String fileName = Paths.get(part.getSubmittedFileName()).getFileName().toString();

            // Thư mục lưu ảnh trên Server
            String realPath = request.getServletContext().getRealPath("/images");

            // Nếu thư mục chưa tồn tại thì tự động tạo mới
            Path path = Paths.get(realPath);
            if (!Files.exists(path)) {
                Files.createDirectories(path);
            }

            // Lưu file vào máy chủ
            part.write(realPath + "/" + fileName);

            // Đường dẫn để lưu vào Database
            String imagePathToDB = "images/" + fileName;
            // -----------------------------------

            ProductDAO pDao = new ProductDAO();
            // Lưu vào DB với đường dẫn ảnh mới
            pDao.insertProduct(name, price, quantity, imagePathToDB, description, categoryId, discount);

        } catch (Exception e) {
            System.out.println("Lỗi Add Product: " + e.getMessage());
        }

        response.sendRedirect("admin-products");
    }
}