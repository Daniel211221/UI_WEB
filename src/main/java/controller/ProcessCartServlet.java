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
                    int newQuantity = itemToUpdate.getQuantity() + num;

                    if (newQuantity <= 0) {
                        cart.removeItem(id);
                        if (account != null) {
                            cdao.removeItemFromSql(account.getUser_id(), id);
                        }
                    } else {
                        // KHI BẤM TĂNG (+): LẤY TỒN KHO THỰC TẾ TỪ DB ĐỂ KIỂM TRA
                        Product productInDb = pdao.getProductById(id);
                        int maxStock = (productInDb != null) ? productInDb.getQuantity() : 0;

                        if (newQuantity <= maxStock) {
                            itemToUpdate.setQuantity(newQuantity);
                            if (account != null) {
                                cdao.saveCartToDatabase(account.getUser_id(), cart);
                            }
                        } else {
                            // Nếu cố tình bấm vượt quá kho -> Đặt về tối đa bằng kho
                            itemToUpdate.setQuantity(maxStock);
                            session.setAttribute("errorMsg", "Số lượng sản phẩm trong kho chỉ còn " + maxStock + " cái!");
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
                cart.removeItem(id);

                if (account != null) {
                    CartDAO cdao = new CartDAO();
                    cdao.removeItemFromSql(account.getUser_id(), id);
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