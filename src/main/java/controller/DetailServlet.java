package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import model.Category;
import model.Product;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "DetailServlet", urlPatterns = {"/detail"})
public class DetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pidRaw = request.getParameter("pid");

        ProductDAO pdao = new ProductDAO();
        CategoryDAO cdao = new CategoryDAO();

        try {
            int id = Integer.parseInt(pidRaw);

            // 1. Lấy thông tin chi tiết sản phẩm
            Product p = pdao.getProductById(id);

            if (p != null) {
                // 2. Lấy thông tin Category của sản phẩm này (để làm Breadcrumb)
                // Giả sử Product có hàm getCid() trả về mã danh mục
                Category currCate = cdao.getCategoryById(p.getCategory_id());

                // 3. Lấy danh sách sản phẩm tương tự (cùng Cid, trừ chính nó)
                List<Product> listRelated = pdao.getRelatedProducts(p.getCategory_id(), id);

                // Đẩy dữ liệu sang JSP
                request.setAttribute("detail", p);
                request.setAttribute("currCate", currCate);
                request.setAttribute("listRelated", listRelated);
            }

        } catch (NumberFormatException e) {
            System.err.println("Lỗi định dạng ID: " + e.getMessage());
        }

        // Luôn lấy menu để hiển thị header/sidebar
        List<Category> listC = cdao.getMenuCategories();
        request.setAttribute("listC", listC);

        request.getRequestDispatcher("detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}