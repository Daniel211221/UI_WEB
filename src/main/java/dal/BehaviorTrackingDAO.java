package dal;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Data-access layer for the raw customer behavior tracking tables.
 *
 * This DAO deliberately stores raw events only. Feature engineering and SVM
 * inference are separate concerns and will be added later.
 */
public class BehaviorTrackingDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(BehaviorTrackingDAO.class.getName());

    private static final Set<String> VALID_EVENT_TYPES = Set.of(
            "PRODUCT_VIEW",
            "ADD_TO_CART",
            "REMOVE_FROM_CART",
            "CART_VIEW",
            "CHECKOUT_START",
            "PURCHASE"
    );

    /**
     * Creates a behavior session on first use, or refreshes the existing row.
     * If the visitor later logs in, the same session row is attached to user_id.
     */
    public Long getOrCreateSession(String sessionKey, Integer userId) {
        if (connection == null || sessionKey == null || sessionKey.isBlank()) {
            return null;
        }

        String sql = "MERGE dbo.CustomerBehaviorSession WITH (HOLDLOCK) AS target "
                + "USING (SELECT ? AS session_key, ? AS user_id) AS source "
                + "ON target.session_key = source.session_key "
                + "WHEN MATCHED THEN UPDATE SET "
                + "last_activity_at = SYSUTCDATETIME(), "
                + "user_id = COALESCE(source.user_id, target.user_id) "
                + "WHEN NOT MATCHED THEN INSERT (session_key, user_id) "
                + "VALUES (source.session_key, source.user_id) "
                + "OUTPUT inserted.session_id;";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, sessionKey);
            setNullableInt(st, 2, userId);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? rs.getLong(1) : null;
            }
        } catch (SQLException ex) {
            logDatabaseProblem("tạo/cập nhật behavior session", ex);
            return null;
        }
    }

    /**
     * Explicitly closes the behavior session associated with a web HttpSession.
     * The 30-minute inactivity rule remains as a fallback when the browser is closed
     * without visiting the logout endpoint.
     */
    public boolean closeSessionByKey(String sessionKey) {
        if (connection == null || sessionKey == null || sessionKey.isBlank()) {
            return false;
        }

        String sql = "UPDATE dbo.CustomerBehaviorSession "
                + "SET is_closed = 1, "
                + "ended_at = COALESCE(ended_at, SYSUTCDATETIME()) "
                + "WHERE session_key = ?";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, sessionKey);
            // Repeated calls are safe: ended_at remains unchanged once populated.
            return st.executeUpdate() > 0;
        } catch (SQLException ex) {
            logDatabaseProblem("đóng behavior session khi đăng xuất", ex);
            return false;
        }
    }

    /**
     * Stores one real website event and refreshes session activity time.
     */
    public boolean recordEvent(long sessionId,
                               String eventType,
                               Integer productId,
                               Integer orderId,
                               Integer quantity,
                               BigDecimal cartValue,
                               String eventData) {
        if (connection == null || !VALID_EVENT_TYPES.contains(eventType)) {
            return false;
        }

        String insertSql = "INSERT INTO dbo.CustomerBehaviorEvent "
                + "(session_id, event_type, product_id, order_id, quantity, cart_value, event_data) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        String touchSql = "UPDATE dbo.CustomerBehaviorSession "
                + "SET last_activity_at = SYSUTCDATETIME() WHERE session_id = ?";

        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            try (PreparedStatement st = connection.prepareStatement(insertSql)) {
                st.setLong(1, sessionId);
                st.setString(2, eventType);
                setNullableInt(st, 3, productId);
                setNullableInt(st, 4, orderId);
                setNullableInt(st, 5, quantity);
                if (cartValue == null) {
                    st.setNull(6, Types.DECIMAL);
                } else {
                    st.setBigDecimal(6, cartValue);
                }
                if (eventData == null || eventData.isBlank()) {
                    st.setNull(7, Types.NVARCHAR);
                } else {
                    st.setNString(7, eventData);
                }
                st.executeUpdate();
            }

            try (PreparedStatement st = connection.prepareStatement(touchSql)) {
                st.setLong(1, sessionId);
                st.executeUpdate();
            }

            connection.commit();
            return true;
        } catch (SQLException ex) {
            try {
                connection.rollback();
            } catch (SQLException rollbackEx) {
                LOGGER.log(Level.WARNING, "Rollback behavior event thất bại: {0}", rollbackEx.getMessage());
            }
            logDatabaseProblem("lưu behavior event " + eventType, ex);
            return false;
        } finally {
            try {
                connection.setAutoCommit(oldAutoCommit);
            } catch (SQLException ignored) {
                // Nothing else to do here.
            }
        }
    }

    public boolean isTrackingSchemaAvailable() {
        if (connection == null) {
            return false;
        }
        String sql = "SELECT CASE WHEN "
                + "OBJECT_ID(N'dbo.CustomerBehaviorSession', N'U') IS NOT NULL AND "
                + "OBJECT_ID(N'dbo.CustomerBehaviorEvent', N'U') IS NOT NULL "
                + "THEN 1 ELSE 0 END";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (SQLException ex) {
            return false;
        }
    }

    private void setNullableInt(PreparedStatement st, int index, Integer value) throws SQLException {
        if (value == null) {
            st.setNull(index, Types.INTEGER);
        } else {
            st.setInt(index, value);
        }
    }

    private void logDatabaseProblem(String action, SQLException ex) {
        LOGGER.log(Level.WARNING,
                "Không thể {0}. Hãy kiểm tra behavior_tracking_migration.sql. Chi tiết: {1}",
                new Object[]{action, ex.getMessage()});
    }
}
