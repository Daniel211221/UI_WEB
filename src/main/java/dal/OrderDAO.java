package dal;

import model.Cart;
import model.Item;
import model.User;
import model.Order;
import model.OrderDetail; // QUAN TRỌNG: Phải có dòng này để hết lỗi đỏ OrderDetail
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO extends DBContext {

    // 1. Lưu hóa đơn mới
    public int addOrder(User user, Cart cart, String address, String paymentMethod) {
        int orderId = 0;
        try {
            connection.setAutoCommit(false);

            String sqlOrder = "INSERT INTO Orders (user_id, order_date, total_money, status_od, shipping_address, payment_method) "
                    + "VALUES (?, GETDATE(), ?, 0, ?, ?)";

            PreparedStatement stOrder = connection.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
            stOrder.setInt(1, user.getUser_id());
            stOrder.setDouble(2, cart.getTotalMoney());
            stOrder.setNString(3, address);
            stOrder.setNString(4, paymentMethod);
            stOrder.executeUpdate();

            ResultSet rs = stOrder.getGeneratedKeys();
            if (rs.next()) {
                orderId = rs.getInt(1);

                String sqlDetail = "INSERT INTO OrderDetails (order_id, product_id, price, quantity) VALUES (?, ?, ?, ?)";
                PreparedStatement stDetail = connection.prepareStatement(sqlDetail);

                for (Item i : cart.getItems()) {
                    stDetail.setInt(1, orderId);
                    stDetail.setInt(2, i.getProduct().getProduct_id());
                    stDetail.setDouble(3, i.getPrice());
                    stDetail.setInt(4, i.getQuantity());
                    stDetail.executeUpdate();
                }
            }
            connection.commit();
            return orderId;
        } catch (Exception e) {
            try { if (connection != null) connection.rollback(); } catch (Exception ex) { System.err.println(ex); }
            e.printStackTrace();
        } finally {
            try { if (connection != null) connection.setAutoCommit(true); } catch (Exception e) { System.err.println(e); }
        }
        return 0;
    }

    // 2. Lấy danh sách đơn hàng của User
    // Trong OrderDAO.java
    public List<Order> getOrdersByUserId(int userId) {
        List<Order> list = new ArrayList<>();
        // Dùng đúng tên cột bạn đã cung cấp: status_od, total_money, order_date
        String sql = "SELECT order_id, user_id, order_date, total_money, status_od, shipping_address, payment_method " +
                "FROM orders WHERE user_id = ?";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Order o = new Order();
                o.setOrder_id(rs.getInt("order_id"));
                o.setOrder_date(rs.getDate("order_date")); // hoặc getTimestamp
                o.setTotal_money(rs.getDouble("total_money"));
                o.setStatus_od(rs.getString("status_od")); // Lưu ý: Lấy kiểu String nếu DB là chữ
                // ... set các trường còn lại
                list.add(o);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 3. Lấy chi tiết của một đơn hàng cụ thể
    public List<OrderDetail> getOrderDetailByOrderId(int order_id) {
        List<OrderDetail> list = new ArrayList<>();
        String query = "SELECT d.order_id, d.product_id, p.product_name, p.image_url, d.price, d.quantity " +
                "FROM OrderDetails d JOIN Products p ON d.product_id = p.product_id " +
                "WHERE d.order_id = ?";
        try {
            PreparedStatement ps = connection.prepareStatement(query);
            ps.setInt(1, order_id);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new OrderDetail(
                        rs.getInt("order_id"),
                        rs.getInt("product_id"),
                        rs.getString("product_name"),
                        rs.getString("image_url"),
                        rs.getDouble("price"),
                        rs.getInt("quantity")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    public boolean isOrderBelongToUser(int order_id, int user_id) {
        // Sửa id -> order_id, account_id -> user_id
        String query = "SELECT COUNT(*) FROM Orders WHERE order_id = ? AND user_id = ?";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setInt(1, order_id);
            ps.setInt(2, user_id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    public void updateOrderStatus(int order_id, String status_od) {
        // Sửa status -> status_od, id -> order_id
        String query = "UPDATE Orders SET status_od = ? WHERE order_id = ?";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, status_od);
            ps.setInt(2, order_id);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }
}