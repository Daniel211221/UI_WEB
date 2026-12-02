package controller;

import dal.ProductDAO;
import dal.CategoryDAO;
import dal.SliderDAO;
import model.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "HomeServlet", urlPatterns = {"/home", ""})
public class HomeServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy tất cả tham số từ URL
        String txtSearch = request.getParameter("txtSearch");
        String cateID = request.getParameter("cateID");
        String indexPage = request.getParameter("index");
        String brandId = request.getParameter("brandId");

        // Các tham số lọc mở rộng (nếu có trên giao diện)
        String cpu = request.getParameter("cpu");
        String ram = request.getParameter("ram");
        String storage = request.getParameter("storage");
        String priceRange = request.getParameter("priceRange");
        String sortBy = request.getParameter("sortBy");

        if (indexPage == null || indexPage.isEmpty()) {
            indexPage = "1";
        }

        try {
            int index = Integer.parseInt(indexPage);
            ProductDAO dao = new ProductDAO();
            CategoryDAO cdb = new CategoryDAO();
            dal.BrandDAO bdb = new dal.BrandDAO();
            dal.AttributeDAO adb = new dal.AttributeDAO();

            // Truyền dữ liệu danh mục, thương hiệu, thuộc tính lên JSP để hiển thị Menu/Filter
            request.setAttribute("listCC", cdb.getAllCategory());
            request.setAttribute("listBB", bdb.getAllBrands());
            request.setAttribute("listAttribute", adb.getAllAttributes());

            List<Product> list;
            int total = 0;
            int pageSize = 20;

            // 2. Kiểm tra xem người dùng có đang dùng BẤT KỲ bộ lọc nào không
            boolean isFiltering = (txtSearch != null && !txtSearch.trim().isEmpty()) ||
                    (cateID != null && !cateID.trim().isEmpty()) ||
                    (brandId != null && !brandId.trim().isEmpty()) ||
                    (cpu != null && !cpu.trim().isEmpty()) ||
                    (ram != null && !ram.trim().isEmpty()) ||
                    (storage != null && !storage.trim().isEmpty()) ||
                    (priceRange != null && !priceRange.trim().isEmpty()) ||
                    (sortBy != null && !sortBy.trim().isEmpty());

            if (isFiltering) {
                // 3. Dùng hàm Lọc Động tổng hợp (Gộp tất cả điều kiện vào 1 câu SQL)
                list = dao.filterProductsDynamic(cateID, brandId, priceRange, sortBy, cpu, ram, storage, txtSearch, index);
                total = dao.countFilterProductsDynamic(cateID, brandId, priceRange, cpu, ram, storage, txtSearch);

                // Giữ lại các giá trị đang lọc để hiển thị lại (active) trên giao diện
                if (txtSearch != null) request.setAttribute("txtSearch", txtSearch);
                if (cateID != null) request.setAttribute("cateID", cateID);
                if (brandId != null) request.setAttribute("brandId", brandId);
                if (priceRange != null) request.setAttribute("priceRange", priceRange);
                if (sortBy != null) request.setAttribute("sortBy", sortBy);
            } else {
                // 4. Không lọc gì cả -> Load Trang Chủ mặc định
                list = dao.getProductsByPage(index);
                total = dao.countTotalProducts();

                // Chỉ hiện Slider và SP nổi bật ở trang 1
                if (index == 1) {
                    request.setAttribute("listSlider", new SliderDAO().getActiveSliders());
                    request.setAttribute("listFeatured", dao.getTop10Featured());
                    request.setAttribute("listDiscounted", dao.getDiscountedProducts());
                    request.setAttribute("showFeatured", true);
                }
            }

            // Tính toán phân trang
            int endPage = (total / pageSize) + (total % pageSize == 0 ? 0 : 1);

            request.setAttribute("data", list);
            request.setAttribute("endP", endPage);
            request.setAttribute("tag", index);

        } catch (Exception e) {
            System.out.println("=== LỖI TẠI HOMESERVLET ===");
            e.printStackTrace();
        }

        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}