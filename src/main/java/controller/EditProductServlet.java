package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import model.Category;
import model.Product;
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

@WebServlet(name = "EditProductServlet", urlPatterns = {"/edit-product"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
public class EditProductServlet extends HttpServlet {

    // Nạp dữ liệu cũ lên Form
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idRaw = request.getParameter("id");
        try {
            int id = Integer.parseInt(idRaw);

            // Lấy thông tin sản phẩm cần sửa
            Product p = new ProductDAO().getProductById(id);
            // Lấy danh sách danh mục để đổ vào Dropdown
            List<Category> listC = new CategoryDAO().getAll();

            request.setAttribute("p", p);
            request.setAttribute("listC", listC);
            request.getRequestDispatcher("admin_edit_product.jsp").forward(request, response);

        } catch (Exception e) {
            response.sendRedirect("admin-products");
        }
    }

    // Nhận dữ liệu mới và Lưu vào DB
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String name = request.getParameter("name");
            double price = Double.parseDouble(request.getParameter("price"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            int categoryId = Integer.parseInt(request.getParameter("category"));
            String description = request.getParameter("description");
            int discount = Integer.parseInt(request.getParameter("discount"));

            // Lấy đường dẫn ảnh cũ từ thẻ input ẩn
            String imagePathToDB = request.getParameter("oldImage");

            // Kiểm tra xem Admin có chọn ảnh mới không
            Part part = request.getPart("image");
            String fileName = Paths.get(part.getSubmittedFileName()).getFileName().toString();

            if (fileName != null && !fileName.isEmpty()) {
                // Nếu có chọn ảnh mới -> Lưu ảnh mới và cập nhật đường dẫn
                String realPath = request.getServletContext().getRealPath("/images");
                Path path = Paths.get(realPath);
                if (!Files.exists(path)) Files.createDirectories(path);
                part.write(realPath + "/" + fileName);
                imagePathToDB = "images/" + fileName;
            }
            // Nếu không chọn ảnh mới -> imagePathToDB vẫn giữ giá trị của oldImage

            // Cập nhật vào DB
            ProductDAO pDao = new ProductDAO();
            pDao.updateProduct(id, name, price, quantity, imagePathToDB, description, categoryId, discount);

        } catch (Exception e) {
            System.out.println("Lỗi Edit Product: " + e.getMessage());
        }

        response.sendRedirect("admin-products");
    }
}