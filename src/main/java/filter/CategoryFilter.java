package filter;

import dal.CategoryDAO;
import jakarta.servlet.http.HttpSession;
import model.Category;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.util.List;

@WebFilter(filterName = "CategoryFilter", urlPatterns = {"/*"})
public class CategoryFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpSession session = req.getSession(); // Lấy session

        // Kiểm tra xem trong Session đã có danh sách danh mục chưa
        List<Category> listC = (List<Category>) session.getAttribute("listC");

        if (listC == null || listC.isEmpty()) {
            try {
                CategoryDAO dao = new CategoryDAO();
                listC = dao.getMenuCategories();

                // Lưu vào Session để dùng lâu dài cho toàn bộ các trang (.jsp, Servlet,...)
                session.setAttribute("listC", listC);
                System.out.println("Filter: Đã tải danh mục mới và lưu vào Session.");
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // Vẫn set vào Request để đảm bảo tương thích với code hiện tại ở header.jsp
        req.setAttribute("listC", listC);

        chain.doFilter(request, response);
    }

    @Override public void init(FilterConfig filterConfig) throws ServletException {}
    @Override public void destroy() {}
}