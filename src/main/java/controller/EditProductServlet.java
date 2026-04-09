package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import model.Category;
import model.Product;
import java.io.File; // Thêm import này
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Collection;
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
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class EditProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idRaw = request.getParameter("id");
        try {
            int id = Integer.parseInt(idRaw);
            ProductDAO pDao = new ProductDAO();

            Product p = pDao.getProductById(id);
            List<Category> listC = new CategoryDAO().getAllHierarchical();
            List<String> extraImages = pDao.getExtraImages(id);

            request.setAttribute("p", p);
            request.setAttribute("listC", listC);
            request.setAttribute("extraImages", extraImages);

            request.getRequestDispatcher("admin_edit_product.jsp").forward(request, response);
        } catch (Exception e) {
            response.sendRedirect("admin-products");
        }
    }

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

            ProductDAO pDao = new ProductDAO();

            String realPath = request.getServletContext().getRealPath("/images/products");
            Path path = Paths.get(realPath);
            if (!Files.exists(path)) Files.createDirectories(path);

            // --- 1. XỬ LÝ ẢNH CHÍNH ---
            String imagePathToDB = request.getParameter("oldImage"); // Mặc định dùng ảnh cũ
            Part mainPart = request.getPart("image");
            String mainFileName = Paths.get(mainPart.getSubmittedFileName()).getFileName().toString();

            if (mainFileName != null && !mainFileName.isEmpty()) {
                // Kiểm tra file đã tồn tại trong thư mục chưa
                File checkFile = new File(realPath + File.separator + mainFileName);
                if (!checkFile.exists()) {
                    // Nếu chưa có thì mới tải lên
                    mainPart.write(realPath + File.separator + mainFileName);
                }
                // Cập nhật đường dẫn mới vào DB (Dù file có sẵn hay vừa tải lên)
                imagePathToDB = "images/products/" + mainFileName;
            }

            // Cập nhật thông tin vào bảng Products
            pDao.updateProduct(id, name, price, quantity, imagePathToDB, description, categoryId, discount);

            // Luôn đồng bộ vào bảng ProductImages (is_main = 1)
            pDao.updateMainImage(id, imagePathToDB);

            // --- 2. XÓA ẢNH PHỤ CŨ (Nếu Admin chọn xóa) ---
            String[] deletedImages = request.getParameterValues("deleteExtraImages");
            if (deletedImages != null) {
                for (String imgUrl : deletedImages) {
                    pDao.deleteExtraImage(id, imgUrl);
                }
            }

            // --- 3. THÊM ẢNH PHỤ MỚI ---
            Collection<Part> parts = request.getParts();
            for (Part part : parts) {
                if ("extraImages".equals(part.getName()) && part.getSize() > 0) {
                    String extraFileName = Paths.get(part.getSubmittedFileName()).getFileName().toString();
                    if (!extraFileName.isEmpty()) {
                        File checkExtraFile = new File(realPath + File.separator + extraFileName);
                        if (!checkExtraFile.exists()) {
                            // Chỉ ghi file nếu file phụ này chưa có trong tệp
                            part.write(realPath + File.separator + extraFileName);
                        }
                        // Lưu vào DB
                        pDao.insertProductImage(id, "images/products/" + extraFileName, 0);
                    }
                }
            }

        } catch (Exception e) {
            System.out.println("Lỗi doPost EditProduct: " + e.getMessage());
            e.printStackTrace();
        }

        response.sendRedirect("admin-products");
    }
}