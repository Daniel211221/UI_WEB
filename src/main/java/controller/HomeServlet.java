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

        if (indexPage == null || indexPage.isEmpty()) {
            indexPage = "1";
        }

        try {
            int index = Integer.parseInt(indexPage);
            ProductDAO dao = new ProductDAO();
            CategoryDAO cdb = new CategoryDAO();

            List<Product> list;
            int total = 0;
            int pageSize = 20; // Số sản phẩm trên 1 trang

            // --- PHÂN LUỒNG LOGIC ---
            if (txtSearch != null && !txtSearch.isEmpty()) {
                // 1. Xử lý khi người dùng SEARCH
                list = dao.searchByNamePaging(txtSearch, index);
                total = dao.countSearch(txtSearch);

                // QUAN TRỌNG: Đẩy lại txtSearch ra request để JSP biết đang ở chế độ Search
                request.setAttribute("txtSearch", txtSearch);
            }
            else if (cateID != null && !cateID.isEmpty()) {
                // 2. Trường hợp CATEGORY
                list = dao.getProductsByCIDPaging(cateID, index); // Bạn cần tạo hàm này trong DAO
                total = dao.countTotalByCategory(cateID);       // Bạn cần tạo hàm này trong DAO

                int cId = Integer.parseInt(cateID);
                request.setAttribute("breadcrumbList", cdb.getAncestors(cId));
                request.setAttribute("currCate", cdb.getCategoryById(cId));
                request.setAttribute("cateID", cateID); // Gửi lại để giữ ID ở link phân trang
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

        } catch (NumberFormatException e) {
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