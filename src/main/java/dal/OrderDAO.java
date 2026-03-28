package dal;

import model.Cart;
import model.Item;
import model.User; // Giả sử bạn có class User chứa id của khách hàng
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class OrderDAO extends DBContext {

    // Hàm lưu hóa đơn vào Database
    // Đổi 'void' thành 'int' để trả về mã đơn hàng
    public int addOrder(User user, Cart cart, String address, String paymentMethod) {
        int orderId = 0; // Tạo một biến để lưu ID của đơn hàng mới

        try {
            // TẮT AUTO-COMMIT: Để đảm bảo Transaction
            connection.setAutoCommit(false);

            // ============== BƯỚC 1: INSERT VÀO BẢNG Orders ==============
            String sqlOrder = "INSERT INTO Orders (user_id, order_date, total_money, status_od, shipping_address, payment_method) "
                    + "VALUES (?, GETDATE(), ?, N'Đang chờ xử lý', ?, ?)";

            PreparedStatement stOrder = connection.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
            stOrder.setInt(1, user.getUser_id());
            stOrder.setDouble(2, cart.getTotalMoney());
            stOrder.setNString(3, address); // Dùng setNString để lưu tiếng Việt có dấu
            stOrder.setNString(4, paymentMethod);

            stOrder.executeUpdate();

            // Lấy order_id vừa được SQL tự động sinh ra
            ResultSet rs = stOrder.getGeneratedKeys();
            if (rs.next()) {
                orderId = rs.getInt(1); // Gán ID lấy được vào biến orderId

                // ============== BƯỚC 2: INSERT VÀO BẢNG OrderDetails ==============
                String sqlDetail = "INSERT INTO OrderDetails (order_id, product_id, price, quantity) VALUES (?, ?, ?, ?)";
                PreparedStatement stDetail = connection.prepareStatement(sqlDetail);

                // Duyệt qua từng món đồ trong giỏ và lưu vào DB
                for (Item i : cart.getItems()) {
                    stDetail.setInt(1, orderId); // Dùng orderId ở đây
                    stDetail.setInt(2, i.getProduct().getProduct_id());
                    stDetail.setDouble(3, i.getPrice());
                    stDetail.setInt(4, i.getQuantity());
                    stDetail.executeUpdate();
                }
            }

            // MỌI THỨ THÀNH CÔNG -> Xác nhận lưu vĩnh viễn vào DB
            connection.commit();

            return orderId; // Trả về mã đơn hàng cho Servlet

        } catch (Exception e) {
            System.out.println("Lỗi tạo hóa đơn: " + e.getMessage());
            try {
                // NẾU CÓ LỖI -> Hủy bỏ toàn bộ thao tác
                connection.rollback();
            } catch (Exception ex) {
                System.out.println(ex);
            }
        } finally {
            try {
                // Bật lại auto-commit
                connection.setAutoCommit(true);
            } catch (Exception e) {
                System.out.println(e);
            }
        }

        return 0; // Trả về 0 nếu có lỗi xảy ra (Servlet sẽ check if orderId > 0)
    }
}