package controller;

import dal.CartDAO;
import model.Cart;
import model.Item;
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

    // 1. XỬ LÝ TĂNG/GIẢM SỐ LƯỢNG (+) (-)
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc"); // Lấy User để biết cập nhật DB cho ai

        if (cart != null) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                int num = Integer.parseInt(request.getParameter("num"));

                CartDAO cdao = new CartDAO();
                Item itemToUpdate = cart.getItemById(id);

                if (itemToUpdate != null) {
                    int newQuantity = itemToUpdate.getQuantity() + num;

                    if (newQuantity <= 0) {
                        cart.removeItem(id);
                        // ĐỒNG BỘ SQL: Xóa dòng này khỏi bảng Cart trong DB
                        if (account != null) {
                            cdao.removeItemFromSql(account.getUser_id(), id);
                        }
                    } else {
                        itemToUpdate.setQuantity(newQuantity);
                        // ĐỒNG BỘ SQL: Cập nhật số lượng mới vào bảng Cart
                        if (account != null) {
                            cdao.saveCartToDatabase(account.getUser_id(), cart);
                        }
                    }
                }

                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect("cart.jsp");
    }

    // 2. XỬ LÝ NÚT XÓA (Thùng rác)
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

                // ĐỒNG BỘ SQL: Xóa hẳn sản phẩm này khỏi bảng Cart trong DB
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
        response.sendRedirect("cart.jsp");
    }
}