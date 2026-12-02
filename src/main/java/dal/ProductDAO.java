package dal;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Product;

public class ProductDAO extends DBContext {

    // 1. Lấy tất cả sản phẩm
    public List<Product> getAllProducts() {
        List<Product> list = new ArrayList<>();
        String sql = """
        SELECT p.*, STRING_AGG(CAST(pa.attribute_id AS VARCHAR), ',') AS all_attributes
        FROM Products p
        LEFT JOIN ProductAttributes pa ON p.product_id = pa.product_id
        GROUP BY p.product_id, p.product_name, p.price, p.discount_percent,
                 p.quantity, p.image_url, p.description, p.category_id,
                 p.brand_id, p.status_prod, p.created_at
        """;

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            while (rs.next()) {
                list.add(mapProductWithGroup(rs));
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getAllProducts: " + e.getMessage());
        }
        return list;
    }

    // 2. Lấy sản phẩm theo ID
    public Product getProductById(int id) {
        String sql = """
            SELECT p.*, STRING_AGG(CAST(pa.attribute_id AS VARCHAR), ',') AS all_attributes
            FROM Products p
            LEFT JOIN ProductAttributes pa ON p.product_id = pa.product_id
            WHERE p.product_id = ?
            GROUP BY p.product_id, p.product_name, p.price, p.discount_percent,
                     p.quantity, p.image_url, p.description, p.category_id,
                     p.brand_id, p.status_prod, p.created_at
        """;

        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapProductWithGroup(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // 3. Sản phẩm liên quan
    public List<Product> getRelatedProducts(int categoryId, int brandId, int attributeId, int currentProductId) {
        List<Product> list = new ArrayList<>();

        String sql = "SELECT TOP 5 p.* FROM Products p "
                + "WHERE p.product_id != ? AND ("
                + "    p.category_id = ? "
                + "    OR p.brand_id = ? "
                + "    OR (? > 0 AND p.product_id IN (SELECT product_id FROM ProductAttributes WHERE attribute_id = ?))"
                + ") "
                + "ORDER BY ("
                + "    (CASE WHEN p.category_id = ? THEN 1 ELSE 0 END) + "
                + "    (CASE WHEN p.brand_id = ? THEN 1 ELSE 0 END) + "
                + "    (CASE WHEN ? > 0 AND EXISTS (SELECT 1 FROM ProductAttributes pa WHERE pa.product_id = p.product_id AND pa.attribute_id = ?) THEN 1 ELSE 0 END)"
                + ") DESC";

        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, currentProductId);
            ps.setInt(2, categoryId);
            ps.setInt(3, brandId);
            ps.setInt(4, attributeId);
            ps.setInt(5, attributeId);
            ps.setInt(6, categoryId);
            ps.setInt(7, brandId);
            ps.setInt(8, attributeId);
            ps.setInt(9, attributeId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 4. XÓA SẢN PHẨM
    public void deleteProduct(int id) {
        if (connection == null) return;
        String sqlDeleteAttrs = "DELETE FROM ProductAttributes WHERE product_id = ?";
        String sqlDeleteImages = "DELETE FROM productImages WHERE product_id = ?";
        String sqlDeleteProduct = "DELETE FROM Products WHERE product_id = ?";

        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            try (PreparedStatement st0 = connection.prepareStatement(sqlDeleteAttrs);
                 PreparedStatement st1 = connection.prepareStatement(sqlDeleteImages);
                 PreparedStatement st2 = connection.prepareStatement(sqlDeleteProduct)) {

                st0.setInt(1, id);
                st0.executeUpdate();

                st1.setInt(1, id);
                st1.executeUpdate();

                st2.setInt(1, id);
                st2.executeUpdate();

                connection.commit();
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            } finally {
                connection.setAutoCommit(oldAutoCommit);
            }

        } catch (SQLException e) {
            System.out.println("Lỗi deleteProduct: " + e.getMessage());
        }
    }

    // 5. THÊM MỚI SẢN PHẨM
    public int insertProduct(Product p) {
        String sql = """
            INSERT INTO Products
            (product_name, price, discount_percent, quantity, image_url, description, category_id, brand_id, status_prod)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)
        """;

        try (PreparedStatement st = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            st.setNString(1, p.getProduct_name());
            st.setDouble(2, p.getPrice());
            st.setInt(3, p.getDiscount_percent());
            st.setInt(4, p.getQuantity());
            st.setString(5, p.getImage_url());
            st.setNString(6, p.getDescription());
            st.setInt(7, p.getCategory_id());
            st.setInt(8, p.getBrand_id());

            int affectedRows = st.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet rs = st.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi insertProduct: " + e.getMessage());
        }
        return 0;
    }

    // 6. Thêm ảnh vào bảng phụ
    public void insertProductImage(int productId, String imageUrl, int isMain) {
        String sql = "INSERT INTO productImages (product_id, image_url, is_main) VALUES (?, ?, ?)";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setString(2, imageUrl);
            st.setInt(3, isMain);
            st.executeUpdate();

        } catch (SQLException e) {
            System.out.println("Lỗi insertProductImage: " + e.getMessage());
        }
    }

    // 7. Lấy ảnh sản phẩm
    public List<String> getProductImages(int productId) {
        List<String> list = new ArrayList<>();
        String sql = "SELECT image_url FROM productImages WHERE product_id = ? ORDER BY is_main DESC";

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

    // 8. Search theo tên
    public List<Product> searchProductsByName(String txt) {
        List<Product> list = new ArrayList<>();
        String sql = """
        SELECT p.*, STRING_AGG(CAST(pa.attribute_id AS VARCHAR), ',') AS all_attributes
        FROM Products p
        LEFT JOIN ProductAttributes pa ON p.product_id = pa.product_id
        WHERE p.product_name LIKE ?
        GROUP BY p.product_id, p.product_name, p.price, p.discount_percent,
                 p.quantity, p.image_url, p.description, p.category_id,
                 p.brand_id, p.status_prod, p.created_at
        """;

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, "%" + txt + "%");

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProductWithGroup(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi searchProductsByName: " + e.getMessage());
        }
        return list;
    }

    // 9. Cập nhật sản phẩm
    public void updateProduct(Product p) {
        String sql = "UPDATE Products SET product_name=?, price=?, quantity=?, image_url=?, description=?, "
                + "category_id=?, discount_percent=?, brand_id=?, status_prod=? WHERE product_id=?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, p.getProduct_name());
            st.setDouble(2, p.getPrice());
            st.setInt(3, p.getQuantity());
            st.setString(4, p.getImage_url());
            st.setNString(5, p.getDescription());
            st.setInt(6, p.getCategory_id());
            st.setInt(7, p.getDiscount_percent());
            st.setInt(8, p.getBrand_id());
            st.setInt(9, p.getStatus_prod());
            st.setInt(10, p.getProduct_id());

            st.executeUpdate();

        } catch (SQLException e) {
            System.out.println("Lỗi updateProduct: " + e.getMessage());
        }
    }

