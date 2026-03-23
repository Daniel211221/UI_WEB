package dal;

import model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class UserDAO {

    // Khai báo các công cụ kết nối
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // Hàm kiểm tra tài khoản đăng nhập
    public User checkLogin(String user, String pass) {
        // Câu lệnh SQL (Bạn nhớ kiểm tra xem tên bảng của bạn là Users hay Account nhé)
        String query = "SELECT * FROM Users WHERE username = ? AND password = ?";

        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);      // Ném câu lệnh SQL vào
            ps.setString(1, user);                  // Thay dấu ? thứ nhất bằng user
            ps.setString(2, pass);                  // Thay dấu ? thứ hai bằng pass
            rs = ps.executeQuery();                 // Chạy lệnh và lấy kết quả

            // Nếu tìm thấy một dòng trong Database khớp với user/pass
            if (rs.next()) {
                return new User(
                        rs.getInt("user_id"),       // Lấy đúng cột user_id
                        rs.getString("username"),   // Lấy đúng cột username
                        rs.getString("password"),   // Lấy đúng cột password
                        rs.getString("fullname"),   // Lấy đúng cột fullname
                        rs.getString("email"),
                        rs.getString("phone"),
                        rs.getString("address"),
                        rs.getInt("role_id"),       // Skip email, phone... lấy đúng cột role_id
                        rs.getInt("status_usr")     // Lấy đúng cột status_usrx
                );
            }
        } catch (Exception e) {
            e.printStackTrace(); // In ra lỗi nếu kết nối SQL thất bại
        }
        return null; // Trả về null nếu không tìm thấy tài khoản
    }

    // Đăng ký mới
    // Hàm kiểm tra xem Username hoặc Email đã tồn tại trong DB chưa
    public boolean checkAccountExist(String username, String email) {
        // Tìm xem có tài khoản nào có username HOẶC email giống như người dùng vừa nhập không
        String query = "SELECT * FROM Users WHERE username = ? OR email = ?";
        try {
            conn = new DBContext().connection;

            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, username);
            ps.setString(2, email);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return true; // Trả về true nghĩa là ĐÃ TỒN TẠI
            }
        } catch (Exception e) {
            System.out.println("Lỗi check tồn tại: " + e.getMessage());
        }
        return false; // Trả về false nghĩa là chưa ai dùng
    }
    // Hàm lưu tài khoản mới vào Database
    public void register(String username, String password, String fullname, String email, String phone, String address) {
        String query = "INSERT INTO Users ([username], [password], [fullname], [email], [phone], [address]) VALUES (?, ?, ?, ?, ?, ?)";
        try {
            conn = new DBContext().connection;

            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, fullname);
            ps.setString(4, email);
            ps.setString(5, phone);
            ps.setString(6, address);

            int check = ps.executeUpdate(); // Trả về số dòng được chèn vào
            if(check > 0) {
                System.out.println("✅ Đã chèn thành công 1 user vào DB!");
            } else {
                System.out.println("❌ Lệnh chạy nhưng không có dòng nào được chèn.");
            }

        } catch (Exception e) {
            System.out.println("🔥 LỖI SQL: " + e.getMessage());
            e.printStackTrace();
        }
    }
}