package dal;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBContext {
    public Connection connection;

    public DBContext() {
        try {
            String user = "sa"; // Tài khoản đăng nhập SQL Server
            String pass = "299299"; // Mật khẩu của tài khoản sa

            // Đường dẫn kết nối (URL)
            String url = "jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;";

            // Nạp thư viện JDBC
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");

            // Mở cổng kết nối
            connection = DriverManager.getConnection(url, user, pass);
            System.out.println("CHÚC MỪNG! Kết nối SQL Server thành công!");

        } catch (ClassNotFoundException | SQLException ex) {
            System.out.println("Opps! Lỗi kết nối rồi: " + ex.getMessage());
        }
    }

    // Test thử xem kết nối được chưa
    public static void main(String[] args) {
        new DBContext();
    }
}