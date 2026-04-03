package dal;

import java.sql.*;
import model.*;

public class CartDAO extends DBContext {

    // 1. Lưu hoặc Cập nhật giỏ hàng vào SQL
    public void saveCartToDatabase(int userId, Cart cart) {
        // Duyệt từng Item trong đối tượng Cart để đồng bộ xuống SQL
        for (Item item : cart.getItems()) {
            // Logic: Nếu đã có sản phẩm đó trong giỏ thì UPDATE số lượng, chưa có thì INSERT
            String sql = "IF EXISTS (SELECT 1 FROM Cart WHERE user_id = ? AND product_id = ?) " +
                    "    UPDATE Cart SET quantity = ? WHERE user_id = ? AND product_id = ? " +
                    "ELSE " +
                    "    INSERT INTO Cart (user_id, product_id, quantity) VALUES (?, ?, ?)";
            try {
                PreparedStatement st = connection.prepareStatement(sql);
                int pId = item.getProduct().getProduct_id();
                int qty = item.getQuantity();

                // Các tham số cho phần IF EXISTS và UPDATE
                st.setInt(1, userId);
                st.setInt(2, pId);
                st.setInt(3, qty); // Set trực tiếp số lượng mới từ giỏ hàng Java
                st.setInt(4, userId);
                st.setInt(5, pId);

                // Các tham số cho phần ELSE INSERT
                st.setInt(6, userId);
                st.setInt(7, pId);
                st.setInt(8, qty);

                st.executeUpdate();
            } catch (SQLException e) {
                System.out.println("Lỗi saveCartToDatabase: " + e.getMessage());
            }
        }
    }

    // 2. XÓA SẠCH GIỎ HÀNG (Đây là hàm bạn cần gọi trong CheckoutServlet sau khi mua xong)
    public void clearCartInSql(int userId) {
        String sql = "DELETE FROM Cart WHERE user_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, userId);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi clearCartInSql: " + e.getMessage());
        }
    }

    // 3. XÓA 1 MÓN LẺ (Dùng khi khách nhấn nút Xóa từng dòng trong giỏ hàng)
    public void removeItemFromSql(int userId, int productId) {
        String sql = "DELETE FROM Cart WHERE user_id = ? AND product_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, userId);
            st.setInt(2, productId);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi removeItemFromSql: " + e.getMessage());
        }
    }

    public Cart getCartFromSql(int userId) {
        Cart cart = new Cart();
        // Chỉ định rõ c.quantity để lấy đúng số lượng khách đã thêm
        String sql = "SELECT p.*, c.quantity AS cart_quantity FROM Cart c "
                + "JOIN Products p ON c.product_id = p.product_id "
                + "WHERE c.user_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, userId);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Product p = new Product();
                p.setProduct_id(rs.getInt("product_id"));
                p.setProduct_name(rs.getNString("product_name"));
                p.setPrice(rs.getDouble("price"));
                p.setImage_url(rs.getString("image_url"));
                // Lưu ý: Không set quantity của kho vào đây nếu không cần thiết

                // ĐÂY LÀ DÒNG QUAN TRỌNG NHẤT:
                int qtyInCart = rs.getInt("cart_quantity"); // Lấy từ cột của bảng Cart

                Item item = new Item(p, qtyInCart, p.getPrice());
                cart.addItem(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return cart;
    }
}