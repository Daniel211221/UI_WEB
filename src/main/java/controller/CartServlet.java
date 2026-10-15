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
import service.BehaviorTrackingService;

import java.io.IOException;

@WebServlet(name = "CartServlet", value = "/cart")
public class CartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");

        if (cart != null && cart.getItems() != null) {
            ProductDAO dao = new ProductDAO();

            // Duyệt từng sản phẩm trong giỏ hàng để lấy số lượng tồn kho MỚI NHẤT từ CSDL
            for (Item item : cart.getItems()) {
                Product latestProduct = dao.getProductById(item.getProduct().getProduct_id());
                if (latestProduct != null) {
                    // 🔥 Cập nhật lại số lượng tồn kho mới nhất (quantity) từ DB vào Session
                    item.getProduct().setQuantity(latestProduct.getQuantity());

                    // Cập nhật luôn giá & % giảm giá mới nhất (nếu có)
                    item.getProduct().setPrice(latestProduct.getPrice());
                    item.getProduct().setDiscount_percent(latestProduct.getDiscount_percent());
                }
            }

            // Cập nhật lại giỏ hàng đã làm mới vào Session
            session.setAttribute("cart", cart);
        }

        // Ghi nhận mỗi lần người dùng thực sự mở trang giỏ hàng.
        BehaviorTrackingService.trackCartView(request, cart);

        // Chuyển hướng sang giao diện cart.jsp
        request.getRequestDispatcher("cart.jsp").forward(request, response);
    }
}
