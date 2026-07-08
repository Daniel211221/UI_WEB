package filter;

import dal.CategoryDAO;
import dal.BrandDAO;
import dal.AttributeDAO;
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
        HttpSession session = req.getSession();

        List<Category> listC = (List<Category>) session.getAttribute("listC");

        // Nếu Session chưa có danh mục, tiến hành nạp cấu trúc mới
        if (listC == null || listC.isEmpty()) {
            try {
                CategoryDAO dao = new CategoryDAO();
                BrandDAO brandDAO = new BrandDAO();
                AttributeDAO attrDAO = new AttributeDAO();

                // 1. Lấy toàn bộ danh mục cha gốc (Laptop, Điện thoại...)
                listC = dao.getAll();

                // 2. Điền dữ liệu Brands và Attributes tương ứng vào từng Danh mục
                for (Category c : listC) {
                    c.setBrands(brandDAO.getBrandsByCategory(c.getCategory_id()));
                    c.setAttributes(attrDAO.getAttributesByCategory(c.getCategory_id()));
                }

                session.setAttribute("listC", listC);
                System.out.println("Filter: Đã khởi tạo cấu trúc Menu (Cate -> Brand & Attribute) thành công.");
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        req.setAttribute("listC", listC);
        chain.doFilter(request, response);
    }

    @Override public void init(FilterConfig filterConfig) throws ServletException {}
    @Override public void destroy() {}
}