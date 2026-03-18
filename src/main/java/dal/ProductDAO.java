package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.Product;
import java.text.DecimalFormat;

public class ProductDAO extends DBContext {

    // Hàm lấy tất cả sản phẩm từ Database
    public List<Product> getAllProducts() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM Products";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                Product p = new Product();
                p.setId(rs.getInt("product_id"));
                p.setName(rs.getNString("product_name"));
                p.setPrice(rs.getDouble("price"));
                p.setImage(rs.getString("image_url"));
                p.setDescription(rs.getNString("description"));
                list.add(p);
            }
        } catch (Exception e) {
            System.out.println(e);
        }
        return list;
    }

    // Hàm lấy 1 sản phẩm cụ thể dựa vào ID để Thêm vào giỏ hàng
    public Product getProductById(int id) {
        String sql = "SELECT * FROM Products WHERE product_id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();

            // Nếu tìm thấy sản phẩm có ID này
            if (rs.next()) {
                Product p = new Product();
                p.setId(rs.getInt("product_id"));
                p.setName(rs.getNString("product_name"));
                p.setPrice(rs.getDouble("price"));
                p.setImage(rs.getString("image_url"));
                p.setDescription(rs.getNString("description"));
                return p; // Trả về đối tượng sản phẩm
            }
        } catch (Exception e) {
            System.out.println("Lỗi getProductById: " + e);
        }
        return null; // Trả về null nếu không tìm thấy
    }

    // Test thử xem DAO đã lấy được hàng chưa
    public static void main(String[] args) {
        ProductDAO dao = new ProductDAO();
        List<Product> list = dao.getAllProducts();

        DecimalFormat df = new DecimalFormat("#,### VNĐ");

        for (Product o : list) {
            System.out.println(o.getName() + " - " + df.format(o.getPrice()));
        }
    }
}