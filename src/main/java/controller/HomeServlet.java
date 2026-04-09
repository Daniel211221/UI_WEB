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

        String cateID = request.getParameter("cateID");
        String indexPage = request.getParameter("index");

        // Mặc định trang đầu tiên là 1
        if (indexPage == null || indexPage.isEmpty()) {
            indexPage = "1";
        }

        try {
            int index = Integer.parseInt(indexPage);
            ProductDAO dao = new ProductDAO();
            CategoryDAO cdb = new CategoryDAO();
            SliderDAO sDao = new SliderDAO();

            List<Product> list;
            boolean isFiltering = false;
            boolean showFeatured = false; // Biến cờ kiểm soát hiển thị SP nổi bật

            if (cateID == null || cateID.isEmpty()) {
                // --- XỬ LÝ CHO TRANG CHỦ ---
                list = dao.getProductsByPage(index);
                int total = dao.countTotalProducts();
                int endPage = (total / 20) + (total % 20 == 0 ? 0 : 1);

                request.setAttribute("endP", endPage);
                request.setAttribute("tag", index);

                // LOGIC MỚI: Chỉ hiển thị SP nổi bật ở trang đầu tiên của trang chủ
                if (index == 1) {
                    List<Product> listFeatured = dao.getTop10Featured(); // Hàm đã viết ở bước trước
                    request.setAttribute("listFeatured", listFeatured);
                    showFeatured = true;
                }
            } else {
                // --- XỬ LÝ KHI LỌC THEO DANH MỤC ---
                int cId = Integer.parseInt(cateID);
                list = dao.getProductsByCID(cateID);
                isFiltering = true;
                showFeatured = false; // Khi lọc danh mục thì ẩn SP nổi bật

                List<Category> breadcrumbList = cdb.getAncestors(cId);
                request.setAttribute("breadcrumbList", breadcrumbList);

                Category currCate = cdb.getCategoryById(cId);
                request.setAttribute("currCate", currCate);
            }

            List<Slider> listSlider = sDao.getActiveSliders();

            // Đẩy dữ liệu ra giao diện
            request.setAttribute("data", list);           // Danh sách SP phân trang/theo loại
            request.setAttribute("listSlider", listSlider);
            request.setAttribute("isFiltering", isFiltering);
            request.setAttribute("showFeatured", showFeatured); // Gửi biến cờ sang JSP

        } catch (NumberFormatException e) {
            System.err.println("Lỗi định dạng: " + e.getMessage());
        }

        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}