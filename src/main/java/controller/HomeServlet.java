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

        // 1. Lấy tham số cateID từ URL (khi click vào menu: home?cateID=...)
        String cateID = request.getParameter("cateID");

        ProductDAO dao = new ProductDAO();
        CategoryDAO cdb = new CategoryDAO();

        List<Product> list;
        boolean isFiltering = false; // Mặc định là không lọc (Trang chủ Dashboard)

        // 2. Logic lọc: Nếu có cateID thì lọc, không có thì lấy tất cả
        if (cateID == null || cateID.isEmpty()) {
            list = dao.getAllProducts();
        } else {
            list = dao.getProductsByCID(cateID);
            isFiltering = true;

            // Lấy thông tin danh mục hiện tại để làm Breadcrumb
            int cId = Integer.parseInt(cateID);
            Category currCate = cdb.getCategoryById(cId);
            request.setAttribute("currCate", currCate);
        }

        // 3. Luôn lấy danh sách Menu để hiển thị ở bên trái
        List<Category> listC = cdb.getMenuCategories();

        // LẤY SLIDER CHO TRANG CHỦ
        SliderDAO sDao = new SliderDAO();
        List<Slider> listSlider = sDao.getActiveSliders();
        request.setAttribute("listSlider", listSlider);

        // 4. Đẩy dữ liệu sang JSP
        request.setAttribute("data", list);   // Danh sách sản phẩm (tất cả hoặc đã lọc)
        request.setAttribute("listC", listC); // Danh sách menu đa cấp
        request.setAttribute("isFiltering", isFiltering);

        // Debug: In ra Console để kiểm tra xem Servlet có nhận được ID không
        System.out.println("DEBUG: Dang xem Category ID = " + cateID);

        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}