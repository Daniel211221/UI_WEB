package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Category;

public class CategoryDAO extends DBContext {

    // 1. Lấy Menu đa cấp (3 cấp) kèm sản phẩm hiển thị trang chủ
    public List<Category> getMenuCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories WHERE parent_id IS NULL OR parent_id = 0";
        ProductDAO pdao = new ProductDAO();

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                Category c1 = new Category();
                int c1Id = rs.getInt("category_id");
                c1.setCategory_id(c1Id);
                c1.setCategory_name(rs.getNString("category_name"));
                c1.setDescription(rs.getNString("description"));

                // Lấy Cấp 2
                List<Category> listC2 = getSubCategoriesByParentId(c1Id);
                for (Category c2 : listC2) {
                    // Lấy Cấp 3 cho từng thằng Cấp 2
                    List<Category> listC3 = getSubCategoriesByParentId(c2.getCategory_id());
                    c2.setSubCategories(listC3);
                }
                c1.setSubCategories(listC2);
                c1.setTopProducts(pdao.getTop20ProductsByCID(c1Id));
                list.add(c1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getMenuCategories: " + e.getMessage());
        }
        return list;
    }

    // 2. Lấy danh sách danh mục con dựa trên ID cha
    public List<Category> getSubCategoriesByParentId(int pid) {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories WHERE parent_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, pid);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    Category s = new Category();
                    s.setCategory_id(rs.getInt("category_id"));
                    s.setCategory_name(rs.getNString("category_name"));
                    s.setGroup_name(rs.getNString("group_name"));
                    s.setParent_id(rs.getInt("parent_id"));
                    list.add(s);
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getSubCategories: " + e.getMessage());
        }
        return list;
    }

    // 3. Lấy thông tin một danh mục theo ID
    public Category getCategoryById(int id) {
        String sql = "SELECT * FROM Categories WHERE category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    Category c = new Category();
                    c.setCategory_id(rs.getInt("category_id"));
                    c.setCategory_name(rs.getNString("category_name"));
                    c.setParent_id(rs.getInt("parent_id"));
                    c.setDescription(rs.getNString("description"));
                    c.setGroup_name(rs.getNString("group_name"));
                    return c;
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getCategoryById: " + e.getMessage());
        }
        return null;
    }

    // 4. Lấy toàn bộ danh mục (phẳng)
    public List<Category> getAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                Category c = new Category();
                c.setCategory_id(rs.getInt("category_id"));
                c.setCategory_name(rs.getNString("category_name"));
                c.setDescription(rs.getNString("description"));
                c.setParent_id(rs.getInt("parent_id"));
                c.setGroup_name(rs.getNString("group_name"));
                list.add(c);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getAll Categories: " + e.getMessage());
        }
        return list;
    }

    // 5. Lấy danh sách tổ tiên (Breadcrumb)
    public List<Category> getAncestors(int cid) {
        List<Category> ancestors = new ArrayList<>();
        int currentId = cid;
        while (currentId > 0) {
            Category cat = getCategoryById(currentId);
            if (cat != null) {
                ancestors.add(0, cat);
                currentId = cat.getParent_id();
            } else {
                break;
            }
        }
        return ancestors;
    }

    // 6. Thêm mới danh mục
    public void insert(Category c) {
        String sql = "INSERT INTO Categories (category_name, description, parent_id, group_name) VALUES (?, ?, ?, ?)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, c.getCategory_name());
            st.setNString(2, c.getDescription());
            if (c.getParent_id() <= 0) st.setNull(3, java.sql.Types.INTEGER);
            else st.setInt(3, c.getParent_id());
            st.setNString(4, c.getGroup_name());
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi insert Category: " + e.getMessage());
        }
    }

    // 7. Cập nhật danh mục
    public void update(Category c) {
        String sql = "UPDATE Categories SET category_name=?, description=?, parent_id=?, group_name=? WHERE category_id=?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, c.getCategory_name());
            st.setNString(2, c.getDescription());
            if (c.getParent_id() <= 0) st.setNull(3, java.sql.Types.INTEGER);
            else st.setInt(3, c.getParent_id());
            st.setNString(4, c.getGroup_name());
            st.setInt(5, c.getCategory_id());
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi update Category: " + e.getMessage());
        }
    }

    // 8. Xóa danh mục
    public void delete(int id) {
        String sql = "DELETE FROM Categories WHERE category_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi delete Category: " + e.getMessage());
        }
    }

    // 9. Lấy danh mục phân cấp kèm tiền tố "--" cho Admin (Sử dụng CTE)
    public List<Category> getAllHierarchical() {
        List<Category> list = new ArrayList<>();

        String sql = "WITH CategoryTree AS ( " +
                "    SELECT category_id, category_name, parent_id, 0 AS level, " +
                "           CAST(category_name AS NVARCHAR(255)) AS sort_path " +
                "    FROM Categories " +
                "    WHERE parent_id IS NULL OR parent_id = 0 " +

                "    UNION ALL " +

                "    SELECT c.category_id, c.category_name, c.parent_id, ct.level + 1, " +
                "           CAST(ct.sort_path + ' > ' + c.category_name AS NVARCHAR(255)) " +
                "    FROM Categories c " +
                "    INNER JOIN CategoryTree ct ON c.parent_id = ct.category_id " +
                ") " +
                "SELECT * FROM CategoryTree " +
                "ORDER BY sort_path " +
                "OPTION (MAXRECURSION 100)";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            while (rs.next()) {
                int level = rs.getInt("level");
                String originalName = rs.getNString("category_name");

                StringBuilder prefix = new StringBuilder();
                for (int i = 0; i < level; i++) {
                    prefix.append("-- ");
                }

                Category c = new Category();
                c.setCategory_id(rs.getInt("category_id"));
                c.setCategory_name(prefix.toString() + originalName);
                c.setParent_id(rs.getInt("parent_id"));

                list.add(c);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException(e);
        }

        return list;
    }
}