package dal;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Quản lý kết nối Database qua HikariCP Connection Pool (Kế hoạch v2.0 - Hạng mục 0.1):
 * - Giữ pool kết nối mở sẵn, loại bỏ hoàn toàn chi phí mở kết nối mới mỗi khi new DAO.
 * - Cơ chế ThreadLocal<Connection>: Tất cả các DAO trong cùng một HTTP Request dùng chung 1 kết nối duy nhất.
 * - Bọc Dynamic Proxy chặn phương thức close() của các DAO riêng lẻ: Ngăn chặn lỗi hồi quy Connection is closed
 *   khi một DAO đóng kết nối chung.
 * - Tự động giải phóng kết nối thật về Pool cuối request qua DatabaseConnectionFilter (Zero connection leak).
 */
public class DBContext {
    private static final Logger LOGGER = Logger.getLogger(DBContext.class.getName());

    private static volatile HikariDataSource dataSource;
    private static final ThreadLocal<Connection> THREAD_PHYSICAL_CONNECTION = new ThreadLocal<>();
    private static final ThreadLocal<Connection> THREAD_PROXY_CONNECTION = new ThreadLocal<>();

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

    /**
     * Khởi tạo Singleton HikariDataSource.
     */
    public static synchronized HikariDataSource getDataSource() {
        if (dataSource == null || dataSource.isClosed()) {
            try {
                String url = optionalEnv(
                        "DB_URL",
                        "jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;"
                );
                String user = requiredEnv("DB_USER");
                String pass = requiredEnv("DB_PASSWORD");

                HikariConfig config = new HikariConfig();
                config.setDriverClassName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
                config.setJdbcUrl(url);
                config.setUsername(user);
                config.setPassword(pass);

                // Cấu hình pool theo tiêu chuẩn tối ưu v2.0
                config.setMaximumPoolSize(10);
                config.setMinimumIdle(2);
                config.setConnectionTimeout(3000); // 3s
                config.setIdleTimeout(60000);       // 1 phút
                config.setMaxLifetime(1800000);     // 30 phút
                config.setPoolName("TechnomousHikariPool");

                dataSource = new HikariDataSource(config);
                LOGGER.info("Đã khởi tạo HikariCP Connection Pool thành công.");
            } catch (SQLException ex) {
                LOGGER.log(Level.SEVERE, "Lỗi cấu hình HikariCP DataSource: {0}", ex.getMessage());
            }
        }
        return dataSource;
    }

    /**
     * Lấy kết nối dùng chung trong phạm vi một Thread (Thread-scoped connection).
     * Bọc Proxy chặn close() để bảo vệ kết nối không bị đóng sớm bởi bất kỳ DAO nào.
     */
    public static Connection getThreadScopedConnection() {
        try {
            Connection physicalConn = THREAD_PHYSICAL_CONNECTION.get();
            Connection proxyConn = THREAD_PROXY_CONNECTION.get();
            if (physicalConn != null && !physicalConn.isClosed() && proxyConn != null) {
                return proxyConn;
            }
            HikariDataSource ds = getDataSource();
            if (ds != null) {
                Connection real = ds.getConnection();
                Connection proxy = (Connection) Proxy.newProxyInstance(
                        Connection.class.getClassLoader(),
                        new Class<?>[]{Connection.class},
                        (p, method, args) -> {
                            if ("close".equals(method.getName())) {
                                // No-op: Ngăn các DAO riêng lẻ tự tiện đóng kết nối dùng chung của Thread!
                                return null;
                            }
                            if ("isClosed".equals(method.getName())) {
                                return real.isClosed();
                            }
                            if ("unwrap".equals(method.getName()) && args != null && args.length > 0) {
                                Class<?> iface = (Class<?>) args[0];
                                if (iface.isInstance(real)) {
                                    return real;
                                }
                            }
                            return method.invoke(real, args);
                        }
                );
                THREAD_PHYSICAL_CONNECTION.set(real);
                THREAD_PROXY_CONNECTION.set(proxy);
                return proxy;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể mượn kết nối từ HikariCP Pool: {0}", ex.getMessage());
        }
        return null;
    }

    /**
     * Giải phóng kết nối vật lý của Thread hiện tại trả về Pool.
     * Được gọi tự động trong khối finally của DatabaseConnectionFilter hoặc luồng Async.
     */
    public static void releaseThreadConnection() {
        Connection real = THREAD_PHYSICAL_CONNECTION.get();
        if (real != null) {
            try {
                if (!real.isClosed()) {
                    real.close(); // Trả kết nối vật lý thực sự về HikariCP pool
                }
            } catch (SQLException ex) {
                LOGGER.log(Level.FINE, "Lỗi khi đóng kết nối về pool: {0}", ex.getMessage());
            } finally {
                THREAD_PHYSICAL_CONNECTION.remove();
                THREAD_PROXY_CONNECTION.remove();
            }
        }
    }

    public DBContext() {
        this.connection = getThreadScopedConnection();
    }

    public static void main(String[] args) {
        new DBContext();
    }
}
