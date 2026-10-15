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

@WebServlet(name = "AddToCartServlet", value = "/add-to-cart")
public class AddToCartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id_raw = request.getParameter("id");
        String action = request.getParameter("action");

        try {
            int id = Integer.parseInt(id_raw);
            HttpSession session = request.getSession();
            Cart cart = (Cart) session.getAttribute("cart");

            // Lấy thông tin người dùng từ session để có UserID lưu vào SQL
            model.User account = (model.User) session.getAttribute("acc");

            if (cart == null) {
                cart = new Cart();
            }

            ProductDAO dao = new ProductDAO();
            Product p = dao.getProductById(id);

            if (p != null) {
                Item t = new Item(p, 1, p.getPrice());
                cart.addItem(t);

                // --- BỔ SUNG QUAN TRỌNG: LƯU VÀO DATABASE ---
                if (account != null) {
                    dal.CartDAO cdao = new dal.CartDAO();
                    // Gọi hàm save để ghi dữ liệu xuống bảng Cart trong SQL Server
                    cdao.saveCartToDatabase(account.getUser_id(), cart);
                }
                // --------------------------------------------

                // Ghi nhận hành vi thật sau khi thao tác add-to-cart thành công.
                BehaviorTrackingService.trackAddToCart(
                        request,
                        id,
                        1,
                        cart,
                        "add-to-cart"
                );
            }

            session.setAttribute("cart", cart);
            session.setAttribute("cartSize", cart.getItems().size());

            if ("buynow".equals(action)) {
                response.sendRedirect("cart");
            } else {
                response.sendRedirect("home");
            }

        } catch (NumberFormatException e) {
            System.out.println("Lỗi định dạng ID: " + e);
            response.sendRedirect("home");
        }
    }
}
