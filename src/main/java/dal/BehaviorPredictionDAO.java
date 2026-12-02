package dal;

import com.google.gson.Gson;
import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Stores Behavior SVM predictions and their complete 59-feature snapshot. */
public class BehaviorPredictionDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(BehaviorPredictionDAO.class.getName());
    private static final Gson GSON = new Gson();

    public boolean insertPrediction(long sessionId,
                                    BehaviorFeatures features,
                                    BehaviorPrediction prediction) {
        if (connection == null || sessionId <= 0 || features == null || prediction == null) {
            return false;
        }

        double[] scores = prediction.getProbabilities();
        if (scores.length != 3) {
            return false;
        }

        String snapshot = featureSnapshot(features, prediction);
        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            // The SQL Server JDBC driver enables IMPLICIT_TRANSACTIONS when
            // auto-commit is disabled. EXEC sp_getapplock does not itself start
            // an implicit T-SQL transaction, so explicitly bootstrap one before
            // requesting a Transaction-owned prediction lock.
            SqlServerTransactionBootstrap.beginExplicitTransactionForApplicationLock(connection);
            acquirePredictionLock(sessionId);

            long currentRevision = readCurrentSessionRevision(sessionId);
            if (currentRevision < 0L || currentRevision != features.getSourceRevision()) {
                // A newer canonical event committed while this prediction was computing.
                // Do not persist a stale snapshot; the newer event's coordinator will retry.
                connection.rollback();
                return false;
            }

            String duplicateCheck = "SELECT TOP 1 feature_snapshot, source_revision FROM dbo.CustomerBehaviorPrediction "
                    + "WHERE session_id=? ORDER BY source_revision DESC, predicted_at DESC, prediction_id DESC";
            try (PreparedStatement check = connection.prepareStatement(duplicateCheck)) {
                check.setLong(1, sessionId);
                try (var rs = check.executeQuery()) {
                    if (rs.next()) {
                        long storedRevision = rs.getLong("source_revision");
                        if (storedRevision > features.getSourceRevision()) {
                            connection.rollback();
                            return false;
                        }
                        if (storedRevision == features.getSourceRevision()) {
                            if (snapshot.equals(rs.getString("feature_snapshot"))) {
                                connection.commit();
                                return true;
                            }
                            // Same event revision must produce the same immutable feature snapshot.
                            connection.rollback();
                            LOGGER.warning("Cùng prediction_revision nhưng feature snapshot khác nhau; từ chối ghi đè.");
                            return false;
                        }
                    }
                }
            }

            String sql = "INSERT INTO dbo.CustomerBehaviorPrediction "
                    + "(session_id, predicted_label, score_browsing, score_cart_no_purchase, "
                    + "score_purchase, model_version, feature_snapshot, source_revision) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement st = connection.prepareStatement(sql)) {
                st.setLong(1, sessionId);
                st.setString(2, prediction.getLabel());
                // Pairwise-Platt/Wu-Lin-Weng probabilities; not calibrated to natural website prevalence.
                st.setDouble(3, scores[0]);
                st.setDouble(4, scores[1]);
                st.setDouble(5, scores[2]);
                st.setString(6, prediction.getModelVersion());
                st.setNString(7, snapshot);
                st.setLong(8, features.getSourceRevision());
                boolean inserted = st.executeUpdate() == 1;
                connection.commit();
                return inserted;
            }
        } catch (SQLException ex) {
            try { connection.rollback(); } catch (SQLException rollbackEx) {
                LOGGER.log(Level.WARNING, "Rollback prediction thất bại: {0}", rollbackEx.getMessage());
            }
            LOGGER.log(Level.WARNING,
                    "Không thể lưu Behavior SVM prediction cho session {0}: {1}",
                    new Object[]{sessionId, ex.getMessage()});
            return false;
        } finally {
            try { connection.setAutoCommit(oldAutoCommit); } catch (SQLException ignored) { }
        }
    }

    private long readCurrentSessionRevision(long sessionId) throws SQLException {
        String sql = "SELECT prediction_revision FROM dbo.CustomerBehaviorSession WITH (UPDLOCK, HOLDLOCK) "
                + "WHERE session_id=? AND sessionization_version=2";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            try (var rs = st.executeQuery()) {
                return rs.next() ? rs.getLong(1) : -1L;
            }
        }
    }

    private void acquirePredictionLock(long sessionId) throws SQLException {
        String sql = "SET NOCOUNT ON; DECLARE @lockResult INT; "
                + "EXEC @lockResult = sys.sp_getapplock "
                + "@Resource = ?, @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000; "
                + "SELECT @lockResult AS lock_result;";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, "BehaviorK5Prediction:" + sessionId);
            boolean hasResult = st.execute();
            boolean found = false;
            int lockResult = -999;
            while (true) {
                if (hasResult) {
                    try (var rs = st.getResultSet()) {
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
                throw new SQLException("Không lấy được prediction lock cho session " + sessionId
                        + " (sp_getapplock=" + lockResult + ")");
            }
        }
    }

    /** Gets the latest behavior label for optional website personalization. */
    public String findLatestLabelBySessionKey(String sessionKey) {
        if (connection == null || sessionKey == null || sessionKey.isBlank()) {
            return null;
        }
        String sql = "SELECT TOP 1 p.predicted_label "
                + "FROM dbo.CustomerBehaviorPrediction p "
                + "INNER JOIN dbo.CustomerBehaviorSession s ON s.session_id = p.session_id "
                + "WHERE s.session_key = ? AND p.source_revision=s.prediction_revision "
                + "ORDER BY p.predicted_at DESC, p.prediction_id DESC";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, sessionKey);
            try (var rs = st.executeQuery()) {
                return rs.next() ? rs.getString("predicted_label") : null;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.FINE,
                    "Không thể đọc prediction mới nhất cho behavior session: {0}", ex.getMessage());
            return null;
        }
    }

    private String featureSnapshot(BehaviorFeatures features, BehaviorPrediction prediction) {
        Map<String, Object> snapshot = new LinkedHashMap<>();
        double[] vector = features.toArray();
        snapshot.put("model_version", prediction.getModelVersion());
        snapshot.put("event_revision", features.getSourceRevision());
        snapshot.put("feature_order", BehaviorFeatures.FEATURE_ORDER);
        snapshot.put("features", vector);
        snapshot.put("class_order", new String[]{"BROWSING", "CART_NO_PURCHASE", "PURCHASE"});
        snapshot.put("probabilities", prediction.getProbabilities());
        snapshot.put("visitor_history_sessions", features.getVisitorHistory().getHistSessions());
        snapshot.put("score_note", "Xác suất Platt theo benchmark cân bằng; chưa hiệu chỉnh theo tỷ lệ hành vi thực tế của website.");
        // Keep named feature keys as well as the ordered vector so the existing
        // admin dashboard can explain the current prefix without a separate parser.
        for (int i = 0; i < vector.length; i++) {
            snapshot.put(BehaviorFeatures.FEATURE_ORDER.get(i), vector[i]);
        }
        return GSON.toJson(snapshot);
    }
}
