package dal;

import model.Item;
import model.User;
import model.Order;
import model.OrderDetail;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO extends DBContext {

    // 1. Lưu hóa đơn mới
    // 1. Lưu hóa đơn mới (Phiên bản hỗ trợ tích chọn sản phẩm)
    public int addOrder(User user, List<Item> itemsToBuy, double totalMoney, String address, String paymentMethod) {
        if (user == null || itemsToBuy == null || itemsToBuy.isEmpty()) {
            return 0;
        }

        int orderId = 0;
        try {
            connection.setAutoCommit(false);

            String sqlOrder = "INSERT INTO Orders (user_id, order_date, total_money, status_od, shipping_address, payment_method) "
                    + "VALUES (?, GETDATE(), ?, N'Đang chờ xử lý', ?, ?)";

            try (PreparedStatement stOrder = connection.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS)) {
                stOrder.setInt(1, user.getUser_id());
                stOrder.setDouble(2, totalMoney);
                stOrder.setNString(3, address);
                stOrder.setNString(4, paymentMethod);
                stOrder.executeUpdate();

                try (ResultSet rs = stOrder.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new java.sql.SQLException("Không lấy được order_id sau khi tạo đơn hàng.");
                    }
                    orderId = rs.getInt(1);
                }
            }

            String sqlStock = "UPDATE Products SET quantity = quantity - ? "
                    + "WHERE product_id = ? AND quantity >= ?";
            String sqlDetail = "INSERT INTO OrderDetails (order_id, product_id, price, quantity) VALUES (?, ?, ?, ?)";

            try (PreparedStatement stStock = connection.prepareStatement(sqlStock);
                 PreparedStatement stDetail = connection.prepareStatement(sqlDetail)) {

                for (Item i : itemsToBuy) {
                    int productId = i.getProduct().getProduct_id();
                    int quantity = i.getQuantity();

                    stStock.setInt(1, quantity);
                    stStock.setInt(2, productId);
                    stStock.setInt(3, quantity);
                    int updatedRows = stStock.executeUpdate();

                    if (updatedRows != 1) {
                        throw new java.sql.SQLException(
                                "Sản phẩm ID " + productId + " không đủ tồn kho để đặt hàng."
                        );
                    }

                    double discount = i.getProduct().getDiscount_percent();
                    double salePrice = i.getPrice() * (1 - discount / 100.0);

                    stDetail.setInt(1, orderId);
                    stDetail.setInt(2, productId);
                    stDetail.setDouble(3, salePrice);
                    stDetail.setInt(4, quantity);
                    stDetail.executeUpdate();
                }
            }

            connection.commit();
            return orderId;

        } catch (Exception e) {
            try {
                if (connection != null) {
                    connection.rollback();
                }
            } catch (Exception rollbackError) {
                rollbackError.printStackTrace();
            }
            e.printStackTrace();
            return 0;
        } finally {
            try {
                if (connection != null) {
                    connection.setAutoCommit(true);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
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

    public void updateStatusAndTracking(int orderId, String status, String tracking) {
        String query = "UPDATE Orders SET status_od = ?, tracking_number = ? WHERE order_id = ?";
        try (Connection conn = new DBContext().connection;
             PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, status);
            ps.setString(2, tracking);
            ps.setInt(3, orderId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    // 4. Lấy TẤT CẢ đơn hàng (Dành cho Admin)
    public List<Order> getAllOrders() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT order_id, user_id, order_date, total_money, status_od, "
                + "shipping_address, payment_method, tracking_number, cancel_reason " // Thêm cột này
                + "FROM Orders ORDER BY order_id ASC";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Order o = new Order();
                o.setOrder_id(rs.getInt("order_id"));
                o.setUser_id(rs.getInt("user_id"));
                o.setOrder_date(rs.getDate("order_date"));
                o.setTotal_money(rs.getDouble("total_money"));
                o.setStatus_od(rs.getString("status_od"));
                o.setShipping_address(rs.getNString("shipping_address"));
                o.setPayment_method(rs.getNString("payment_method"));
                o.setTracking_number(rs.getString("tracking_number"));
                o.setCancel_reason(rs.getNString("cancel_reason")); // Lấy lý do hủy từ DB
                list.add(o);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public void updateOrderStatusWithReason(int order_id, String status_od, String reason) {
        String query = "UPDATE Orders SET status_od = ?, cancel_reason = ? WHERE order_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(query)) {
            ps.setString(1, status_od);
            ps.setNString(2, reason); // Sử dụng setNString để lưu tiếng Việt có dấu
            ps.setInt(3, order_id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    public Order getOrderWithCustomerById(int orderId) {
        // JOIN Orders với Users để lấy đầy đủ thông tin
        String sql = "SELECT o.*, u.fullname, u.email, u.phone " +
                "FROM Orders o JOIN Users u ON o.user_id = u.user_id " +
                "WHERE o.order_id = ?";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ps.setInt(1, orderId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Order o = new Order();
                o.setOrder_id(rs.getInt("order_id"));
                o.setOrder_date(rs.getTimestamp("order_date"));
                o.setTotal_money(rs.getDouble("total_money"));
                o.setStatus_od(rs.getString("status_od"));
                o.setShipping_address(rs.getNString("shipping_address"));
                o.setPayment_method(rs.getNString("payment_method"));
                o.setTracking_number(rs.getString("tracking_number"));
                o.setCancel_reason(rs.getNString("cancel_reason"));
                o.setUser_id(rs.getInt("user_id"));

                // Tạo đối tượng User và gán thông tin khách hàng
                User u = new User(rs.getInt("user_id"), rs.getString("username"), rs.getString("password"), rs.getString("fullname"), rs.getString("email"), rs.getString("phone"), rs.getString("address"), rs.getInt("role_id"), rs.getInt("status_usr"));
                u.setUser_id(rs.getInt("user_id"));
                u.setFullname(rs.getNString("fullname")); // Khớp với trường fullname bạn gửi
                u.setEmail(rs.getString("email"));
                u.setPhone(rs.getString("phone"));

                // Đưa đối tượng User vào trong Order
                o.setUser(u);

                return o;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // PHẦN 5: CÁC HÀM THỐNG KÊ DÀNH CHO ADMIN DASHBOARD
    // 5.1. Tính tổng doanh thu (Chỉ tính những đơn 'Đã giao')
    public double getTotalRevenue() {
        String sql = "SELECT SUM(total_money) FROM Orders WHERE status_od = N'Đã giao'";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 5.2. Đếm số lượng đơn hàng mới (Trạng thái 'Đang chờ xử lý')
    public int countNewOrders() {
        String sql = "SELECT COUNT(*) FROM Orders WHERE status_od = N'Đang chờ xử lý'";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 5.3. Lấy 5 đơn hàng mới nhất để hiển thị ra bảng Dashboard
    public List<Order> getRecentOrders() {
        List<Order> list = new ArrayList<>();
        // Lấy 5 đơn hàng, sắp xếp theo order_id giảm dần (mới nhất lên đầu)
        String sql = "SELECT TOP 5 order_id, user_id, order_date, total_money, status_od, "
                + "shipping_address, payment_method, tracking_number, cancel_reason "
                + "FROM Orders ORDER BY order_id DESC";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Order o = new Order();
                o.setOrder_id(rs.getInt("order_id"));
                o.setUser_id(rs.getInt("user_id"));
                o.setOrder_date(rs.getDate("order_date")); // hoặc getTimestamp tùy bạn cấu hình
                o.setTotal_money(rs.getDouble("total_money"));
                o.setStatus_od(rs.getString("status_od"));
                o.setShipping_address(rs.getNString("shipping_address"));
                o.setPayment_method(rs.getNString("payment_method"));
                o.setTracking_number(rs.getString("tracking_number"));
                o.setCancel_reason(rs.getNString("cancel_reason"));

                list.add(o);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 5.4. Lấy mảng doanh thu 12 tháng của năm hiện tại
    public double[] getMonthlyRevenue() {
        // Tạo mảng 12 phần tử đại diện cho 12 tháng (mặc định các tháng sẽ là 0)
        double[] arr = new double[12];

        // SQL Server: Tính tổng tiền theo tháng của năm hiện tại
        String sql = "SELECT MONTH(order_date) AS Month, SUM(total_money) AS Revenue " +
                "FROM Orders " +
                "WHERE YEAR(order_date) = YEAR(GETDATE()) AND status_od = N'Đã giao' " +
                "GROUP BY MONTH(order_date)";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int month = rs.getInt("Month"); // Lấy số tháng (1 - 12)
                double revenue = rs.getDouble("Revenue"); // Lấy tổng tiền
                // Gán vào mảng (Tháng 1 tương ứng với index 0, Tháng 12 là index 11)
                arr[month - 1] = revenue;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return arr;
    }

    // 5.5. Lấy mảng doanh thu theo từng ngày trong tháng hiện tại
    public double[] getDailyRevenueInMonth() {
        // Lấy số ngày của tháng hiện tại
        java.time.YearMonth yearMonthObject = java.time.YearMonth.now();
        int daysInMonth = yearMonthObject.lengthOfMonth();

        // Tạo mảng với số phần tử bằng số ngày trong tháng
        double[] arr = new double[daysInMonth];

        // Tính tổng tiền theo từng ngày của tháng/năm hiện tại
        String sql = "SELECT DAY(order_date) AS Day, SUM(total_money) AS Revenue " +
                "FROM Orders " +
                "WHERE YEAR(order_date) = YEAR(GETDATE()) " +
                "  AND MONTH(order_date) = MONTH(GETDATE()) " +
                "  AND status_od = N'Đã giao' " +
                "GROUP BY DAY(order_date)";
        try {
            PreparedStatement ps = connection.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int day = rs.getInt("Day"); // Lấy ngày (1 - 31)
                double revenue = rs.getDouble("Revenue");
                // Gán vào mảng (Ngày 1 tương ứng với index 0)
                arr[day - 1] = revenue;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return arr;
    }
}