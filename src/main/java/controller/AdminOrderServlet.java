package controller;

import dal.OrderDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Order;
import model.User;
import model.Cart;
import model.Item;
import model.OrderDetail;
import model.Product;
import utils.EmailUtils;

@WebServlet(name = "AdminOrderServlet", urlPatterns = {"/admin-orders"})
public class AdminOrderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        OrderDAO dao = new OrderDAO();
        List<Order> list = dao.getAllOrders();
        request.setAttribute("listOrders", list);
        request.getRequestDispatcher("admin_orders.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 1. Lấy thông tin từ Form JSP
        String orderIdRaw = request.getParameter("orderId");
        String trackingNumber = request.getParameter("trackingNum");

        if (orderIdRaw != null && trackingNumber != null && !trackingNumber.isEmpty()) {
            int orderId = Integer.parseInt(orderIdRaw);
            OrderDAO orderDao = new OrderDAO();

            // 2. Cập nhật trạng thái và Mã vận đơn vào DB
            orderDao.updateStatusAndTracking(orderId, "Đang giao hàng", trackingNumber);

            // 3. Lấy thông tin đơn hàng đầy đủ (Bao gồm User, Address, PaymentMethod)
            // Lưu ý: Hàm getOrderWithCustomerById của bạn trong DAO đã lấy đầy đủ các trường này
            Order order = orderDao.getOrderWithCustomerById(orderId);

            if (order != null && order.getUser() != null) {
                // 4. Build lại đối tượng Cart từ OrderDetails
                List<OrderDetail> details = orderDao.getOrderDetailByOrderId(orderId);
                Cart cartForEmail = new Cart();

                for (OrderDetail d : details) {
                    Product p = new Product();
                    p.setProduct_id(d.getProduct_id());
                    p.setProduct_name(d.getProduct_name());

                    Item item = new Item(p, d.getQuantity(), d.getPrice());
                    cartForEmail.addItem(item);
                }

                // 5. GỬI EMAIL (Đã bổ sung đầy đủ 6 tham số)
                // Lấy address và payment_method từ đối tượng order
                EmailUtils.sendShippingEmail(
                        order.getUser(),
                        cartForEmail,
                        orderId,
                        trackingNumber,
                        order.getShipping_address(),
                        order.getPayment_method(),
                        order.getTotal_money()
                );

            }
        }

        // 6. Quay lại trang danh sách đơn hàng
        response.sendRedirect("admin-orders");
    }
}