package dal;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Request-scoped JDBC connection backed by a shared HikariCP pool.
 *
 * All DAO instances created on the same servlet thread reuse one logical connection.
 * DAO.close() is intentionally a no-op for the physical pooled connection; the outer
 * DatabaseConnectionFilter returns that connection to HikariCP after the request.
 * Worker threads that access the database outside a servlet request must call
 * releaseThreadConnection() in a finally block.
 */
public class DBContext implements AutoCloseable {
    private static final Logger LOGGER = Logger.getLogger(DBContext.class.getName());
    private static volatile HikariDataSource dataSource;
    private static final ThreadLocal<ConnectionHandle> THREAD_CONNECTION = new ThreadLocal<>();

    public Connection connection;

    private static final class ConnectionHandle {
        private final Connection physical;
        private final AtomicBoolean returned = new AtomicBoolean(false);
        private final Connection proxy;

        private ConnectionHandle(Connection physical) {
            this.physical = physical;
            this.proxy = createCloseShieldProxy(physical, returned);
        }
    }

    private static String optionalEnv(String name, String defaultValue) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? defaultValue : value.trim();
    }

    private static String requiredEnv(String name) throws SQLException {
        String value = System.getenv(name);
        if (value == null || value.isBlank()) {
            throw new SQLException("Thiếu biến môi trường " + name
                    + ". Hãy cấu hình trong Run Configuration của Tomcat.");
        }
        return value.trim();
    }

    /** Lazily initializes the single application-wide HikariCP pool. */
    private static synchronized HikariDataSource getDataSource() {
        if (dataSource != null && !dataSource.isClosed()) {
            return dataSource;
        }

        try {
            String url = optionalEnv(
                    "DB_URL",
                    "jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB_BEHAVIOR_TEST;encrypt=false;"
            );
            String user = requiredEnv("DB_USER");
            String pass = requiredEnv("DB_PASSWORD");

            HikariConfig config = new HikariConfig();
            config.setDriverClassName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            config.setJdbcUrl(url);
            config.setUsername(user);
            config.setPassword(pass);
            config.setPoolName("TechnomousHikariPool");
            config.setMaximumPoolSize(10);
            config.setMinimumIdle(2);
            config.setConnectionTimeout(3000L);
            config.setIdleTimeout(60000L);
            config.setMaxLifetime(1800000L);
            config.setAutoCommit(true);

            // Let Tomcat start even if TEST SQL Server is temporarily unavailable.
            // Requests will receive a normal SQLException if a connection cannot be acquired.
            config.setInitializationFailTimeout(-1L);

            dataSource = new HikariDataSource(config);
            LOGGER.info("Đã khởi tạo HikariCP pool TechnomousHikariPool.");
            return dataSource;
        } catch (SQLException | RuntimeException ex) {
            LOGGER.log(Level.SEVERE,
                    "Không thể khởi tạo HikariCP. Kiểm tra DB_URL, DB_USER, DB_PASSWORD và JDBC driver: {0}",
                    ex.getMessage());
            return null;
        }
    }

    /**
     * Returns the same close-shielded connection for every DAO on the current thread.
     * The physical Hikari connection is returned only by releaseThreadConnection().
     */
    public static Connection getThreadScopedConnection() {
        ConnectionHandle current = THREAD_CONNECTION.get();
        if (current != null) {
            try {
                if (!current.returned.get() && !current.physical.isClosed()) {
                    return current.proxy;
                }
            } catch (SQLException ignored) {
                // Replace an invalid/stale handle below.
            }
            releaseThreadConnection();
        }

        HikariDataSource pool = getDataSource();
        if (pool == null) {
            return null;
        }

        try {
            Connection physical = pool.getConnection();
            ConnectionHandle handle = new ConnectionHandle(physical);
            THREAD_CONNECTION.set(handle);
            return handle.proxy;
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể mượn kết nối từ HikariCP: {0}", ex.getMessage());
            return null;
        }
    }

    /**
     * Package-visible for unit testing: shields the pooled connection from DAO.close().
     */
    static Connection createCloseShieldProxy(Connection physical, AtomicBoolean returned) {
        return (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class},
                (proxy, method, args) -> {
                    String name = method.getName();
                    if ("close".equals(name) && method.getParameterCount() == 0) {
                        return null;
                    }
                    if ("isClosed".equals(name) && method.getParameterCount() == 0) {
                        return returned.get() || physical.isClosed();
                    }
                    if ("equals".equals(name) && method.getParameterCount() == 1) {
                        return proxy == args[0];
                    }
                    if ("hashCode".equals(name) && method.getParameterCount() == 0) {
                        return System.identityHashCode(proxy);
                    }
                    if ("toString".equals(name) && method.getParameterCount() == 0) {
                        return "RequestScopedConnection[returned=" + returned.get() + "]";
                    }
                    if (returned.get()) {
                        throw new SQLException("Request-scoped SQL connection đã được trả về pool.");
                    }
                    if ("unwrap".equals(name) && args != null && args.length == 1) {
                        Class<?> iface = (Class<?>) args[0];
                        if (iface.isInstance(proxy)) {
                            return proxy;
                        }
                        // Never expose the physical pooled connection: callers could close it
                        // behind the request filter and return a broken handle to the pool.
                        throw new SQLException("Không cho phép unwrap physical pooled connection.");
                    }
                    if ("isWrapperFor".equals(name) && args != null && args.length == 1) {
                        Class<?> iface = (Class<?>) args[0];
                        return iface.isInstance(proxy);
                    }
                    try {
                        return method.invoke(physical, args);
                    } catch (InvocationTargetException ex) {
                        throw ex.getCause();
                    }
                }
        );
    }

    /** Returns the current thread's physical connection to HikariCP and clears its scope. */
    public static void releaseThreadConnection() {
        ConnectionHandle handle = THREAD_CONNECTION.get();
        THREAD_CONNECTION.remove();
        if (handle == null || !handle.returned.compareAndSet(false, true)) {
            return;
        }
        try {
            if (!handle.physical.isClosed()) {
                handle.physical.close();
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể trả kết nối về HikariCP: {0}", ex.getMessage());
        }
    }

    /** Closes the application pool during web-application shutdown/redeployment. */
    public static synchronized void shutdownDataSource() {
        HikariDataSource pool = dataSource;
        dataSource = null;
        if (pool != null && !pool.isClosed()) {
            pool.close();
            LOGGER.info("Đã đóng HikariCP pool TechnomousHikariPool.");
        }
    }

    public DBContext() {
        this.connection = getThreadScopedConnection();
    }

    /**
     * Closes this DAO's logical handle only. The request filter owns physical release.
     * This preserves compatibility with existing try-with-resources DAO call sites.
     */
    @Override
    public void close() {
        if (connection == null) {
            return;
        }
        try {
            connection.close(); // Close-shield proxy: intentionally does not return the physical connection.
        } catch (SQLException ex) {
            LOGGER.log(Level.FINE, "Không thể đóng logical DAO connection: {0}", ex.getMessage());
        } finally {
            connection = null;
        }
    }

    public static void main(String[] args) {
        try (DBContext ignored = new DBContext()) {
            // Smoke-test pool initialization only.
        } finally {
            releaseThreadConnection();
        }
    }
}
