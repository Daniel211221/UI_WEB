package controller;

import model.Cart;
import model.Item;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "ProcessCartServlet", value = "/process-cart")
public class ProcessCartServlet extends HttpServlet {

    // 1. NÚT TĂNG/GIẢM SỐ LƯỢNG [+] [-]
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");

        if (cart != null) {
            try {
                // Lấy ID sản phẩm và số lượng thay đổi (+1 hoặc -1) từ URL
                int id = Integer.parseInt(request.getParameter("id"));
                int num = Integer.parseInt(request.getParameter("num"));

                // Tìm đúng món đồ khách vừa bấm
                List<Item> items = cart.getItems();
                Item itemToUpdate = null;

                for (Item i : items) {
                    if (i.getProduct().getProduct_id() == id) {
                        itemToUpdate = i;
                        break;
                    }
                }

                // Nếu tìm thấy món đó, tiến hành cộng trừ
                if (itemToUpdate != null) {
                    int newQuantity = itemToUpdate.getQuantity() + num;

                    // Nếu khách bấm dấu [-] tới mức số lượng tụt xuống 0 -> Xóa luôn món đó
                    if (newQuantity <= 0) {
                        cart.removeItem(id);
                    } else {
                        itemToUpdate.setQuantity(newQuantity); // Cập nhật số lượng mới
                    }
                }

                // Lưu lại giỏ hàng và số lượng tổng cập nhật lên Session
                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

            } catch (Exception e) {
                System.out.println("Lỗi cập nhật số lượng: " + e.getMessage());
            }
        }
        // Xử lý xong, load lại trang Giỏ hàng để khách xem kết quả
        response.sendRedirect("cart.jsp");
    }

    // 2. NÚT XÓA
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");

        if (cart != null) {
            try {
                // Lấy ID của sản phẩm cần xóa
                int id = Integer.parseInt(request.getParameter("id"));

                // Gọi hàm xóa đã viết sẵn trong Cart.java
                cart.removeItem(id);

                // Lưu lại sự thay đổi vào Session
                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());

            } catch (Exception e) {
                System.out.println("Lỗi xóa sản phẩm: " + e.getMessage());
            }
        }
        // Xóa xong thì load lại trang Giỏ hàng
        response.sendRedirect("cart.jsp");
    }
}