    // 10. Phân trang tất cả sản phẩm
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

    // 11. Đếm tổng số sản phẩm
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

    // 12. Lấy danh sách 10 sản phẩm nổi bật ngẫu nhiên
    public List<Product> getTop10Featured() {
        List<Product> list = new ArrayList<>();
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

    // 13. Lấy danh sách ảnh phụ (is_main = 0)
    public List<String> getExtraImages(int productId) {
        List<String> list = new ArrayList<>();
        String sql = "SELECT image_url FROM productImages WHERE product_id = ? AND is_main = 0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(rs.getString("image_url"));
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getExtraImages:");
            e.printStackTrace();
        }
        return list;
    }

    // 14. Xóa toàn bộ ảnh phụ để chuẩn bị cập nhật mới
    public void deleteExtraImages(int productId) {
        String sql = "DELETE FROM productImages WHERE product_id = ? AND is_main = 0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi deleteExtraImages: " + e.getMessage());
        }
    }

    // 15. Cập nhật hoặc chèn ảnh chính vào bảng productImages
    public void updateMainImage(int productId, String newImageUrl) {
        String updateSql = "UPDATE productImages SET image_url = ? WHERE product_id = ? AND is_main = 1";
        String insertSql = "INSERT INTO productImages (product_id, image_url, is_main) VALUES (?, ?, 1)";

        try {
            try (PreparedStatement stUpdate = connection.prepareStatement(updateSql)) {
                stUpdate.setString(1, newImageUrl);
                stUpdate.setInt(2, productId);
                int affectedRows = stUpdate.executeUpdate();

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

    // 16. Lấy danh sách sản phẩm đang giảm giá
    public List<Product> getDiscountedProducts() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE discount_percent > 0 AND status_prod = 1";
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

    // 17. Tìm kiếm sản phẩm có phân trang
    public List<Product> searchByNamePaging(String txt, int index) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE product_name LIKE ? ORDER BY product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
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

    // 18. Đếm tổng số sản phẩm tìm thấy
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

    // 19. Lọc sản phẩm theo Category có phân trang
    public List<Product> getProductsByCIDPaging(String cid, int index) {
        List<Product> list = new ArrayList<>();
        if (cid == null || cid.isEmpty()) return list;

        String sql = "SELECT * FROM Products WHERE category_id = ? ORDER BY product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, Integer.parseInt(cid));
            st.setInt(2, (index - 1) * 20);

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

    // 20. Đếm tổng số sản phẩm thuộc Category
    public int countTotalByCategory(String cid) {
        String sql = "SELECT COUNT(*) FROM Products WHERE category_id = ?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, Integer.parseInt(cid));

            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi countTotalByCategory: " + e.getMessage());
        }
        return 0;
    }

    // 21. Lấy sản phẩm theo Thương hiệu và Danh mục (có phân trang)
    public List<Product> getProductsByBrandAndCate(int brandId, int cateId, int index) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products WHERE brand_id = ? AND category_id = ? " +
                "ORDER BY product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, brandId);
            st.setInt(2, cateId);
            st.setInt(3, (index - 1) * 20);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) list.add(mapProduct(rs));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductsByBrandAndCate: " + e.getMessage());
        }
        return list;
    }

    // 22. Đếm tổng số sản phẩm theo Thương hiệu và Danh mục
    public int countTotalByBrandAndCate(int brandId, int cateId) {
        String sql = "SELECT COUNT(*) FROM Products WHERE brand_id = ? AND category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, brandId);
            st.setInt(2, cateId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi countTotalByBrandAndCate: " + e.getMessage());
        }
        return 0;
    }

    // 23. Lấy sản phẩm theo Thuộc tính và Danh mục (có phân trang)
    public List<Product> getProductsByAttributeAndCate(int attrId, int cateId, int index) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT p.* FROM Products p JOIN ProductAttributes pa ON p.product_id = pa.product_id " +
                "WHERE pa.attribute_id = ? AND p.category_id = ? " +
                "ORDER BY p.product_id OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, attrId);
            st.setInt(2, cateId);
            st.setInt(3, (index - 1) * 20);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) list.add(mapProduct(rs));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getProductsByAttributeAndCate: " + e.getMessage());
        }
        return list;
    }

    // 24. Đếm tổng số sản phẩm theo Thuộc tính và Danh mục
    public int countTotalByAttributeAndCate(int attrId, int cateId) {
        String sql = "SELECT COUNT(DISTINCT p.product_id) FROM Products p JOIN ProductAttributes pa ON p.product_id = pa.product_id " +
                "WHERE pa.attribute_id = ? AND p.category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, attrId);
            st.setInt(2, cateId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi countTotalByAttributeAndCate: " + e.getMessage());
        }
        return 0;
    }

    // 25. Kiểm tra sự tồn tại của Thuộc tính sản phẩm
    public boolean checkProductAttributeExists(int productId, int attributeId) {
        String sql = "SELECT COUNT(*) FROM ProductAttributes WHERE product_id = ? AND attribute_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setInt(2, attributeId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.out.println("Lỗi checkProductAttributeExists: " + e.getMessage());
        }
        return false;
    }

    // 26. Cập nhật Thuộc tính sản phẩm
    public void updateProductAttribute(int productId, int attributeId) {
        if (connection == null) return;
        String sqlDelete = "DELETE FROM ProductAttributes WHERE product_id = ?";
        String sqlInsert = "INSERT INTO ProductAttributes (product_id, attribute_id) VALUES (?, ?)";
        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);
            try (PreparedStatement stDel = connection.prepareStatement(sqlDelete);
                 PreparedStatement stIns = connection.prepareStatement(sqlInsert)) {

                stDel.setInt(1, productId);
                stDel.executeUpdate();

                if (attributeId > 0) {
                    stIns.setInt(1, productId);
                    stIns.setInt(2, attributeId);
                    stIns.executeUpdate();
                }
                connection.commit();
            } catch (SQLException ex) {
                connection.rollback();
                throw ex;
            } finally {
                connection.setAutoCommit(oldAutoCommit);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi updateProductAttribute: " + e.getMessage());
        }
    }

    // 27. Hàm lấy TOÀN BỘ ảnh của một sản phẩm
    public List<String> getAllImageUrlsByProductId(int productId) {
        List<String> list = new ArrayList<>();
        String sql = "SELECT image_url FROM Products WHERE product_id = ? " +
                "UNION ALL " +
                "SELECT image_url FROM productImages WHERE product_id = ?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setInt(2, productId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(rs.getString("image_url"));
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getAllImageUrlsByProductId: " + e.getMessage());
        }
        return list;
    }

    // ==========================================
    // 28. LỌC ĐỘNG TỔNG HỢP (DYNAMIC FILTER)
    // ==========================================
    public List<Product> filterProductsDynamic(String cateID, String brandId, String priceRange, String sortBy, String cpu, String ram, String storage, String txtSearch, int index) {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM Products WHERE status_prod = 1 ");
        List<Object> params = new ArrayList<>();

        if (txtSearch != null && !txtSearch.trim().isEmpty()) {
            sql.append(" AND product_name LIKE ? ");
            params.add("%" + txtSearch.trim() + "%");
        }
        if (cateID != null && !cateID.trim().isEmpty()) {
            sql.append(" AND category_id = ? ");
            params.add(Integer.parseInt(cateID.trim()));
        }
        if (brandId != null && !brandId.trim().isEmpty()) {
            sql.append(" AND brand_id = ? ");
            params.add(Integer.parseInt(brandId.trim()));
        }
        if (priceRange != null && !priceRange.trim().isEmpty()) {
            if (priceRange.equals("under15")) sql.append(" AND price < 15000000 ");
            else if (priceRange.equals("15to25")) sql.append(" AND price >= 15000000 AND price <= 25000000 ");
            else if (priceRange.equals("above25")) sql.append(" AND price > 25000000 ");
        }
        if (cpu != null && !cpu.trim().isEmpty()) {
            sql.append(" AND (product_name LIKE ? OR description LIKE ?) ");
            params.add("%" + cpu.trim() + "%");
            params.add("%" + cpu.trim() + "%");
        }
        if (ram != null && !ram.trim().isEmpty()) {
            sql.append(" AND (product_name LIKE ? OR description LIKE ?) ");
            params.add("%" + ram.trim() + "%");
            params.add("%" + ram.trim() + "%");
        }
        if (storage != null && !storage.trim().isEmpty()) {
            sql.append(" AND (product_name LIKE ? OR description LIKE ?) ");
            params.add("%" + storage.trim() + "%");
            params.add("%" + storage.trim() + "%");
        }

        if (sortBy != null && !sortBy.trim().isEmpty()) {
            if (sortBy.equals("priceAsc")) sql.append(" ORDER BY price ASC ");
            else if (sortBy.equals("priceDesc")) sql.append(" ORDER BY price DESC ");
            else if (sortBy.equals("newest")) sql.append(" ORDER BY created_at DESC ");
            else sql.append(" ORDER BY product_id DESC ");
        } else {
            sql.append(" ORDER BY product_id DESC ");
        }

        sql.append(" OFFSET ? ROWS FETCH NEXT 20 ROWS ONLY");
        params.add((index - 1) * 20);

        try (PreparedStatement st = connection.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                st.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) list.add(mapProduct(rs));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi filterProductsDynamic: " + e.getMessage());
        }
        return list;
    }

    // ==========================================
    // 29. ĐẾM TỔNG SỐ LƯỢNG LỌC ĐỘNG
    // ==========================================
    public int countFilterProductsDynamic(String cateID, String brandId, String priceRange, String cpu, String ram, String storage, String txtSearch) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM Products WHERE status_prod = 1 ");
        List<Object> params = new ArrayList<>();

        if (txtSearch != null && !txtSearch.trim().isEmpty()) {
            sql.append(" AND product_name LIKE ? ");
            params.add("%" + txtSearch.trim() + "%");
        }
        if (cateID != null && !cateID.trim().isEmpty()) {
            sql.append(" AND category_id = ? ");
            params.add(Integer.parseInt(cateID.trim()));
        }
        if (brandId != null && !brandId.trim().isEmpty()) {
            sql.append(" AND brand_id = ? ");
            params.add(Integer.parseInt(brandId.trim()));
        }
        if (priceRange != null && !priceRange.trim().isEmpty()) {
            if (priceRange.equals("under15")) sql.append(" AND price < 15000000 ");
            else if (priceRange.equals("15to25")) sql.append(" AND price >= 15000000 AND price <= 25000000 ");
            else if (priceRange.equals("above25")) sql.append(" AND price > 25000000 ");
        }
        if (cpu != null && !cpu.trim().isEmpty()) {
            sql.append(" AND (product_name LIKE ? OR description LIKE ?) ");
            params.add("%" + cpu.trim() + "%");
            params.add("%" + cpu.trim() + "%");
        }
        if (ram != null && !ram.trim().isEmpty()) {
            sql.append(" AND (product_name LIKE ? OR description LIKE ?) ");
            params.add("%" + ram.trim() + "%");
            params.add("%" + ram.trim() + "%");
        }
        if (storage != null && !storage.trim().isEmpty()) {
            sql.append(" AND (product_name LIKE ? OR description LIKE ?) ");
            params.add("%" + storage.trim() + "%");
            params.add("%" + storage.trim() + "%");
        }

        try (PreparedStatement st = connection.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                st.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi countFilterProductsDynamic: " + e.getMessage());
        }
        return 0;
    }

    // ==========================================
    // UTILITY METHODS
    // ==========================================
    private Product mapProduct(ResultSet rs) throws SQLException {
        Product p = new Product(
                rs.getInt("product_id"),
                rs.getNString("product_name"),
                rs.getDouble("price"),
                rs.getInt("quantity"),
                rs.getString("image_url"),
                rs.getNString("description"),
                rs.getInt("category_id"),
                rs.getInt("discount_percent"),
                rs.getInt("brand_id"),
                rs.getInt("status_prod"),
                rs.getTimestamp("created_at")
        );

        try {
            p.setAttribute_id(rs.getInt("attribute_id"));
        } catch (SQLException e) {
        }
        return p;
    }

    private Product mapProductWithGroup(ResultSet rs) throws SQLException {
        Product p = new Product(
                rs.getInt("product_id"),
                rs.getNString("product_name"),
                rs.getDouble("price"),
                rs.getInt("quantity"),
                rs.getString("image_url"),
                rs.getNString("description"),
                rs.getInt("category_id"),
                rs.getInt("discount_percent"),
                rs.getInt("brand_id"),
                rs.getInt("status_prod"),
                rs.getTimestamp("created_at")
        );

        String allAttrs = rs.getString("all_attributes");
        if (allAttrs != null && !allAttrs.isEmpty()) {
            String firstAttrId = allAttrs.split(",")[0];
            p.setAttribute_id(Integer.parseInt(firstAttrId));
        } else {
            p.setAttribute_id(0);
        }
        return p;
    }

    public void updateProductQuantity(int productId, int quantityPurchased) {
        String sql = "UPDATE Products SET quantity = quantity - ? WHERE product_id = ? AND quantity >= ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, quantityPurchased);
            st.setInt(2, productId);
            st.setInt(3, quantityPurchased);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi updateProductQuantity: " + e.getMessage());
        }
    }
}