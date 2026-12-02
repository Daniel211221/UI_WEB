package dal;

import model.User;
import security.PasswordHasher;
import security.PasswordPolicy;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/** DAO for user records. Credential hashes are read only for verification and never mapped to User. */
public class UserDAO {
    private static final Logger LOGGER = Logger.getLogger(UserDAO.class.getName());
    private static final String USER_COLUMNS = "user_id, username, fullname, email, phone, address, role_id, status_usr";

    private DBContext openDb() throws SQLException {
        DBContext context = new DBContext();
        if (context.connection == null) {
            context.close();
            throw new SQLException("Không thể lấy kết nối SQL Server từ HikariCP.");
        }
        return context;
    }

    private User mapUser(ResultSet rs) throws SQLException {
        return new User(
                rs.getInt("user_id"),
                rs.getString("username"),
                rs.getNString("fullname"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getNString("address"),
                rs.getInt("role_id"),
                rs.getInt("status_usr")
        );
    }

    /** Returns a credential-free User only after verifying the stored Argon2id hash. */
    public User checkLogin(String username, String password) {
        if (username == null || username.isBlank() || password == null || password.length() > 256) {
            return null;
        }

        User candidate;
        String storedHash;
        String sql = "SELECT user_id, username, [password], fullname, email, phone, address, role_id, status_usr "
                + "FROM dbo.Users WHERE username = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                storedHash = rs.getString("password");
                candidate = mapUser(rs);
            }
        } catch (SQLException | RuntimeException ex) {
            LOGGER.log(Level.WARNING, "Không thể đọc thông tin xác minh đăng nhập.", ex);
            return null;
        }

