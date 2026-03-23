package dal;

import model.Cart;
import model.Item;
import model.User; // Giả sử bạn có class User chứa id của khách hàng
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class OrderDAO extends DBContext {

    // Hàm lưu hóa đơn vào Database
    public void addOrder(User user, Cart cart, String address, String paymentMethod) {
        try {
            // TẮT AUTO-COMMIT: Để đảm bảo nếu lỗi ở bước 2 thì bước 1 cũng bị hủy (Transaction)
            connection.setAutoCommit(false);

            // ============== BƯỚC 1: INSERT VÀO BẢNG Orders ==============
            String sqlOrder = "INSERT INTO Orders (user_id, order_date, total_money, status_od, shipping_address, payment_method) "
                    + "VALUES (?, GETDATE(), ?, N'Đang chờ xử lý', ?, ?)";

            // Tham số Statement.RETURN_GENERATED_KEYS cực kỳ quan trọng để lấy lại ID vừa tạo
            PreparedStatement stOrder = connection.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
            stOrder.setInt(1, user.getUser_id()); // ID của người dùng đang đăng nhập
            stOrder.setDouble(2, cart.getTotalMoney()); // Tổng tiền lấy từ Cart
            stOrder.setString(3, address); // Địa chỉ giao hàng
            stOrder.setString(4, paymentMethod); // Tiền mặt / Chuyển khoản

            stOrder.executeUpdate();

            // Lấy order_id vừa được SQL tự động sinh ra
            ResultSet rs = stOrder.getGeneratedKeys();
            if (rs.next()) {
                int newOrderId = rs.getInt(1);

                // ============== BƯỚC 2: INSERT VÀO BẢNG OrderDetails ==============
                String sqlDetail = "INSERT INTO OrderDetails (order_id, product_id, price, quantity) VALUES (?, ?, ?, ?)";
                PreparedStatement stDetail = connection.prepareStatement(sqlDetail);

                // Duyệt qua từng món đồ trong giỏ và lưu vào DB
                for (Item i : cart.getItems()) {
                    stDetail.setInt(1, newOrderId);
                    stDetail.setInt(2, i.getProduct().getProduct_id());
                    stDetail.setDouble(3, i.getPrice());
                    stDetail.setInt(4, i.getQuantity());
                    stDetail.executeUpdate();
                }
            }

            // MỌI THỨ THÀNH CÔNG -> Xác nhận lưu vĩnh viễn vào DB
            connection.commit();

        } catch (Exception e) {
            System.out.println("Lỗi tạo hóa đơn: " + e.getMessage());
            try {
                // NẾU CÓ LỖI -> Hủy bỏ toàn bộ thao tác để không bị rác dữ liệu
                connection.rollback();
            } catch (Exception ex) {
                System.out.println(ex);
            }
        } finally {
            try {
                // Bật lại auto-commit cho các tác vụ khác
                connection.setAutoCommit(true);
            } catch (Exception e) {
                System.out.println(e);
            }
        }
    }
}