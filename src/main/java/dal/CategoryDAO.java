package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Category;
import model.Product;

public class CategoryDAO extends DBContext {

    // --- BƯỚC 1: XÓA BỎ CÁC DÒNG GETTER/SETTER/BIẾN topProducts Ở ĐÂY ---
    // Vì chúng ta đã đưa chúng vào file model/Category.java rồi.

    // 1. Lấy Menu kèm 5 sản phẩm hiển thị trang chủ
    public List<Category> getMenuCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories WHERE parent_id IS NULL";

        // Cần khởi tạo ProductDAO để dùng hàm lấy 5 sản phẩm
        ProductDAO pdao = new ProductDAO();

        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Category c = new Category();
                int cid = rs.getInt("category_id");
                c.setCategory_id(cid);
                c.setCategory_name(rs.getNString("category_name"));
                c.setDescription(rs.getNString("description"));

                // Lấy danh mục con (Asus, Dell...)
                c.setSubCategories(getSubCategoriesByParentId(cid));

                // Lấy 5 sản phẩm tiêu biểu của danh mục này (Laptop Gaming, Văn phòng...)
                // Dòng này gọi đến setTopProducts() trong file Category.java
                c.setTopProducts(pdao.getTop20ProductsByCID(cid));

                list.add(c);
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getMenuCategories: " + e);
        }
        return list;
    }

    // 2. Hàm lấy danh mục con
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
        // Lưu ý: category_id và parent_id phải khớp với tên cột trong SQL của bạn
        String sql = "SELECT * FROM Categories WHERE category_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                Category c = new Category();
                c.setCategory_id(rs.getInt("category_id"));
                c.setCategory_name(rs.getNString("category_name"));

                int pId = rs.getInt("parent_id"); // Lấy mã cha
                c.setParent_id(pId);

                // NẾU CÓ CHA (vd: ASUS có cha là Laptop Gaming) -> LẤY LUÔN THÔNG TIN CHA
                if (pId > 0) {
                    c.setParentCategory(getCategoryById(pId));
                }
                return c;
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getCategoryById: " + e.getMessage());
        }
        return null;
    }

    // 4. Lấy tất cả danh mục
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
}