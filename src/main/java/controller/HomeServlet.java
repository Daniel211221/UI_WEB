package controller;

import dal.ProductDAO;
import dal.CategoryDAO;
import dal.SliderDAO;
import model.Product;
import model.Category;
import model.Slider;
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
        String txtSearch = request.getParameter("txtSearch");
        String cateID = request.getParameter("cateID");
        String indexPage = request.getParameter("index");
        String brandId = request.getParameter("brandId");
        String attributeId = request.getParameter("attributeId");

        if (indexPage == null || indexPage.isEmpty()) {
            indexPage = "1";
        }

        try {
            int index = Integer.parseInt(indexPage);
            ProductDAO dao = new ProductDAO();
            CategoryDAO cdb = new CategoryDAO();
            dal.BrandDAO bdb = new dal.BrandDAO();
            dal.AttributeDAO adb = new dal.AttributeDAO();


            request.setAttribute("listCC", cdb.getAllCategory());
            request.setAttribute("listBB", bdb.getAllBrands());
            request.setAttribute("listAttribute", adb.getAllAttributes());

            List<Product> list;
            int total = 0;
            int pageSize = 20;

            // --- PHÂN LUỒNG LOGIC ---
            if (txtSearch != null && !txtSearch.isEmpty()) {
                list = dao.searchByNamePaging(txtSearch, index);
                total = dao.countSearch(txtSearch);
                request.setAttribute("txtSearch", txtSearch);
            }
            // MỚI: Xử lý Lọc theo THƯƠNG HIỆU
            else if (brandId != null && !brandId.isEmpty() && cateID != null) {
                list = dao.getProductsByBrandAndCate(Integer.parseInt(brandId), Integer.parseInt(cateID), index);
                total = dao.countTotalByBrandAndCate(Integer.parseInt(brandId), Integer.parseInt(cateID));
                request.setAttribute("brandId", brandId);
                request.setAttribute("cateID", cateID);
            }
            // MỚI: Xử lý Lọc theo NHU CẦU (Attribute)
            else if (attributeId != null && !attributeId.isEmpty() && cateID != null) {
                list = dao.getProductsByAttributeAndCate(Integer.parseInt(attributeId), Integer.parseInt(cateID), index);
                total = dao.countTotalByAttributeAndCate(Integer.parseInt(attributeId), Integer.parseInt(cateID));
                request.setAttribute("attributeId", attributeId);
                request.setAttribute("cateID", cateID);
            }
            else if (cateID != null && !cateID.isEmpty()) {
                // Trường hợp chỉ lọc theo Danh mục
                list = dao.getProductsByCIDPaging(cateID, index);
                total = dao.countTotalByCategory(cateID);
                request.setAttribute("cateID", cateID);
            }
            else {
                // 3. Trường hợp TRANG CHỦ (Tất cả)
                list = dao.getProductsByPage(index);
                total = dao.countTotalProducts();

                // Chỉ hiện Slider và SP nổi bật ở trang chủ (trang 1)
                if (index == 1) {
                    request.setAttribute("listSlider", new SliderDAO().getActiveSliders());
                    request.setAttribute("listFeatured", dao.getTop10Featured());
                    request.setAttribute("listDiscounted", dao.getDiscountedProducts());
                    request.setAttribute("showFeatured", true);
                }
            }

            // Tính toán phân trang chung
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