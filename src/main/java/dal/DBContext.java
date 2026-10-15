package dal;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBContext {
    public Connection connection;

    private static String optionalEnv(String name, String defaultValue) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? defaultValue : value.trim();
    }

    private static String requiredEnv(String name) throws SQLException {
        String value = System.getenv(name);
        if (value == null || value.isBlank()) {
            throw new SQLException("Thiếu biến môi trường " + name + ". Hãy cấu hình trong Run Configuration của Tomcat.");
        }
        return value.trim();
    }

    public DBContext() {
        try {
            String url = optionalEnv(
                    "DB_URL",
                    "jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;"
            );
            String user = requiredEnv("DB_USER");
            String pass = requiredEnv("DB_PASSWORD");

            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            connection = DriverManager.getConnection(url, user, pass);
            System.out.println("Kết nối SQL Server thành công.");
        } catch (ClassNotFoundException | SQLException ex) {
            System.err.println("Không thể kết nối SQL Server: " + ex.getMessage());
        }
    }

    public static void main(String[] args) {
        new DBContext();
    }
}
