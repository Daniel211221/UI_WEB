package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import model.Category;

import java.io.File;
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
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
        try {
            System.out.println(">>> START doGet");

            CategoryDAO cDao = new CategoryDAO();
            List<Category> listC = cDao.getAllHierarchical();

            System.out.println(">>> Loaded categories: " + listC.size());

            request.setAttribute("listC", listC);

            request.getRequestDispatcher("admin_add_product.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();

            response.setContentType("text/plain");
            response.getWriter().println("ERROR: " + e.getMessage());
        }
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

            String realPath = request.getServletContext().getRealPath("/images/products/");
            Path path = Paths.get(realPath);
            if (!Files.exists(path)) {
                Files.createDirectories(path);
            }

            // --- 1. XỬ LÝ ẢNH CHÍNH ---
            Part mainPart = request.getPart("mainImage");
            String mainFileName = Paths.get(mainPart.getSubmittedFileName()).getFileName().toString();

            // Tạo đối tượng File để kiểm tra sự tồn tại trong thư mục vật lý
            File checkMainFile = new File(realPath + File.separator + mainFileName);
            String mainImagePathToDB = "images/products/" + mainFileName;

            // KIỂM TRA: Nếu file chưa tồn tại thì mới ghi vào thư mục
            if (!checkMainFile.exists()) {
                mainPart.write(realPath + File.separator + mainFileName);
            }
            // Nếu file đã tồn tại, ta bỏ qua việc ghi file và chỉ dùng tên đó để lưu vào DB

            // --- 2. LƯU SẢN PHẨM VÀO DB VÀ LẤY ID ---
            ProductDAO pDao = new ProductDAO();
            int newProductId = pDao.insertProductReturnId(name, price, quantity, mainImagePathToDB, description, categoryId, discount);

            if (newProductId > 0) {
                // Lưu ảnh chính vào bảng ProductImages với is_main = 1
                pDao.insertProductImage(newProductId, mainImagePathToDB, 1);

                // --- 3. XỬ LÝ DANH SÁCH ẢNH PHỤ ---
                for (Part part : request.getParts()) {
                    if (part.getName().equals("extraImages") && part.getSize() > 0) {
                        String extraFileName = Paths.get(part.getSubmittedFileName()).getFileName().toString();

                        File checkExtraFile = new File(realPath + File.separator + extraFileName);
                        String extraImagePathToDB = "images/products/" + extraFileName;

                        // KIỂM TRA: Nếu file phụ chưa có thì mới tải lên
                        if (!checkExtraFile.exists()) {
                            part.write(realPath + File.separator + extraFileName);
                        }

                        // Lưu đường dẫn ảnh phụ vào DB
                        pDao.insertProductImage(newProductId, extraImagePathToDB, 0);
                    }
                }
            }

        } catch (Exception e) {
            System.out.println("Lỗi Add Product: " + e.getMessage());
        }

        response.sendRedirect("admin-products");
    }
}