        // Do the memory-hard KDF after the query/transaction work, not while holding SQL locks.
        return PasswordHasher.verify(password, storedHash) ? candidate : null;
    }

    public boolean checkAccountExist(String username, String email) {
        if (username == null || email == null) {
            return false;
        }
        String sql = "SELECT 1 FROM dbo.Users WHERE username = ? OR email = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            ps.setString(2, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể kiểm tra tài khoản trùng lặp.", ex);
            return false;
        }
    }

    /** Hashes the password before it is sent to SQL Server. */
    public boolean register(String username, String password, String fullname, String email,
                            String phone, String address, int roleId, int status) {
        if (username == null || username.isBlank() || !PasswordPolicy.isValid(password)) {
            return false;
        }
        String encodedHash;
        try {
            encodedHash = PasswordHasher.hash(password);
        } catch (RuntimeException ex) {
            LOGGER.log(Level.SEVERE, "Không thể tạo password hash khi đăng ký.", ex);
            return false;
        }

        String sql = "INSERT INTO dbo.Users ([username], [password], [fullname], [email], [phone], [address], [role_id], [status_usr]) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            ps.setString(2, encodedHash);
            ps.setNString(3, fullname == null ? "" : fullname.trim());
            ps.setString(4, email == null ? "" : email.trim());
            ps.setString(5, phone);
            ps.setNString(6, address);
            ps.setInt(7, roleId);
            ps.setInt(8, status);
            return ps.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể lưu tài khoản mới.", ex);
            return false;
        }
    }

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT " + USER_COLUMNS + " FROM dbo.Users";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                users.add(mapUser(rs));
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể lấy danh sách người dùng.", ex);
        }
        return users;
    }

    public void updateUserStatus(int userId, int newStatus) {
        String sql = "UPDATE dbo.Users SET status_usr = ? WHERE user_id = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setInt(1, newStatus);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể cập nhật trạng thái người dùng.", ex);
        }
    }

    public void updateProfile(String fullname, String email, String phone, String address, int userId) {
        String sql = "UPDATE dbo.Users SET fullname = ?, email = ?, phone = ?, address = ? WHERE user_id = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setNString(1, fullname);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setNString(4, address);
            ps.setInt(5, userId);
            ps.executeUpdate();
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể cập nhật hồ sơ người dùng.", ex);
        }
    }

    /** Returns only non-credential fields for the reset-email workflow. */
    public User findUserForPasswordReset(String email) {
        if (email == null || email.isBlank()) {
            return null;
        }
        String sql = "SELECT " + USER_COLUMNS + " FROM dbo.Users WHERE email = ? AND status_usr = 1";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapUser(rs) : null;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể tra cứu yêu cầu đặt lại mật khẩu.", ex);
            return null;
        }
    }

    /** Backward-compatible email lookup that deliberately excludes password/hash fields. */
    @Deprecated
    public User checkEmailExist(String email) {
        if (email == null || email.isBlank()) {
            return null;
        }
        String sql = "SELECT " + USER_COLUMNS + " FROM dbo.Users WHERE email = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapUser(rs) : null;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể tra cứu email tài khoản.", ex);
            return null;
        }
    }

    /**
     * Atomically verifies the current password, stores a new Argon2id hash and revokes
     * any outstanding reset links. The plain password is never written to the database.
     */
    public boolean changePassword(int userId, String currentPassword, String newPassword) {
        if (userId <= 0 || currentPassword == null || !PasswordPolicy.isValid(newPassword)
                || currentPassword.equals(newPassword)) {
            return false;
        }

        // Read the old hash first, then perform both Argon2 operations outside a SQL transaction.
        String currentHash;
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(
                     "SELECT [password] FROM dbo.Users WHERE user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return false;
                }
                currentHash = rs.getString(1);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể đọc hash để đổi mật khẩu.", ex);
            return false;
        }

        if (!PasswordHasher.verify(currentPassword, currentHash)) {
            return false;
        }
        String newHash;
        try {
            newHash = PasswordHasher.hash(newPassword);
        } catch (RuntimeException ex) {
            LOGGER.log(Level.WARNING, "Không thể tạo hash cho mật khẩu mới.", ex);
            return false;
        }

        // Compare-and-swap prevents two concurrent password changes from both succeeding.
        try (DBContext db = openDb()) {
            Connection connection = db.connection;
            if (!connection.getAutoCommit()) {
                throw new SQLException("Không thể mở transaction lồng nhau cho đổi mật khẩu.");
            }
            connection.setAutoCommit(false);
            try {
                String updateSql = "UPDATE dbo.Users SET [password] = ? WHERE user_id = ? AND [password] = ?";
                try (PreparedStatement ps = connection.prepareStatement(updateSql)) {
                    ps.setString(1, newHash);
                    ps.setInt(2, userId);
                    ps.setString(3, currentHash);
                    if (ps.executeUpdate() != 1) {
                        connection.rollback();
                        return false;
                    }
                }
                try (PreparedStatement ps = connection.prepareStatement(
                        "UPDATE dbo.PasswordResetTokens SET used_at = SYSUTCDATETIME() WHERE user_id = ? AND used_at IS NULL")) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }
                connection.commit();
                return true;
            } catch (SQLException | RuntimeException ex) {
                try {
                    connection.rollback();
                } catch (SQLException rollbackEx) {
                    ex.addSuppressed(rollbackEx);
                }
                LOGGER.log(Level.WARNING, "Không thể hoàn tất đổi mật khẩu.", ex);
                return false;
            } finally {
                restoreAutoCommit(connection);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể mở kết nối đổi mật khẩu.", ex);
            return false;
        }
    }

    /**
     * Creates one active reset token per account. A 60-second database-backed cooldown
     * reduces mail flooding; prior unused tokens are revoked before a new one is inserted.
     */
    public boolean createPasswordResetToken(int userId, byte[] tokenHash) {
        if (userId <= 0 || tokenHash == null || tokenHash.length != 32) {
            return false;
        }
        try (DBContext db = openDb()) {
            Connection connection = db.connection;
            if (!connection.getAutoCommit()) {
                throw new SQLException("Không thể mở transaction lồng nhau cho reset token.");
            }
            connection.setAutoCommit(false);
            try {
                String cooldownSql = "SELECT TOP (1) 1 FROM dbo.PasswordResetTokens "
                        + "WITH (UPDLOCK, HOLDLOCK, INDEX(IX_PasswordResetTokens_User_CreatedAt)) "
                        + "WHERE user_id = ? AND created_at >= DATEADD(SECOND, -60, SYSUTCDATETIME())";
                try (PreparedStatement ps = connection.prepareStatement(cooldownSql)) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            connection.rollback();
                            return false;
                        }
                    }
                }

                try (PreparedStatement ps = connection.prepareStatement(
                        "UPDATE dbo.PasswordResetTokens SET used_at = SYSUTCDATETIME() WHERE user_id = ? AND used_at IS NULL")) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }

                String insertSql = "INSERT INTO dbo.PasswordResetTokens "
                        + "(user_id, token_hash, created_at, expires_at) "
                        + "VALUES (?, ?, SYSUTCDATETIME(), DATEADD(MINUTE, 15, SYSUTCDATETIME()))";
                try (PreparedStatement ps = connection.prepareStatement(insertSql)) {
                    ps.setInt(1, userId);
                    ps.setBytes(2, tokenHash);
                    if (ps.executeUpdate() != 1) {
                        connection.rollback();
                        return false;
                    }
                }
                connection.commit();
                return true;
            } catch (SQLException | RuntimeException ex) {
                try {
                    connection.rollback();
                } catch (SQLException rollbackEx) {
                    ex.addSuppressed(rollbackEx);
                }
                LOGGER.log(Level.WARNING, "Không thể tạo reset token.", ex);
                return false;
            } finally {
                restoreAutoCommit(connection);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể mở kết nối tạo reset token.", ex);
            return false;
        }
    }

    /** Marks a reset token as unusable, for example when delivery of its email fails. */
    public void revokePasswordResetToken(byte[] tokenHash) {
        if (tokenHash == null || tokenHash.length != 32) {
            return;
        }
        String sql = "UPDATE dbo.PasswordResetTokens SET used_at = SYSUTCDATETIME() "
                + "WHERE token_hash = ? AND used_at IS NULL";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setBytes(1, tokenHash);
            ps.executeUpdate();
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể thu hồi reset token sau lỗi gửi email.", ex);
        }
    }

    /** Atomically consumes a valid unexpired token and writes the new Argon2id hash. */
    public boolean completePasswordReset(byte[] tokenHash, String newPassword) {
        if (tokenHash == null || tokenHash.length != 32 || !PasswordPolicy.isValid(newPassword)) {
            return false;
        }

        // First do a non-locking eligibility read. A valid 256-bit token is required before
        // spending Argon2 CPU/memory. The token is checked again under locks below.
        boolean preliminarilyValid;
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(
                     "SELECT 1 FROM dbo.PasswordResetTokens t "
                             + "JOIN dbo.Users u ON u.user_id = t.user_id "
                             + "WHERE t.token_hash = ? AND t.used_at IS NULL "
                             + "AND t.expires_at > SYSUTCDATETIME() AND u.status_usr = 1")) {
            ps.setBytes(1, tokenHash);
            try (ResultSet rs = ps.executeQuery()) {
                preliminarilyValid = rs.next();
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể kiểm tra reset token.", ex);
            return false;
        }
        if (!preliminarilyValid) {
            return false;
        }

        String encodedHash;
        try {
            encodedHash = PasswordHasher.hash(newPassword);
        } catch (RuntimeException ex) {
            LOGGER.log(Level.WARNING, "Không thể tạo hash trong luồng password reset.", ex);
            return false;
        }
        try (DBContext db = openDb()) {
            Connection connection = db.connection;
            if (!connection.getAutoCommit()) {
                throw new SQLException("Không thể mở transaction lồng nhau cho password reset.");
            }
            connection.setAutoCommit(false);
            try {
                Integer userId = null;
                String selectSql = "SELECT t.user_id FROM dbo.PasswordResetTokens t WITH (UPDLOCK, HOLDLOCK) "
                        + "JOIN dbo.Users u ON u.user_id = t.user_id "
                        + "WHERE t.token_hash = ? AND t.used_at IS NULL "
                        + "AND t.expires_at > SYSUTCDATETIME() AND u.status_usr = 1";
                try (PreparedStatement ps = connection.prepareStatement(selectSql)) {
                    ps.setBytes(1, tokenHash);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            userId = rs.getInt(1);
                        }
                    }
                }
                if (userId == null) {
                    connection.rollback();
                    return false;
                }

                try (PreparedStatement ps = connection.prepareStatement(
                        "UPDATE dbo.Users SET [password] = ? WHERE user_id = ? AND status_usr = 1")) {
                    ps.setString(1, encodedHash);
                    ps.setInt(2, userId);
                    if (ps.executeUpdate() != 1) {
                        connection.rollback();
                        return false;
                    }
                }
                try (PreparedStatement ps = connection.prepareStatement(
                        "UPDATE dbo.PasswordResetTokens SET used_at = SYSUTCDATETIME() WHERE user_id = ? AND used_at IS NULL")) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }
                connection.commit();
                return true;
            } catch (SQLException | RuntimeException ex) {
                try {
                    connection.rollback();
                } catch (SQLException rollbackEx) {
                    ex.addSuppressed(rollbackEx);
                }
                LOGGER.log(Level.WARNING, "Không thể hoàn tất password reset.", ex);
                return false;
            } finally {
                restoreAutoCommit(connection);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể mở kết nối password reset.", ex);
            return false;
        }
    }

    public int countTotalUsers() {
        String sql = "SELECT COUNT(*) FROM dbo.Users WHERE role_id = 0";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể đếm người dùng.", ex);
            return 0;
        }
    }

    public boolean updateUserRole(int userId, int newRoleId) {
        String sql = "UPDATE dbo.Users SET role_id = ? WHERE user_id = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setInt(1, newRoleId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể cập nhật quyền người dùng.", ex);
            return false;
        }
    }

    public User getUserById(int userId) {
        String sql = "SELECT " + USER_COLUMNS + " FROM dbo.Users WHERE user_id = ?";
        try (DBContext db = openDb();
             PreparedStatement ps = db.connection.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapUser(rs) : null;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING, "Không thể lấy hồ sơ người dùng.", ex);
            return null;
        }
    }

    private static void restoreAutoCommit(Connection connection) {
        try {
            if (!connection.getAutoCommit()) {
                connection.setAutoCommit(true);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Không thể khôi phục trạng thái autocommit của kết nối.", ex);
        }
    }
}
