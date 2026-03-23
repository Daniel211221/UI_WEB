package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException; // THÊM DÒNG NÀY ĐỂ HẾT LỖI ĐỎ
import java.util.ArrayList;
import java.util.List;
import model.Product;
import java.text.DecimalFormat;

public class ProductDAO extends DBContext {

    // 1. Lấy tất cả sản phẩm
    public List<Product> getAllProducts() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id")
                ));
            }
        } catch (SQLException e) { // Đổi Exception thành SQLException cho chuyên nghiệp
            System.out.println("Lỗi getAllProducts: " + e.getMessage());
        }
        return list;
    }

    // 2. Lấy sản phẩm theo ID (Dùng cho Giỏ hàng/Chi tiết)
    public Product getProductById(int id) {
        String sql = "SELECT * FROM Products WHERE product_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id")
                );
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductById: " + e.getMessage());
        }
        return null;
    }

    // 3. Hàm lọc theo Danh mục (Hỗ trợ đa cấp Cha-Con)
    public List<Product> getProductsByCID(String cid) {
        System.out.println("DEBUG: DAO dang nhan vao cateID = " + cid); // Thêm dòng này
        List<Product> list = new ArrayList<>();
        // SQL lấy sản phẩm của chính ID đó HOẶC các ID con của nó
        String sql = "SELECT * FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?)";
        try {
            if (cid == null || cid.isEmpty()) return getAllProducts();

            PreparedStatement st = connection.prepareStatement(sql);
            int id = Integer.parseInt(cid);
            st.setInt(1, id);
            st.setInt(2, id);

            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id")
                ));
            }
        } catch (SQLException | NumberFormatException e) {
            System.out.println("Lỗi getProductsByCID: " + e.getMessage());
        }
        return list;
    }

    // Main để test nhanh
    public static void main(String[] args) {
        ProductDAO dao = new ProductDAO();
        // Thử lấy MacBook (ID 10)
        List<Product> list = dao.getProductsByCID("10");
        for (Product o : list) {
            System.out.println("Tên: " + o.getProduct_name() + " | Giá: " + o.getPrice());
        }
    }
    public List<Product> getTop20ProductsByCID(int cid) {
        List<Product> list = new ArrayList<>();
        // SQL: Lấy TOP 5 sản phẩm của danh mục cha HOẶC của các danh mục con
        String sql = "SELECT TOP 20 * FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, cid);
            st.setInt(2, cid);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id")
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getTop5Products: " + e.getMessage());
        }
        return list;
    }

    public List<Product> getRelatedProducts(int cid, int pid) {
        List<Product> list = new ArrayList<>();
        // Sửa tên bảng thành Products và tên cột thành product_id, category_id cho khớp DB
        String sql = "SELECT TOP 4 * FROM Products WHERE category_id = ? AND product_id != ? ORDER BY NEWID()";

        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, cid);
            st.setInt(2, pid);

            ResultSet rs = st.executeQuery();

            while (rs.next()) {
                // SỬA TẠI ĐÂY: Chỉ dùng 6 tham số giống như hàm getAllProducts của bạn
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id")
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getRelatedProducts: " + e.getMessage());
        }
        return list;
    }
}