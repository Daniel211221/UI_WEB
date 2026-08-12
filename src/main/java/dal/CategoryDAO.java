package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Category;
import model.Brand;
import model.Attribute;

public class CategoryDAO extends DBContext {

    // Lấy toàn bộ danh mục phẳng kèm theo danh sách Thương hiệu và Nhu cầu của nó
    public List<Category> getAllCategory() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT category_id, category_name FROM Categories ORDER BY category_id";

        try (
                PreparedStatement st = connection.prepareStatement(sql);
                ResultSet rs = st.executeQuery()
        ) {
            while (rs.next()) {
                Category c = new Category();
                int catId = rs.getInt("category_id");
                c.setCategory_id(catId);
                c.setCategory_name(rs.getString("category_name"));

                // Nạp kèm dữ liệu thương hiệu và nhu cầu sử dụng
                c.setBrands(getBrandsByCategoryId(catId));
                c.setAttributes(getAttributesByCategoryId(catId));

                list.add(c);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getAll Categories: " + e.getMessage());
        }
        return list;
    }

    // Hàm phụ trợ lấy danh sách Brand theo category_id
    private List<Brand> getBrandsByCategoryId(int catId) {
        List<Brand> brands = new ArrayList<>();
        String sql = "SELECT brand_id, brand_name, category_id, status_brand FROM Brands WHERE category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, catId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Brand b = new Brand();
                    b.setBrand_id(rs.getInt("brand_id"));
                    b.setBrand_name(rs.getString("brand_name"));
                    // Thêm setter phù hợp với model Brand của bạn nếu cần
                    brands.add(b);
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getBrandsByCategoryId: " + e.getMessage());
        }
        return brands;
    }

    // Hàm phụ trợ lấy danh sách Attribute theo category_id
    private List<Attribute> getAttributesByCategoryId(int catId) {
        List<Attribute> attributes = new ArrayList<>();
        String sql = "SELECT attribute_id, attribute_name, attribute_type, category_id FROM Attributes WHERE category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, catId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Attribute a = new Attribute();
                    a.setAttribute_id(rs.getInt("attribute_id"));
                    a.setAttribute_name(rs.getString("attribute_name"));
                    // Thêm setter phù hợp với model Attribute của bạn nếu cần
                    attributes.add(a);
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getAttributesByCategoryId: " + e.getMessage());
        }
        return attributes;
    }

    // Lấy category theo id
    public Category getCategoryById(int id) {
        String sql = "SELECT category_id, category_name FROM Categories WHERE category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    Category c = new Category();
                    c.setCategory_id(rs.getInt("category_id"));
                    c.setCategory_name(rs.getString("category_name"));
                    c.setBrands(getBrandsByCategoryId(id));
                    c.setAttributes(getAttributesByCategoryId(id));
                    return c;
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getCategoryById: " + e.getMessage());
        }
        return null;
    }

    public void insert(Category c) {
        String sql = "INSERT INTO Categories(category_name) VALUES(?)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, c.getCategory_name());
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi insert Category: " + e.getMessage());
        }
    }

    public void update(Category c) {
        String sql = "UPDATE Categories SET category_name=? WHERE category_id=?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, c.getCategory_name());
            st.setInt(2, c.getCategory_id());
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi update Category: " + e.getMessage());
        }
    }

    public void delete(int id) {
        String sql = "DELETE FROM Categories WHERE category_id=?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi delete Category: " + e.getMessage());
        }
    }
}