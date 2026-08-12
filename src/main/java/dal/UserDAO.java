package dal;

import model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    // Khai báo các công cụ kết nối
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // Hàm phụ trợ mapping dữ liệu từ ResultSet sang Object User
    private User mapUser(ResultSet rs) throws SQLException {
        return new User(
                rs.getInt("user_id"),
                rs.getString("username"),
                rs.getString("password"),
                rs.getString("fullname"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("address"),
                rs.getInt("role_id"),
                rs.getInt("status_usr")
        );
    }

    // Hàm kiểm tra tài khoản đăng nhập
    public User checkLogin(String user, String pass) {
        String query = "SELECT * FROM Users WHERE username = ? AND password = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, user);
            ps.setString(2, pass);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapUser(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // Hàm kiểm tra xem Username hoặc Email đã tồn tại trong DB chưa
    public boolean checkAccountExist(String username, String email) {
        String query = "SELECT * FROM Users WHERE username = ? OR email = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, username);
            ps.setString(2, email);
            rs = ps.executeQuery();

            if (rs.next()) {
                return true;
            }
        } catch (Exception e) {
            System.out.println("Lỗi check tồn tại: " + e.getMessage());
        }
        return false;
    }

    // Hàm lưu tài khoản mới vào Database
    public void register(String username, String password, String fullname, String email, String phone, String address, int role_id, int status_usr) {
        String query = "INSERT INTO Users ([username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr]) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, fullname);
            ps.setString(4, email);
            ps.setString(5, phone);
            ps.setString(6, address);
            ps.setInt(7, role_id);
            ps.setInt(8, status_usr);

            int check = ps.executeUpdate();
            if(check > 0) {
                System.out.println("Đã chèn thành công 1 user vào DB!");
            }
        } catch (Exception e) {
            System.out.println("LỖI SQL: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Lấy danh sách TẤT CẢ tài khoản (Bao gồm Admin, Quản lý, Khách hàng)
    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        String query = "SELECT * FROM Users";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapUser(rs));
            }
        } catch (Exception e) {
            System.out.println("Lỗi lấy danh sách User: " + e.getMessage());
        }
        return list;
    }

    // Cập nhật trạng thái (Khóa / Mở khóa)
    public void updateUserStatus(int userId, int newStatus) {
        String query = "UPDATE Users SET status_usr = ? WHERE user_id = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setInt(1, newStatus);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (Exception e) {
            System.out.println("Lỗi cập nhật trạng thái User: " + e.getMessage());
        }
    }

    public void updateProfile(String fullname, String email, String phone, String address, int user_id) {
        String query = "UPDATE Users SET fullname = ?, email = ?, phone = ?, address = ? WHERE user_id = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, fullname);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, address);
            ps.setInt(5, user_id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // Kiểm tra email tồn tại
    public User checkEmailExist(String email) {
        String query = "SELECT * FROM Users WHERE email = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, email);
            rs = ps.executeQuery();
            if (rs.next()) {
                return mapUser(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public void changePassword(String email, String newPass) {
        String query = "UPDATE Users SET password = ? WHERE email = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, newPass);
            ps.setString(2, email);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public boolean updatePassword(int userId, String newPass) {
        String query = "UPDATE Users SET password = ? WHERE user_id = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setString(1, newPass);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Đếm số lượng User có role_id = 0 (Chỉ đếm khách hàng)
    public int countTotalUsers() {
        String query = "SELECT COUNT(*) FROM Users WHERE role_id = 0";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            System.out.println("Lỗi countTotalUsers: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return 0;
    }

    // Cập nhật vai trò (Role) của User
    public boolean updateUserRole(int userId, int newRoleId) {
        String query = "UPDATE Users SET role_id = ? WHERE user_id = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setInt(1, newRoleId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Lấy thông tin 1 User theo ID
    public User getUserById(int userId) {
        String query = "SELECT * FROM Users WHERE user_id = ?";
        try {
            conn = new DBContext().connection;
            ps = conn.prepareStatement(query);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return mapUser(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}