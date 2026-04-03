package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Category;
import model.Product;

public class CategoryDAO extends DBContext {

    // 1. Lấy Menu kèm 5 sản phẩm hiển thị trang chủ
    public List<Category> getMenuCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories WHERE parent_id IS NULL";
        ProductDAO pdao = new ProductDAO();

        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Category c1 = new Category();
                int c1Id = rs.getInt("category_id");
                c1.setCategory_id(c1Id);
                c1.setCategory_name(rs.getNString("category_name"));
                c1.setDescription(rs.getNString("description"));

                // BƯỚC 2: Lấy danh mục Cấp 2 (Laptop Gaming, Laptop Văn phòng...)
                List<Category> listC2 = getSubCategoriesByParentId(c1Id);

                // BƯỚC 3: QUAN TRỌNG NHẤT - Lấy Cấp 3 (ASUS, MSI, Dell...) cho từng mục Cấp 2
                for (Category c2 : listC2) {
                    // Gọi lại hàm lấy con cho thằng Cấp 2
                    List<Category> listC3 = getSubCategoriesByParentId(c2.getCategory_id());
                    c2.setSubCategories(listC3); // Gán danh sách thương hiệu vào Cấp 2
                }

                // Gán danh sách Cấp 2 (đã có đủ Cấp 3 bên trong) vào Cấp 1
                c1.setSubCategories(listC2);

                // Giữ nguyên logic lấy sản phẩm cho trang chủ
                c1.setTopProducts(pdao.getTop20ProductsByCID(c1Id));

                list.add(c1);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getMenuCategories: " + e);
        }
        return list;
    }

    public List<Category> getSubCategoriesByParentId(int pid) {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories WHERE parent_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, pid);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Category s = new Category();
                s.setCategory_id(rs.getInt("category_id"));
                s.setCategory_name(rs.getNString("category_name"));
                s.setGroup_name(rs.getNString("group_name"));
                list.add(s);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getSubCategories: " + e);
        }
        return list;
    }

    // 3. Hàm lọc category theo id
    public Category getCategoryById(int id) {
        String sql = "SELECT * FROM Categories WHERE category_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                Category c = new Category();
                c.setCategory_id(rs.getInt("category_id"));
                c.setCategory_name(rs.getNString("category_name"));
                c.setParent_id(rs.getInt("parent_id"));
                return c;
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getCategoryById: " + e.getMessage());
        }
        return null;
    }

    public List<Category> getAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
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
    public List<Category> getAncestors(int cid) {
        List<Category> ancestors = new ArrayList<>();
        int currentId = cid;

        while (currentId > 0) {
            Category cat = getCategoryById(currentId);
            if (cat != null) {
                // Thêm vào vị trí 0 để danh sách có thứ tự từ Cha -> Con
                ancestors.add(0, cat);

                // Lấy parent_id để tiếp tục vòng lặp tìm cấp cao hơn
                currentId = cat.getParent_id();
            } else {
                break;
            }
        }
        return ancestors;
    }



    // Thêm mới danh mục
    public void insert(Category c) {
        String sql = "INSERT INTO Categories (category_id, category_name, description, parent_id, group_name) VALUES (?, ?, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, c.getCategory_id());
            st.setNString(2, c.getCategory_name());
            st.setNString(3, c.getDescription());
            if (c.getParent_id() == 0) st.setNull(4, java.sql.Types.INTEGER);
            else st.setInt(4, c.getParent_id());
            st.setNString(5, c.getGroup_name());
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi insert Category: " + e);
        }
    }

    // Cập nhật danh mục
    public void update(Category c) {
        String sql = "UPDATE Categories SET category_name=?, description=?, parent_id=?, group_name=? WHERE category_id=?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setNString(1, c.getCategory_name());
            st.setNString(2, c.getDescription());
            if (c.getParent_id() == 0) st.setNull(3, java.sql.Types.INTEGER);
            else st.setInt(3, c.getParent_id());
            st.setNString(4, c.getGroup_name());
            st.setInt(5, c.getCategory_id());
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi update Category: " + e);
        }
    }

    // Xóa danh mục
    public void delete(int id) {
        String sql = "DELETE FROM Categories WHERE category_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            st.executeUpdate();
        } catch (SQLException e) {
            System.out.println("Lỗi delete Category: " + e);
        }
    }
}