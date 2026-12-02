package dal;

import java.sql.*;
import model.*;

public class CartDAO extends DBContext {

    // 1. Lưu hoặc Cập nhật giỏ hàng vào SQL
    public boolean saveCartToDatabase(int userId, Cart cart) {
        if (connection == null || cart == null || cart.getItems() == null) {
            return false;
        }

        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            String sql = "IF EXISTS (SELECT 1 FROM Cart WHERE user_id = ? AND product_id = ?) " +
                    "    UPDATE Cart SET quantity = ? WHERE user_id = ? AND product_id = ? " +
                    "ELSE " +
                    "    INSERT INTO Cart (user_id, product_id, quantity) VALUES (?, ?, ?)";
            try (PreparedStatement st = connection.prepareStatement(sql)) {
                for (Item item : cart.getItems()) {
                    if (item == null || item.getProduct() == null) continue;
                    int productId = item.getProduct().getProduct_id();
                    int quantity = Math.max(item.getQuantity(), 0);
                    st.setInt(1, userId);
                    st.setInt(2, productId);
                    st.setInt(3, quantity);
                    st.setInt(4, userId);
                    st.setInt(5, productId);
                    st.setInt(6, userId);
                    st.setInt(7, productId);
                    st.setInt(8, quantity);
                    st.addBatch();
                }
                st.executeBatch();
            }
            connection.commit();
            return true;
        } catch (SQLException ex) {
            try { connection.rollback(); } catch (SQLException rollbackEx) {
                System.err.println("Rollback saveCartToDatabase thất bại: " + rollbackEx.getMessage());
            }
            System.err.println("Lỗi saveCartToDatabase: " + ex.getMessage());
            return false;
        } finally {
            try { connection.setAutoCommit(oldAutoCommit); } catch (SQLException ignored) { }
        }
    }

    // 2. XÓA SẠCH GIỎ HÀNG (Đây là hàm bạn cần gọi trong CheckoutServlet sau khi mua xong)
    public void clearCartInSql(int userId) {
        String sql = "DELETE FROM Cart WHERE user_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, userId);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi clearCartInSql: " + e.getMessage());
        }
    }

    // 3. XÓA 1 MÓN LẺ (Dùng khi khách nhấn nút Xóa từng dòng trong giỏ hàng)
    public boolean removeItemFromSql(int userId, int productId) {
        if (connection == null) return false;
        String sql = "DELETE FROM Cart WHERE user_id = ? AND product_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, userId);
            st.setInt(2, productId);
            st.executeUpdate();
            // Deleting an already absent row is an idempotent success.
            return true;
        } catch (SQLException e) {
            System.err.println("Lỗi removeItemFromSql: " + e.getMessage());
            return false;
        }
    }

    public Cart getCartFromSql(int userId) {
        Cart cart = new Cart();
        String sql = "SELECT p.*, c.quantity AS cart_quantity FROM Cart c "
                + "JOIN Products p ON c.product_id = p.product_id "
                + "WHERE c.user_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, userId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Product p = new Product();
                    p.setProduct_id(rs.getInt("product_id"));
                    p.setProduct_name(rs.getNString("product_name"));
                    p.setPrice(rs.getDouble("price"));
                    p.setImage_url(rs.getString("image_url"));
                    p.setDiscount_percent(rs.getInt("discount_percent"));
                    p.setQuantity(rs.getInt("quantity"));

                    int qtyInCart = rs.getInt("cart_quantity");
                    Item item = new Item(p, qtyInCart, p.getPrice());
                    cart.addItem(item);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return cart;
    }
}