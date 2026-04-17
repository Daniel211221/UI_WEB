package controller;

import dal.OrderDAO;
import dal.CartDAO;
import model.Cart;
import model.User;
import model.Item;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import utils.EmailUtils;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        User account = (User) session.getAttribute("acc");

        // 1. Chặn ngay nếu chưa đăng nhập
        if (account == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Khởi tạo dữ liệu mặc định
        List<Item> checkoutItems = new ArrayList<>();
        double totalMoneyToPay = 0;
        String[] selectedIds = request.getParameterValues("selectedIds");

        // 3. Xử lý danh sách sản phẩm được chọn
        if (cart != null && selectedIds != null && selectedIds.length > 0) {
            for (String idStr : selectedIds) {
                try {
                    int id = Integer.parseInt(idStr);
                    Item item = cart.getItemById(id);
                    if (item != null) {
                        checkoutItems.add(item);
                        double discount = item.getProduct().getDiscount_percent();
                        double salePrice = item.getPrice() * (1 - discount / 100);
                        totalMoneyToPay += (salePrice * item.getQuantity());
                    }
                } catch (Exception e) { /* Bỏ qua ID lỗi */ }
            }
        }

        // 4. Lấy thông tin từ form
        String fullname = request.getParameter("fullname");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String paymentMethod = request.getParameter("payment_method");

        // Đẩy dữ liệu sang JSP
        request.setAttribute("checkoutItems", checkoutItems);
        request.setAttribute("totalMoneyToPay", totalMoneyToPay);
        request.setAttribute("selectedIds", selectedIds);
        request.setAttribute("fullname", fullname);
        request.setAttribute("phone", phone);
        request.setAttribute("address", address);

        // 5. Điều hướng luồng
        if (address == null || address.trim().isEmpty()) {
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
        } else {
            OrderDAO dao = new OrderDAO();
            CartDAO cdao = new CartDAO();

            int orderId = dao.addOrder(account, checkoutItems, totalMoneyToPay, address, paymentMethod);

            if (orderId > 0) {
                // --- BƯỚC QUAN TRỌNG: SAO CHÉP DỮ LIỆU ---
                final List<Item> emailItems = new ArrayList<>();
                for (Item i : checkoutItems) {
                    double sPrice = i.getPrice() * (1 - i.getProduct().getDiscount_percent() / 100.0);
                    emailItems.add(new Item(i.getProduct(), i.getQuantity(), sPrice));
                }

                // --- XÓA MÓN ĐÃ MUA KHỎI GIỎ HÀNG ---
                for (Item i : checkoutItems) {
                    cdao.removeItemFromSql(account.getUser_id(), i.getProduct().getProduct_id());
                    cart.removeItem(i.getProduct().getProduct_id());
                }

                // --- GỬI EMAIL CHẠY NGẦM ---
                final int finalOrderId = orderId;
                final String finalAddr = address;
                final String finalPay = paymentMethod;
                final double finalTotal = totalMoneyToPay; // Gán tổng tiền vào biến final

                new Thread(() -> {
                    try {
                        Cart tempCart = new Cart();
                        for (Item saleItem : emailItems) {
                            tempCart.addItem(saleItem);
                        }

                        System.out.println(">>> Bat dau gui mail den: " + account.getEmail());

                        // CẬP NHẬT: Truyền thêm tham số finalTotal (Cách 2)
                        EmailUtils.sendOrderEmail(account, tempCart, finalOrderId, finalAddr, finalPay, finalTotal);

                        System.out.println(">>> Gui mail thanh cong cho Don hang #" + finalOrderId);
                    } catch (Exception e) {
                        System.err.println(">>> LOI GUI MAIL: " + e.getMessage());
                        e.printStackTrace();
                    }
                }).start();

                // Cập nhật lại session giỏ hàng
                session.setAttribute("cart", cart);
                session.setAttribute("cartSize", cart.getItems().size());
                response.sendRedirect("home");
            } else {
                response.sendRedirect("cart.jsp?error=db");
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }
}