package controller;

import dal.ProductDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "DeleteProductServlet", urlPatterns = {"/delete-product"})
public class DeleteProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy ID sản phẩm cần xóa từ đường dẫn
        String idRaw = request.getParameter("id");

        try {
            int id = Integer.parseInt(idRaw);

            // 2. Gọi DAO để thực hiện lệnh DELETE trong SQL
            ProductDAO dao = new ProductDAO();
            dao.deleteProduct(id);

        } catch (NumberFormatException e) {
            System.out.println("Lỗi định dạng ID khi xóa: " + e.getMessage());
        }

        // 3. Xóa xong thì push người dùng quay lại danh sách sản phẩm
        response.sendRedirect("admin-products");
    }
}