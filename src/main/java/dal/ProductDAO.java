package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Product;
import java.text.DecimalFormat;
import java.sql.Connection;

public class ProductDAO extends DBContext {

    // Lấy tất cả sản phẩm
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
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent") // Thêm cột giảm giá
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getAllProducts: " + e.getMessage());
        }
        return list;
    }

    // Lấy sản phẩm theo ID (Dùng cho Giỏ hàng/Chi tiết)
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
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent") // Thêm cột giảm giá
                );
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductById: " + e.getMessage());
        }
        return null;
    }

    // Hàm lọc theo Danh mục (Hỗ trợ đa cấp Cha-Con)
    public List<Product> getProductsByCID(String cid) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?) " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id IN " +
                "(SELECT category_id FROM Categories WHERE parent_id = ?))";
        try {
            if (cid == null || cid.isEmpty()) return getAllProducts();
            PreparedStatement st = connection.prepareStatement(sql);
            int id = Integer.parseInt(cid);
            st.setInt(1, id);
            st.setInt(2, id);
            st.setInt(3, id);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent") // Thêm cột giảm giá
                ));
            }
        } catch (SQLException | NumberFormatException e) {
            System.out.println("Lỗi getProductsByCID: " + e.getMessage());
        }
        return list;
    }

    public List<Product> getTop20ProductsByCID(int cid) {
        List<Product> list = new ArrayList<>();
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
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent") // Thêm cột giảm giá
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getTop5Products: " + e.getMessage());
        }
        return list;
    }

    public List<Product> getRelatedProducts(int cid, int pid) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT TOP 4 * FROM Products "
                + "WHERE product_id != ? "
                + "ORDER BY CASE WHEN category_id = ? THEN 0 ELSE 1 END, NEWID()";

        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, pid);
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
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent")
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getRelatedProducts: " + e.getMessage());
        }
        return list;
    }

    // Hàm xóa sản phẩm (Dành cho Admin)
    public void deleteProduct(int id) {
        String sql = "DELETE FROM Products WHERE product_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi deleteProduct: " + e.getMessage());
        }
    }

    // Hàm thêm sản phẩm (Đã thêm discount_percent)
    public void insertProduct(String name, double price, int quantity, String image, String description, int categoryId, int discountPercent) {
        String sql = "INSERT INTO Products (product_name, price, quantity, image_url, description, category_id, discount_percent) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try {
            java.sql.PreparedStatement st = connection.prepareStatement(sql);
            st.setNString(1, name);
            st.setDouble(2, price);
            st.setInt(3, quantity);
            st.setString(4, image);
            st.setNString(5, description);
            st.setInt(6, categoryId);
            st.setInt(7, discountPercent);

            st.executeUpdate();
        } catch (java.sql.SQLException e) {
            System.out.println("Lỗi insertProduct: " + e.getMessage());
        }
    }

    // Tìm kiếm sản phẩm theo tên (Dành cho Admin)
    public List<Product> searchProductsByName(String txtSearch) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE product_name LIKE ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setNString(1, "%" + txtSearch + "%");
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent")
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi searchProductsByName: " + e.getMessage());
        }
        return list;
    }

    // Cập nhật thông tin sản phẩm (Đã thêm discount_percent)
    public void updateProduct(int id, String name, double price, int quantity, String image, String description, int categoryId, int discountPercent) {
        String sql = "UPDATE Products SET product_name=?, price=?, quantity=?, image_url=?, description=?, category_id=?, discount_percent=? "
                + "WHERE product_id=?";
        try {
            java.sql.PreparedStatement st = connection.prepareStatement(sql);
            st.setNString(1, name);
            st.setDouble(2, price);
            st.setInt(3, quantity);
            st.setString(4, image);
            st.setNString(5, description);
            st.setInt(6, categoryId);
            st.setInt(7, discountPercent);
            st.setInt(8, id);

            st.executeUpdate();
        } catch (java.sql.SQLException e) {
            System.out.println("Lỗi updateProduct: " + e.getMessage());
        }
    }

    // 1. Lấy sản phẩm theo từng trang
    public List<Product> getProductsByPage(int index) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products ORDER BY product_id " +
                "OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, (index - 1) * 20);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Product(
                        rs.getInt("product_id"),
                        rs.getNString("product_name"),
                        rs.getDouble("price"),
                        rs.getInt("quantity"),
                        rs.getString("image_url"),
                        rs.getNString("description"),
                        rs.getInt("category_id"),
                        rs.getInt("discount_percent") // Thêm cột giảm giá
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductsByPage: " + e.getMessage());
        }
        return list;
    }

    // 2. Đếm tổng số lượng sản phẩm để tính tổng số trang
    public int getTotalProducts() {
        String sql = "SELECT COUNT(*) FROM Products";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getTotalProducts: " + e.getMessage());
        }
        return 0;
    }

    public List<String> getProductImages(int productId) {
        List<String> listImages = new ArrayList<>();
        String query = "SELECT image_url FROM ProductImages WHERE product_id = ? ORDER BY is_main DESC";
        try {
            PreparedStatement ps = connection.prepareStatement(query);
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                listImages.add(rs.getString("image_url"));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductImages: " + e.getMessage());
        }
        return listImages;
    }

    public List<Product> getTop10Featured() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT TOP 10 p.*, ISNULL(SUM(od.quantity), 0) AS total_sold " +
                "FROM Products p " +
                "LEFT JOIN OrderDetails od ON p.product_id = od.product_id " +
                "GROUP BY p.product_id, p.product_name, p.image_url, p.price, p.description, p.category_id, p.quantity, p.discount_percent " +
                "ORDER BY total_sold DESC, NEWID()";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Product p = new Product();
                p.setProduct_id(rs.getInt("product_id"));
                p.setProduct_name(rs.getString("product_name"));
                p.setPrice(rs.getDouble("price"));
                p.setQuantity(rs.getInt("quantity"));
                p.setImage_url(rs.getString("image_url"));
                p.setDescription(rs.getString("description"));
                p.setCategory_id(rs.getInt("category_id"));
                p.setDiscount_percent(rs.getInt("discount_percent")); // Thêm cột giảm giá

                list.add(p);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Đếm tổng số lượng sản phẩm trong hệ thống
    public int countTotalProducts() {
        String sql = "SELECT COUNT(*) FROM Products";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi countTotalProducts: " + e.getMessage());
        }
        return 0;
    }
}