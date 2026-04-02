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

        if (cateID == null || cateID.isEmpty()) {
            request.setAttribute("isPureHome", true);
        }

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

            if (cateID == null || cateID.isEmpty()) {
                // XỬ LÝ CHO TRANG CHỦ
                list = dao.getProductsByPage(index);
                int total = dao.getTotalProducts();
                int endPage = (total / 10) + (total % 10 == 0 ? 0 : 1);

                request.setAttribute("endP", endPage);
                request.setAttribute("tag", index);
            } else {
                // XỬ LÝ KHI NGƯỜI DÙNG LỌC THEO DANH MỤC
                int cId = Integer.parseInt(cateID);
                list = dao.getProductsByCID(cateID);
                isFiltering = true;

                // Lấy dữ liệu cho thanh Breadcrumb
                List<Category> breadcrumbList = cdb.getAncestors(cId);
                request.setAttribute("breadcrumbList", breadcrumbList);

                // Lấy thông tin danh mục hiện tại đang xem
                Category currCate = cdb.getCategoryById(cId);
                request.setAttribute("currCate", currCate);
            }

            // Dữ liệu bổ trợ cho Slider
            List<Slider> listSlider = sDao.getActiveSliders();

            // Đẩy dữ liệu ra giao diện (ĐÃ BỎ CÔNG VIỆC LẤY LISTC CHO CATEGORYFILTER)
            request.setAttribute("data", list);
            request.setAttribute("listSlider", listSlider);
            request.setAttribute("isFiltering", isFiltering);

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