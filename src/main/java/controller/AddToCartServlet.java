package controller;

import dal.ProductDAO;
import model.Cart;
import model.Item;
import model.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "AddToCartServlet", value = "/add-to-cart")
public class AddToCartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Lấy ID sản phẩm từ đường dẫn
        String id_raw = request.getParameter("id");
        String action = request.getParameter("action");

        try {
            int id = Integer.parseInt(id_raw);

            // 2. Sử dụng Session để lưu trữ giỏ hàng (Cart)
            HttpSession session = request.getSession();
            Cart cart = (Cart) session.getAttribute("cart");

            // Nếu khách chưa có giỏ hàng nào trong phiên làm việc này -> Tạo mới
            if (cart == null) {
                cart = new Cart();
            }

            // 3. Gọi DAO để lấy thông tin chi tiết sản long phẩm từ DB
            ProductDAO dao = new ProductDAO();
            Product p = dao.getProductById(id);

            // 4. Nếu sản phẩm tồn tại, tạo một "Item"
            if (p != null) {
                // Giá lấy trực tiếp từ đối tượng Product
                Item t = new Item(p, 1, p.getPrice());
                cart.addItem(t);
            }

            // 5. Cập nhật lại giỏ hàng vào Session
            session.setAttribute("cart", cart);

            // 6. Tính tổng số lượng món đồ để hiển thị icon giỏ hàng
            // Lưu ý: cart.getItems().size() là số loại mặt hàng
            session.setAttribute("cartSize", cart.getItems().size());

            // 7. Chuyển hướng người dùng quay lại trang trước đó hoặc trang chủ
            // Nếu muốn sau khi thêm thì nhảy thẳng vào trang xem giỏ hàng, hãy đổi thành:
            // response.sendRedirect("cart.jsp");
            if ("buynow".equals(action)) {
                // Nếu ấn "Mua ngay" -> Chuyển thẳng đến trang giỏ hàng
                response.sendRedirect("cart.jsp");
            } else {
                // Nếu chỉ "Thêm vào giỏ" -> Quay lại trang chủ hoặc trang hiện tại
                response.sendRedirect("home");
            }

        } catch (NumberFormatException e) {
            System.out.println("Lỗi định dạng ID: " + e);
            response.sendRedirect("home");
        }
    }
}