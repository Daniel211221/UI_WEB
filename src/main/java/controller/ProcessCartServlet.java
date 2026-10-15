package controller;

import dal.CartDAO;
import dal.ProductDAO;
import model.Cart;
import model.Item;
import model.Product;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import service.BehaviorTrackingService;

import java.io.IOException;

@WebServlet(name = "ProcessCartServlet", value = "/process-cart")
public class ProcessCartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc");

        if (cart != null) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                int num = Integer.parseInt(request.getParameter("num"));

                CartDAO cdao = new CartDAO();
                ProductDAO pdao = new ProductDAO();
                Item itemToUpdate = cart.getItemById(id);

                if (itemToUpdate != null) {
                    int oldQuantity = itemToUpdate.getQuantity();
                    int newQuantity = oldQuantity + num;

                    if (newQuantity <= 0) {
                        cart.removeItem(id);
                        if (account != null) {
                            cdao.removeItemFromSql(account.getUser_id(), id);
                        }
                        BehaviorTrackingService.trackRemoveFromCart(
                                request,
                                id,
                                oldQuantity,
                                cart,
                                "cart-quantity-to-zero"
                        );
                    } else {
                        // KHI BẤM TĂNG (+): LẤY TỒN KHO THỰC TẾ TỪ DB ĐỂ KIỂM TRA
                        Product productInDb = pdao.getProductById(id);
                        int maxStock = (productInDb != null) ? productInDb.getQuantity() : 0;

                        if (newQuantity <= maxStock) {
                            itemToUpdate.setQuantity(newQuantity);
                            if (account != null) {
                                cdao.saveCartToDatabase(account.getUser_id(), cart);
                            }

                            if (newQuantity > oldQuantity) {
                                BehaviorTrackingService.trackAddToCart(
                                        request,
                                        id,
                                        newQuantity - oldQuantity,
                                        cart,
                                        "cart-plus"
                                );
                            } else if (newQuantity < oldQuantity) {
                                BehaviorTrackingService.trackRemoveFromCart(
                                        request,
                                        id,
                                        oldQuantity - newQuantity,
                                        cart,
                                        "cart-minus"
                                );
                            }
                        } else {
                            // Nếu cố tình bấm vượt quá kho -> Đặt về tối đa bằng kho
                            itemToUpdate.setQuantity(maxStock);
                            session.setAttribute("errorMsg", "Số lượng sản phẩm trong kho chỉ còn " + maxStock + " cái!");

                            int actualAdded = maxStock - oldQuantity;
                            if (actualAdded > 0) {
                                if (account != null) {
                                    cdao.saveCartToDatabase(account.getUser_id(), cart);
                                }
                                BehaviorTrackingService.trackAddToCart(
                                        request,
                                        id,
                                        actualAdded,
                                        cart,
                                        "cart-plus-stock-cap"
                                );
                            }
                        }
                    }
                }

                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        // Chuyển hướng về Servlet /cart để cập nhật lại dữ liệu tươi từ DB
        response.sendRedirect("cart");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc");

        if (cart != null) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                Item removedItem = cart.getItemById(id);
                int removedQuantity = removedItem == null ? 0 : removedItem.getQuantity();

                cart.removeItem(id);

                if (account != null) {
                    CartDAO cdao = new CartDAO();
                    cdao.removeItemFromSql(account.getUser_id(), id);
                }

                if (removedItem != null) {
                    BehaviorTrackingService.trackRemoveFromCart(
                            request,
                            id,
                            removedQuantity,
                            cart,
                            "cart-remove"
                    );
                }

                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect("cart");
    }
}
