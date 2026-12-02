package controller;

import dal.ProductDAO;
import dal.CategoryDAO;
import dal.BrandDAO;
import dal.AttributeDAO;
import model.Brand;
import model.Attribute;
import model.Product;
import model.Category;
import model.User;

import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import com.google.gson.Gson; // Đảm bảo bạn đã có thư viện GSON trong project để trả về JSON ảnh phụ

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import utils.CsrfTokenUtil;

@WebServlet(name = "AdminProductServlet", urlPatterns = {"/admin/products"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
        maxFileSize = 1024 * 1024 * 10,       // 10MB
        maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class AdminProductServlet extends HttpServlet {

    private static final String UPLOAD_DIR = "images" + File.separator + "products";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || admin.getRole_id() != 1 && admin.getRole_id() != 2) {
            response.sendRedirect("../login.jsp");
            return;
        }

        CsrfTokenUtil.ensureToken(session);

        ProductDAO dao = new ProductDAO();
        CategoryDAO catDAO = new CategoryDAO();
        BrandDAO brandDAO = new BrandDAO();
        AttributeDAO attributeDAO = new AttributeDAO();
        String action = request.getParameter("action");

        // Trả dữ liệu ảnh phụ AJAX bằng JSON khi sửa sản phẩm
        if ("getSubImages".equals(action)) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            try {
                String idParam = request.getParameter("id");
                if (idParam == null || idParam.trim().isEmpty()) {
                    System.out.println("CẢNH BÁO: Request getSubImages bị thiếu tham số id!");
                    response.getWriter().write("[]");
                    return;
                }
                int id = Integer.parseInt(idParam);
                List<String> extraImages = dao.getExtraImages(id);
                String json = new Gson().toJson(extraImages);
                response.getWriter().write(json);
            } catch (Exception e) {
                System.out.println("Lỗi parse JSON hoặc lỗi SQL ảnh phụ:");
                e.printStackTrace();
                response.getWriter().write("[]");
            }
            return;
        }

        if ("delete".equals(action)) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }

        String txtSearch = request.getParameter("search");
        List<Product> listP;

        if (txtSearch != null && !txtSearch.trim().isEmpty()) {
            listP = dao.searchProductsByName(txtSearch);
            request.setAttribute("txtS", txtSearch);
        } else {
            listP = dao.getAllProducts();
        }

        List<Category> listC = catDAO.getAllCategory();
        List<Brand> listB = brandDAO.getAllBrands();
        List<Attribute> listA = attributeDAO.getAllAttributes();

        request.setAttribute("listC", listC);
        request.setAttribute("listB", listB);
        request.setAttribute("listA", listA);
        request.setAttribute("listP", listP);

        request.getRequestDispatcher("../admin_product.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || (admin.getRole_id() != 1 && admin.getRole_id() != 2)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        if (CsrfTokenUtil.rejectIfInvalid(request, response)) return;

        ProductDAO dao = new ProductDAO();
        String submittedMode = request.getParameter("mode");
        if ("delete".equals(submittedMode)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                Product oldProduct = dao.getProductById(id);
                List<String> extraImages = dao.getExtraImages(id);
                dao.deleteProduct(id);
                String deleteAppPath = request.getServletContext().getRealPath("");
                if (oldProduct != null && oldProduct.getImage_url() != null
                        && !oldProduct.getImage_url().isEmpty()
                        && !oldProduct.getImage_url().contains("default.png")) {
                    File mainFile = new File(deleteAppPath + File.separator + oldProduct.getImage_url());
                    if (mainFile.exists()) mainFile.delete();
                }
                if (extraImages != null) {
                    for (String imgUrl : extraImages) {
                        if (imgUrl != null && !imgUrl.isEmpty()) {
                            File subFile = new File(deleteAppPath + File.separator + imgUrl);
                            if (subFile.exists()) subFile.delete();
                        }
                    }
                }
                response.sendRedirect("products?msg=success");
            } catch (Exception e) {
                getServletContext().log("Lỗi xóa Product và dọn dẹp ảnh", e);
                response.sendRedirect("products?msg=error");
            }
            return;
        }

        // Định vị thư mục lưu ảnh vật lý trên máy chủ
        String appPath = request.getServletContext().getRealPath("");
        String savePath = appPath + File.separator + UPLOAD_DIR;
        File fileSaveDir = new File(savePath);
        if (!fileSaveDir.exists()) {
            fileSaveDir.mkdirs();
        }

        try {
            String mode = request.getParameter("mode");
            String name = request.getParameter("name");
            long price = Long.parseLong(request.getParameter("price"));
            int discount = Integer.parseInt(request.getParameter("discount"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            String description = request.getParameter("description");
            int categoryId = Integer.parseInt(request.getParameter("categoryId"));
            int brandId = Integer.parseInt(request.getParameter("brandId"));
            int attributeId = Integer.parseInt(request.getParameter("attributeId")); // Nhận diện thuộc tính gửi từ Form

            Product p = new Product();
            p.setProduct_name(name);
            p.setPrice(price);
            p.setDiscount_percent(discount);
            p.setQuantity(quantity);
            p.setDescription(description);
            p.setCategory_id(categoryId);
            p.setBrand_id(brandId);
            p.setStatus_prod(1);

            // 1. Xử lý Upload ẢNH CHÍNH
            Part filePart = request.getPart("imageFile");
            String mainImageUrl = null;

            if (filePart != null && filePart.getSize() > 0) {
                String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
                // Đổi tên file để tránh trùng lặp: dùng timestamp
                String uniqueFileName = System.currentTimeMillis() + "_" + fileName;
                filePart.write(savePath + File.separator + uniqueFileName);
                mainImageUrl = "images/products/" + uniqueFileName;
                p.setImage_url(mainImageUrl);
            }

            int currentProductId = 0;

            if ("edit".equals(mode)) {
                int id = Integer.parseInt(request.getParameter("id"));
                currentProductId = id;
                p.setProduct_id(id);

                // Nếu người dùng không upload ảnh mới khi sửa, lấy lại đường dẫn ảnh cũ của DB gán vào tránh bị rỗng dữ liệu
                if (mainImageUrl == null) {
                    Product oldProduct = dao.getProductById(id);
                    p.setImage_url(oldProduct.getImage_url());
                } else {
                    dao.updateMainImage(id, mainImageUrl);
                }

                // Cập nhật thông tin cốt lõi sản phẩm
                dao.updateProduct(p);
            } else {
                // Thêm mới sản phẩm
                if (mainImageUrl == null) {
                    p.setImage_url("images/products/default.png");
                }
                currentProductId = dao.insertProduct(p);

                if (currentProductId > 0 && p.getImage_url() != null) {
                    dao.updateMainImage(currentProductId, p.getImage_url());
                }
            }

            // 2. Xử lý lưu THUỘC TÍNH (Nhu cầu sử dụng) vào bảng trung gian ProductAttributes
            if (currentProductId > 0) {
                dao.updateProductAttribute(currentProductId, attributeId);
            }

            // 3. Xử lý Upload danh sách ẢNH PHỤ ĐỘNG
            if (currentProductId > 0) {
                List<String> oldImagesInDb = dao.getExtraImages(currentProductId);

                dao.deleteExtraImages(currentProductId);

                String[] oldSubImages = request.getParameterValues("oldSubImages");
                List<String> retainedImages = new ArrayList<>();

                if (oldSubImages != null) {
                    for (String oldUrl : oldSubImages) {
                        if (oldUrl != null && !oldUrl.trim().isEmpty()) {
                            dao.insertProductImage(currentProductId, oldUrl, 0);
                            retainedImages.add(oldUrl);
                        }
                    }
                }

                if (oldImagesInDb != null) {
                    for (String dbImg : oldImagesInDb) {
                        if (!retainedImages.contains(dbImg)) {
                            File fileToDelete = new File(appPath + File.separator + dbImg);
                            if (fileToDelete.exists()) {
                                fileToDelete.delete();
                            }
                        }
                    }
                }

                Collection<Part> parts = request.getParts();
                for (Part part : parts) {
                    if ("subImageFiles".equals(part.getName()) && part.getSize() > 0) {
                        String subFileName = Paths.get(part.getSubmittedFileName()).getFileName().toString();
                        String uniqueSubName = System.currentTimeMillis() + "_sub_" + subFileName;
                        part.write(savePath + File.separator + uniqueSubName);
                        String subImageUrl = "images/products/" + uniqueSubName;
                        dao.insertProductImage(currentProductId, subImageUrl, 0);
                    }
                }
            }

            response.sendRedirect("products?msg=done");

        } catch (Exception e) {
            System.out.println("Lỗi dữ liệu POST Product: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("products?msg=fail");
        }
    }
}