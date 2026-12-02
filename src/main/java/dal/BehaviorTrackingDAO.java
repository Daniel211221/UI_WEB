package dal;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.Calendar;
import java.util.Objects;
import java.util.Set;
import java.util.TimeZone;
import java.util.UUID;
import service.BehaviorSessionPolicy;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * SQL Server event store for the K5 behavior model.
 * Canonical model events are sessionized by persistent visitor identity and a strict
 * inactivity gap (> 30 minutes). Website-only telemetry is stored separately and
 * never changes the K5 session clock or feature vector.
 */
public class BehaviorTrackingDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(BehaviorTrackingDAO.class.getName());

    private static final Set<String> MODEL_EVENT_TYPES = Set.of(
            "PRODUCT_VIEW", "ADD_TO_CART", "PURCHASE"
    );
    private static final Set<String> AUXILIARY_EVENT_TYPES = Set.of(
            "REMOVE_FROM_CART", "CART_VIEW", "CHECKOUT_START"
    );

    public record TrackResult(Long sessionId, boolean success, boolean inserted) {
        public static TrackResult failed() {
            return new TrackResult(null, false, false);
        }
    }

    /**
     * Accepts one canonical K5 event atomically. A database application lock serializes
     * all event/session writes for the same visitor across servlet threads and JVMs.
     */
    public TrackResult recordModelEvent(String visitorKey,
                                         Integer userId,
                                         String eventType,
                                         Integer productId,
                                         Integer orderId,
                                         Integer quantity,
                                         BigDecimal cartValue,
                                         String eventData,
                                         String idempotencyKey) {
        if (connection == null || visitorKey == null || visitorKey.isBlank()
                || !MODEL_EVENT_TYPES.contains(eventType)) {
            return TrackResult.failed();
        }

        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            // SQL Server JDBC manual mode enables IMPLICIT_TRANSACTIONS on this
            // connection. EXEC does not itself start an implicit T-SQL transaction,
            // so a Transaction-owned sp_getapplock would otherwise return -999.
            // Normalize the session mode and open one explicit transaction first.
            SqlServerTransactionBootstrap.beginExplicitTransactionForApplicationLock(connection);
            acquireVisitorLock(visitorKey);

            if (idempotencyKey != null && !idempotencyKey.isBlank()) {
                TrackResult duplicate = findExistingModelEvent(idempotencyKey, visitorKey, eventType,
                        productId, orderId, quantity, cartValue, eventData);
                if (duplicate != null) {
                    connection.commit();
                    return duplicate;
                }
            }

            Timestamp acceptedAt = databaseUtcNow();
            SessionRow current = findOpenModelSession(visitorKey);
            long sessionId;

            if (current != null) {
                long gapMs = acceptedAt.getTime() - current.lastModelEventAt().getTime();
                if (gapMs < 0L) {
                    throw new SQLException("Thời gian SQL Server không tăng đơn điệu cho visitor " + visitorKey);
                }

                if (BehaviorSessionPolicy.startsNewSession(current.lastModelEventAt().getTime(), acceptedAt.getTime())) {
                    closeModelSession(current.sessionId(), current.lastModelEventAt());
                    current = null;
                }
            }

            if (current == null) {
                sessionId = createModelSession(visitorKey, userId, acceptedAt);
            } else {
                sessionId = current.sessionId();
                touchModelSession(sessionId, userId, acceptedAt);
            }

            insertModelEvent(sessionId, acceptedAt, eventType, productId, orderId,
                    quantity, cartValue, eventData, normalizeKey(idempotencyKey));
            // PURCHASE is the outcome, not an input feature. Events after the first
            // five K5 prefix events also cannot change the model vector.
            if (("PRODUCT_VIEW".equals(eventType) || "ADD_TO_CART".equals(eventType))
                    && countPrefixEvents(sessionId) <= 5L) {
                bumpPredictionRevision(sessionId);
            }

            connection.commit();
            return new TrackResult(sessionId, true, true);
        } catch (SQLException ex) {
            rollbackQuietly();
            logDatabaseProblem("ghi canonical behavior event " + eventType, ex);
            return TrackResult.failed();
        } finally {
            restoreAutoCommit(oldAutoCommit);
        }
    }

    /**
     * Persists website-only telemetry without creating, closing, or refreshing a K5 model
     * session. It may be associated with an already active model session for display only.
     */
    public boolean recordAuxiliaryEvent(String visitorKey,
                                        Integer userId,
                                        String eventType,
                                        Integer productId,
                                        Integer orderId,
                                        Integer quantity,
                                        BigDecimal cartValue,
                                        String eventData,
                                        String idempotencyKey) {
        if (connection == null || visitorKey == null || visitorKey.isBlank()
                || !AUXILIARY_EVENT_TYPES.contains(eventType)) {
            return false;
        }

        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            String key = normalizeKey(idempotencyKey);
            if (key != null && auxiliaryEventExists(key, visitorKey, eventType,
                    productId, orderId, quantity, cartValue, eventData)) {
                connection.commit();
                return true;
            }

            Timestamp acceptedAt = databaseUtcNow();
            Long relatedSessionId = findActiveModelSessionForDisplay(visitorKey, acceptedAt);

            String sql = "INSERT INTO dbo.CustomerBehaviorAuxEvent "
                    + "(visitor_key, user_id, related_session_id, event_time, event_type, "
                    + "product_id, order_id, quantity, cart_value, event_data, idempotency_key) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement st = connection.prepareStatement(sql)) {
                st.setString(1, visitorKey);
                setNullableInt(st, 2, userId);
                if (relatedSessionId == null) st.setNull(3, Types.BIGINT);
                else st.setLong(3, relatedSessionId);
                st.setTimestamp(4, acceptedAt, utcCalendar());
                st.setString(5, eventType);
                setNullableInt(st, 6, productId);
                setNullableInt(st, 7, orderId);
                setNullableInt(st, 8, quantity);
                if (cartValue == null) st.setNull(9, Types.DECIMAL);
                else st.setBigDecimal(9, cartValue);
                if (eventData == null || eventData.isBlank()) st.setNull(10, Types.NVARCHAR);
                else st.setNString(10, eventData);
                if (key == null) st.setNull(11, Types.NVARCHAR);
                else st.setNString(11, key);
                st.executeUpdate();
            }

            connection.commit();
            return true;
        } catch (SQLException ex) {
            rollbackQuietly();
            logDatabaseProblem("ghi auxiliary behavior event " + eventType, ex);
            return false;
        } finally {
            restoreAutoCommit(oldAutoCommit);
        }
    }

    private long countPrefixEvents(long sessionId) throws SQLException {
        String sql = "SELECT COUNT_BIG(*) FROM dbo.CustomerBehaviorEvent "
                + "WHERE session_id=? AND event_type IN ('PRODUCT_VIEW','ADD_TO_CART')";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) throw new SQLException("Không đếm được K5 prefix events cho session " + sessionId);
                return rs.getLong(1);
            }
        }
    }

    private void bumpPredictionRevision(long sessionId) throws SQLException {
        String sql = "UPDATE dbo.CustomerBehaviorSession SET prediction_revision=prediction_revision+1 "
                + "WHERE session_id=? AND sessionization_version=2 AND is_closed=0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            if (st.executeUpdate() != 1) {
                throw new SQLException("Không tăng được prediction revision cho behavior session " + sessionId);
            }
        }
    }

    private void acquireVisitorLock(String visitorKey) throws SQLException {
        String resource = "BehaviorK5Visitor:" + visitorKey;
        String sql = "SET NOCOUNT ON; DECLARE @lockResult INT; "
                + "EXEC @lockResult = sys.sp_getapplock "
                + "@Resource = ?, @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000; "
                + "SELECT @lockResult AS lock_result;";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, resource);
            boolean hasResult = st.execute();
            boolean found = false;
            int lockResult = -999;
            while (true) {
                if (hasResult) {
                    try (ResultSet rs = st.getResultSet()) {
                        if (rs != null && rs.next()) {
                            lockResult = rs.getInt("lock_result");
                            found = true;
                        }
                    }
                    if (found) break;
                } else if (st.getUpdateCount() == -1) {
                    break;
                }
                hasResult = st.getMoreResults(Statement.CLOSE_CURRENT_RESULT);
            }
            if (!found || lockResult < 0) {
                throw new SQLException("Không lấy được transaction lock cho visitor " + visitorKey
                        + " (sp_getapplock=" + lockResult + ")");
            }
        }
    }

    private TrackResult findExistingModelEvent(String key,
                                               String visitorKey,
                                               String eventType,
                                               Integer productId,
                                               Integer orderId,
                                               Integer quantity,
                                               BigDecimal cartValue,
                                               String eventData) throws SQLException {
        String sql = "SELECT e.session_id, s.visitor_key, e.event_type, e.product_id, e.order_id, "
                + "e.quantity, e.cart_value, e.event_data "
                + "FROM dbo.CustomerBehaviorEvent e "
                + "INNER JOIN dbo.CustomerBehaviorSession s ON s.session_id=e.session_id "
                + "WHERE e.idempotency_key=?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, key);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return null;
                if (!visitorKey.equals(rs.getString("visitor_key"))
                        || !eventType.equals(rs.getString("event_type"))
                        || !Objects.equals(productId, nullableInt(rs, "product_id"))
                        || !Objects.equals(orderId, nullableInt(rs, "order_id"))
                        || !Objects.equals(quantity, nullableInt(rs, "quantity"))
                        // cart_value is a mutable current-cart snapshot, not part of the
                        // action identity; a delayed retry may legitimately see a newer cart.
                        || !Objects.equals(blankToNull(eventData), blankToNull(rs.getString("event_data")))) {
                    throw new SQLException("Idempotency key đã tồn tại nhưng payload/visitor không khớp: " + key);
                }
                return new TrackResult(rs.getLong("session_id"), true, false);
            }
        }
    }

    private boolean auxiliaryEventExists(String key,
                                         String visitorKey,
                                         String eventType,
                                         Integer productId,
                                         Integer orderId,
                                         Integer quantity,
                                         BigDecimal cartValue,
                                         String eventData) throws SQLException {
        String sql = "SELECT visitor_key, event_type, product_id, order_id, quantity, cart_value, event_data "
                + "FROM dbo.CustomerBehaviorAuxEvent WHERE idempotency_key=?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setNString(1, key);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return false;
                if (!visitorKey.equals(rs.getString("visitor_key"))
                        || !eventType.equals(rs.getString("event_type"))
                        || !Objects.equals(productId, nullableInt(rs, "product_id"))
                        || !Objects.equals(orderId, nullableInt(rs, "order_id"))
                        || !Objects.equals(quantity, nullableInt(rs, "quantity"))
                        // cart_value is a mutable current-cart snapshot, not part of the
                        // action identity; a delayed retry may legitimately see a newer cart.
                        || !Objects.equals(blankToNull(eventData), blankToNull(rs.getString("event_data")))) {
                    throw new SQLException("Auxiliary idempotency key đã tồn tại nhưng payload/visitor không khớp: " + key);
                }
                return true;
            }
        }
    }

    private Integer nullableInt(ResultSet rs, String column) throws SQLException {
        int value = rs.getInt(column);
        return rs.wasNull() ? null : value;
    }

    private String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value;
    }

    private Timestamp databaseUtcNow() throws SQLException {
        try (PreparedStatement st = connection.prepareStatement("SELECT SYSUTCDATETIME()" );
             ResultSet rs = st.executeQuery()) {
            if (!rs.next()) throw new SQLException("Không lấy được thời gian UTC từ SQL Server");
            return rs.getTimestamp(1, utcCalendar());
        }
    }

    private SessionRow findOpenModelSession(String visitorKey) throws SQLException {
        String sql = "SELECT TOP (1) session_id, last_model_event_at "
                + "FROM dbo.CustomerBehaviorSession WITH (UPDLOCK, HOLDLOCK) "
                + "WHERE visitor_key=? AND sessionization_version=2 AND is_closed=0 "
                + "AND last_model_event_at IS NOT NULL "
                + "ORDER BY last_model_event_at DESC, session_id DESC";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, visitorKey);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return null;
                return new SessionRow(rs.getLong("session_id"),
                        rs.getTimestamp("last_model_event_at", utcCalendar()));
            }
        }
    }

    private void closeModelSession(long sessionId, Timestamp lastModelEventAt) throws SQLException {
        String sql = "UPDATE dbo.CustomerBehaviorSession "
                + "SET is_closed=1, ended_at=?, last_activity_at=? "
                + "WHERE session_id=? AND sessionization_version=2 AND is_closed=0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setTimestamp(1, lastModelEventAt, utcCalendar());
            st.setTimestamp(2, lastModelEventAt, utcCalendar());
            st.setLong(3, sessionId);
            st.executeUpdate();
        }
    }

    private long createModelSession(String visitorKey, Integer userId, Timestamp acceptedAt)
            throws SQLException {
        String sql = "INSERT INTO dbo.CustomerBehaviorSession "
                + "(session_key, visitor_key, user_id, started_at, last_activity_at, ended_at, is_closed, "
                + "first_model_event_at, last_model_event_at, sessionization_version) "
                + "OUTPUT inserted.session_id "
                + "VALUES (?, ?, ?, ?, ?, NULL, 0, ?, ?, 2)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, UUID.randomUUID().toString());
            st.setString(2, visitorKey);
            setNullableInt(st, 3, userId);
            st.setTimestamp(4, acceptedAt, utcCalendar());
            st.setTimestamp(5, acceptedAt, utcCalendar());
            st.setTimestamp(6, acceptedAt, utcCalendar());
            st.setTimestamp(7, acceptedAt, utcCalendar());
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) throw new SQLException("Không tạo được behavior model session");
                return rs.getLong(1);
            }
        }
    }

    private void touchModelSession(long sessionId, Integer userId, Timestamp acceptedAt)
            throws SQLException {
        String sql = "UPDATE dbo.CustomerBehaviorSession "
                + "SET last_model_event_at=?, last_activity_at=?, user_id=COALESCE(?, user_id) "
                + "WHERE session_id=? AND sessionization_version=2 AND is_closed=0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setTimestamp(1, acceptedAt, utcCalendar());
            st.setTimestamp(2, acceptedAt, utcCalendar());
            setNullableInt(st, 3, userId);
            st.setLong(4, sessionId);
            if (st.executeUpdate() != 1) {
                throw new SQLException("Model session không còn active: " + sessionId);
            }
        }
    }

    private void insertModelEvent(long sessionId,
                                  Timestamp acceptedAt,
                                  String eventType,
                                  Integer productId,
                                  Integer orderId,
                                  Integer quantity,
                                  BigDecimal cartValue,
                                  String eventData,
                                  String idempotencyKey) throws SQLException {
        String sql = "INSERT INTO dbo.CustomerBehaviorEvent "
                + "(session_id, event_time, event_type, product_id, order_id, quantity, cart_value, event_data, idempotency_key) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            st.setTimestamp(2, acceptedAt, utcCalendar());
            st.setString(3, eventType);
            setNullableInt(st, 4, productId);
            setNullableInt(st, 5, orderId);
            setNullableInt(st, 6, quantity);
            if (cartValue == null) st.setNull(7, Types.DECIMAL);
            else st.setBigDecimal(7, cartValue);
            if (eventData == null || eventData.isBlank()) st.setNull(8, Types.NVARCHAR);
            else st.setNString(8, eventData);
            if (idempotencyKey == null) st.setNull(9, Types.NVARCHAR);
            else st.setNString(9, idempotencyKey);
            st.executeUpdate();
        }
    }

    private Long findActiveModelSessionForDisplay(String visitorKey, Timestamp acceptedAt)
            throws SQLException {
        String sql = "SELECT TOP (1) session_id FROM dbo.CustomerBehaviorSession "
                + "WHERE visitor_key=? AND sessionization_version=2 AND is_closed=0 "
                + "AND first_model_event_at<=? "
                + "AND last_model_event_at>=DATEADD(MINUTE,-30,?) "
                + "ORDER BY last_model_event_at DESC, session_id DESC";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, visitorKey);
            st.setTimestamp(2, acceptedAt, utcCalendar());
            st.setTimestamp(3, acceptedAt, utcCalendar());
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? rs.getLong(1) : null;
            }
        }
    }

    public boolean isTrackingSchemaAvailable() {
        if (connection == null) return false;
        String sql = "SELECT CASE WHEN "
                + "OBJECT_ID(N'dbo.CustomerBehaviorSession',N'U') IS NOT NULL AND "
                + "OBJECT_ID(N'dbo.CustomerBehaviorEvent',N'U') IS NOT NULL AND "
                + "OBJECT_ID(N'dbo.CustomerBehaviorAuxEvent',N'U') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorSession',N'visitor_key') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorSession',N'first_model_event_at') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorSession',N'last_model_event_at') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorSession',N'sessionization_version') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorSession',N'prediction_revision') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorEvent',N'idempotency_key') IS NOT NULL AND "
                + "COL_LENGTH(N'dbo.CustomerBehaviorPrediction',N'source_revision') IS NOT NULL "
                + "THEN 1 ELSE 0 END";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (SQLException ex) {
            return false;
        }
    }

    private String normalizeKey(String key) throws SQLException {
        if (key == null || key.isBlank()) return null;
        String value = key.trim();
        if (value.length() > 100) {
            throw new SQLException("Idempotency key dài quá 100 ký tự");
        }
        return value;
    }

    private void setNullableInt(PreparedStatement st, int index, Integer value) throws SQLException {
        if (value == null) st.setNull(index, Types.INTEGER);
        else st.setInt(index, value);
    }

    private Calendar utcCalendar() {
        return Calendar.getInstance(TimeZone.getTimeZone("UTC"));
    }

    private void rollbackQuietly() {
        try {
            connection.rollback();
        } catch (SQLException rollbackEx) {
            LOGGER.log(Level.WARNING, "Rollback behavior event thất bại: {0}", rollbackEx.getMessage());
        }
    }

    private void restoreAutoCommit(boolean oldAutoCommit) {
        try {
            connection.setAutoCommit(oldAutoCommit);
        } catch (SQLException ignored) {
            // Preserve the original tracking failure; DBContext owns the connection lifetime.
        }
    }

    private void logDatabaseProblem(String action, SQLException ex) {
        LOGGER.log(Level.WARNING,
                "Không thể {0}. Hãy kiểm tra migration Behavior SVM TEST. Chi tiết: {1}",
                new Object[]{action, ex.getMessage()});
    }

    private record SessionRow(long sessionId, Timestamp lastModelEventAt) { }
}
