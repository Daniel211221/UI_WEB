package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import dal.SliderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Category;
import model.Product;
import model.Slider;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "SearchServlet", urlPatterns = {"/search"})
public class SearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy từ khóa người dùng nhập từ header.jsp
        String txtSearch = request.getParameter("txtSearch");

        ProductDAO productDAO = new ProductDAO();
        CategoryDAO categoryDAO = new CategoryDAO();
        SliderDAO sliderDAO = new SliderDAO();

        // 2. Gọi hàm tìm kiếm đã có sẵn trong DAO
        List<Product> searchResults = productDAO.searchProductsByName(txtSearch);

        // 3. Lấy thêm Menu Categories để trang index.jsp không bị lỗi rỗng menu bên trái
        List<Category> listC = categoryDAO.getMenuCategories();

        // Lấy thêm slider (tùy chọn: có thể không cần nếu muốn kết quả tìm kiếm chiếm trọn màn hình)
        List<Slider> listSlider = sliderDAO.getActiveSliders();

        // 4. Gửi dữ liệu về index.jsp
        // Dùng tên biến 'data' giống như HomeServlet để index.jsp tái sử dụng vòng lặp c:forEach
        request.setAttribute("data", searchResults);
        request.setAttribute("listC", listC);
        request.setAttribute("listSlider", listSlider);

        // Thêm một biến để báo hiệu cho index.jsp biết đây là trang kết quả tìm kiếm
        request.setAttribute("isSearching", true);
        request.setAttribute("searchKeyword", txtSearch);

        // 5. Chuyển hướng về index.jsp
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}