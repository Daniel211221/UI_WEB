package dal;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Product;

public class ProductDAO extends DBContext {

    // 1. Lấy tất cả sản phẩm
    public List<Product> getAllProducts() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            while (rs.next()) {
                list.add(mapProduct(rs));
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getAllProducts: " + e.getMessage());
        }
        return list;
    }

    // 2. Lấy sản phẩm theo ID
    public Product getProductById(int id) {
        String sql = "SELECT * FROM Products WHERE product_id = ?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);

            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return mapProduct(rs);
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getProductById: " + e.getMessage());
        }
        return null;
    }

    // 3. Lọc theo category (đa cấp)
    public List<Product> getProductsByCID(String cid) {
        List<Product> list = new ArrayList<>();

        if (cid == null || cid.isEmpty()) return getAllProducts();

        String sql = "SELECT * FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?) " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id IN " +
                "(SELECT category_id FROM Categories WHERE parent_id = ?))";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            int id = Integer.parseInt(cid);

            st.setInt(1, id);
            st.setInt(2, id);
            st.setInt(3, id);

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }

        } catch (SQLException | NumberFormatException e) {
            System.out.println("Lỗi getProductsByCID: " + e.getMessage());
        }
        return list;
    }

    // 4. Top 20 theo category
    public List<Product> getTop20ProductsByCID(int cid) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT TOP 20 * FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?)";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, cid);
            st.setInt(2, cid);

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getTop20ProductsByCID: " + e.getMessage());
        }
        return list;
    }

    // 5. Sản phẩm liên quan
    public List<Product> getRelatedProducts(int cid, int pid) {
        List<Product> list = new ArrayList<>();

        String sql = "SELECT TOP 4 * FROM Products " +
                "WHERE product_id != ? " +
                "ORDER BY CASE WHEN category_id = ? THEN 0 ELSE 1 END, NEWID()";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, pid);
            st.setInt(2, cid);

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getRelatedProducts: " + e.getMessage());
        }
        return list;
    }

    // 6. Xóa sản phẩm (có transaction)
    public void deleteProduct(int id) {
        String sqlDeleteImages = "DELETE FROM ProductImages WHERE product_id = ?";
        String sqlDeleteProduct = "DELETE FROM Products WHERE product_id = ?";

        try {
            connection.setAutoCommit(false);

            try (PreparedStatement st1 = connection.prepareStatement(sqlDeleteImages);
                 PreparedStatement st2 = connection.prepareStatement(sqlDeleteProduct)) {

                st1.setInt(1, id);
                st1.executeUpdate();

                st2.setInt(1, id);
                st2.executeUpdate();

                connection.commit();

            } catch (SQLException e) {
                connection.rollback();
                throw e;
            } finally {
                connection.setAutoCommit(true);
            }

        } catch (SQLException e) {
            System.out.println("Lỗi deleteProduct: " + e.getMessage());
        }
    }

    // 7. Thêm sản phẩm + trả ID
    public int insertProductReturnId(String name, double price, int quantity,
                                     String image, String description,
                                     int categoryId, int discountPercent) {

        String sql = "INSERT INTO Products (product_name, price, quantity, image_url, description, category_id, discount_percent) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (PreparedStatement st = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            st.setNString(1, name);
            st.setDouble(2, price);
            st.setInt(3, quantity);
            st.setString(4, image);
            st.setNString(5, description);
            st.setInt(6, categoryId);
            st.setInt(7, discountPercent);

            int affectedRows = st.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet rs = st.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi insertProductReturnId: " + e.getMessage());
        }
        return 0;
    }

    // 8. Thêm ảnh
    public void insertProductImage(int productId, String imageUrl, int isMain) {
        String sql = "INSERT INTO ProductImages (product_id, image_url, is_main) VALUES (?, ?, ?)";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setString(2, imageUrl);
            st.setInt(3, isMain);
            st.executeUpdate();

        } catch (SQLException e) {
            System.out.println("Lỗi insertProductImage: " + e.getMessage());
        }
    }

    // 9. Lấy ảnh sản phẩm
    public List<String> getProductImages(int productId) {
        List<String> list = new ArrayList<>();
        String sql = "SELECT image_url FROM ProductImages WHERE product_id = ? ORDER BY is_main DESC";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(rs.getString("image_url"));
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getProductImages: " + e.getMessage());
        }
        return list;
    }

    // 10. Search
    public List<Product> searchProductsByName(String txt) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE product_name LIKE ?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, "%" + txt + "%");

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi searchProductsByName: " + e.getMessage());
        }
        return list;
    }

    // 11. Update
    public void updateProduct(int id, String name, double price, int quantity,
                              String image, String description,
                              int categoryId, int discountPercent) {

        String sql = "UPDATE Products SET product_name=?, price=?, quantity=?, image_url=?, description=?, category_id=?, discount_percent=? WHERE product_id=?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, name);
            st.setDouble(2, price);
            st.setInt(3, quantity);
            st.setString(4, image);
            st.setNString(5, description);
            st.setInt(6, categoryId);
            st.setInt(7, discountPercent);
            st.setInt(8, id);

            st.executeUpdate();

        } catch (SQLException e) {
            System.out.println("Lỗi updateProduct: " + e.getMessage());
        }
    }

    // 12. Phân trang
    public List<Product> getProductsByPage(int index) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products ORDER BY product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, (index - 1) * 20);

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getProductsByPage: " + e.getMessage());
        }
        return list;
    }

    // 13. Đếm tổng
    public int countTotalProducts() {
        String sql = "SELECT COUNT(*) FROM Products";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            if (rs.next()) return rs.getInt(1);

        } catch (SQLException e) {
            System.out.println("Lỗi countTotalProducts: " + e.getMessage());
        }
        return 0;
    }

    // 14. Map dữ liệu (giảm lặp code)
    private Product mapProduct(ResultSet rs) throws SQLException {
        return new Product(
                rs.getInt("product_id"),
                rs.getNString("product_name"),
                rs.getDouble("price"),
                rs.getInt("quantity"),
                rs.getString("image_url"),
                rs.getNString("description"),
                rs.getInt("category_id"),
                rs.getInt("discount_percent")
        );
    }
    // 15. Lấy danh sách 10 sản phẩm nổi bật (Dựa trên số lượng bán hoặc ngẫu nhiên)
    public List<Product> getTop10Featured() {
        List<Product> list = new ArrayList<>();
        // SQL này lấy ra 10 sản phẩm ngẫu nhiên hoặc bạn có thể sửa thành ORDER BY sold_count DESC nếu có cột đó
        String sql = "SELECT TOP 10 * FROM Products ORDER BY NEWID()";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            while (rs.next()) {
                list.add(mapProduct(rs));
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getTop10Featured: " + e.getMessage());
        }
        return list;
    }

    // 16. Lấy danh sách ảnh phụ (is_main = 0)
    public List<String> getExtraImages(int productId) {
        List<String> list = new ArrayList<>();
        String sql = "SELECT image_url FROM ProductImages WHERE product_id = ? AND is_main = 0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(rs.getString("image_url"));
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getExtraImages: " + e.getMessage());
        }
        return list;
    }

    // 17. Xóa 1 ảnh phụ cụ thể
    public void deleteExtraImage(int productId, String imageUrl) {
        String sql = "DELETE FROM ProductImages WHERE product_id = ? AND image_url = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setString(2, imageUrl);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi deleteExtraImage: " + e.getMessage());
        }
    }

    // 18. Cập nhật ảnh chính trong bảng ProductImages (is_main = 1)
    public void updateMainImage(int productId, String newImageUrl) {
        String updateSql = "UPDATE ProductImages SET image_url = ? WHERE product_id = ? AND is_main = 1";
        String insertSql = "INSERT INTO ProductImages (product_id, image_url, is_main) VALUES (?, ?, 1)";

        try {
            // Thực hiện Update trước
            try (PreparedStatement stUpdate = connection.prepareStatement(updateSql)) {
                stUpdate.setString(1, newImageUrl);
                stUpdate.setInt(2, productId);
                int affectedRows = stUpdate.executeUpdate();

                // Nếu affectedRows == 0 nghĩa là chưa có ảnh is_main = 1 trong bảng ProductImages
                if (affectedRows == 0) {
                    try (PreparedStatement stInsert = connection.prepareStatement(insertSql)) {
                        stInsert.setInt(1, productId);
                        stInsert.setString(2, newImageUrl);
                        stInsert.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi updateMainImage: " + e.getMessage());
        }
    }


    // 19. Lấy danh sách sản phẩm đang giảm giá
    public List<Product> getDiscountedProducts() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE discount_percent > 0 ORDER BY discount_percent DESC";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            while (rs.next()) {
                list.add(mapProduct(rs));
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getDiscountedProducts: " + e.getMessage());
        }
        return list;
    }

    // 20. Tìm kiếm sản phẩm có phân trang
    public List<Product> searchByNamePaging(String txt, int index) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE product_name LIKE ? " +
                "ORDER BY product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, "%" + txt + "%");
            st.setInt(2, (index - 1) * 20);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi searchByNamePaging: " + e.getMessage());
        }
        return list;
    }

    // 21. Đếm tổng số sản phẩm tìm thấy (để tính endPage cho Search)
    public int countSearch(String txt) {
        String sql = "SELECT COUNT(*) FROM Products WHERE product_name LIKE ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, "%" + txt + "%");
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi countSearch: " + e.getMessage());
        }
        return 0;
    }

    // 22. Lọc sản phẩm theo Category có phân trang (Hỗ trợ đa cấp)
    public List<Product> getProductsByCIDPaging(String cid, int index) {
        List<Product> list = new ArrayList<>();
        int id = Integer.parseInt(cid);
        String sql = "SELECT * FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?) " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id IN " +
                "(SELECT category_id FROM Categories WHERE parent_id = ?)) " +
                "ORDER BY product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            st.setInt(2, id);
            st.setInt(3, id);
            st.setInt(4, (index - 1) * 20);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductsByCIDPaging: " + e.getMessage());
        }
        return list;
    }

    // 23. Đếm tổng số sản phẩm thuộc Category (để tính endPage cho Category)
    public int countTotalByCategory(String cid) {
        int id = Integer.parseInt(cid);
        String sql = "SELECT COUNT(*) FROM Products WHERE category_id = ? " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id = ?) " +
                "OR category_id IN (SELECT category_id FROM Categories WHERE parent_id IN " +
                "(SELECT category_id FROM Categories WHERE parent_id = ?))";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            st.setInt(2, id);
            st.setInt(3, id);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi countTotalByCategory: " + e.getMessage());
        }
        return 0;
    }
}