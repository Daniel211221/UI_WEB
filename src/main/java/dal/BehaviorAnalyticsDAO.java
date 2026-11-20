package dal;

import model.BehaviorAnalyticsSummary;
import model.BehaviorEventRecord;
import model.BehaviorPredictionRecord;
import model.BehaviorSessionAnalytics;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Read-only DAO for the Admin Behavior Analytics dashboard. */
public class BehaviorAnalyticsDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(BehaviorAnalyticsDAO.class.getName());

    /**
     * Selects the prediction used for session-level comparison without outcome leakage.
     * If a session contains a PURCHASE event, only predictions strictly earlier than its
     * first PURCHASE event are eligible. For sessions with no purchase, the latest prediction
     * is eligible; it is compared only after explicit logout, a purchase, or the 30-minute
     * inactivity fallback finalizes the session. Full prediction history remains available
     * in getPredictions() for debugging.
     */
    private boolean isSourceColumnAvailable() {
        if (connection == null) return false;
        String sql = "SELECT COL_LENGTH(N'dbo.CustomerBehaviorPrediction', N'inference_source')";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() && rs.getObject(1) != null;
        } catch (SQLException ex) {
            return false;
        }
    }

    private String buildSessionCtes(boolean hasInferenceSource) {
        String sourceExpr = hasInferenceSource ? "p.inference_source" : "CAST('IN_JVM' AS VARCHAR(20))";
        return "WITH EventAgg AS ("
                + " SELECT session_id, COUNT(*) AS event_count,"
                + " SUM(CASE WHEN event_type='PRODUCT_VIEW' THEN 1 ELSE 0 END) AS view_count,"
                + " SUM(CASE WHEN event_type='ADD_TO_CART' THEN 1 ELSE 0 END) AS cart_count,"
                + " SUM(CASE WHEN event_type='REMOVE_FROM_CART' THEN 1 ELSE 0 END) AS remove_count,"
                + " MAX(CASE WHEN event_type='PURCHASE' THEN 1 ELSE 0 END) AS has_purchase,"
                + " MIN(CASE WHEN event_type='PURCHASE' THEN event_time END) AS first_purchase_at,"
                + " MAX(CASE WHEN event_type='PURCHASE' THEN order_id END) AS order_id"
                + " FROM dbo.CustomerBehaviorEvent GROUP BY session_id"
                + "), EligiblePrediction AS ("
                + " SELECT p.prediction_id, p.session_id, p.predicted_label, p.model_version, p.feature_snapshot, p.predicted_at, "
                + sourceExpr + " AS inference_source"
                + " FROM dbo.CustomerBehaviorPrediction p"
                + " LEFT JOIN EventAgg e ON e.session_id = p.session_id"
                + " WHERE COALESCE(e.has_purchase, 0) = 0"
                + " OR (COALESCE(e.has_purchase, 0) = 1 AND e.first_purchase_at IS NOT NULL"
                + " AND p.predicted_at < e.first_purchase_at)"
                + "), EvaluationPrediction AS ("
                + " SELECT prediction_id, session_id, predicted_label, model_version, feature_snapshot, predicted_at, inference_source,"
                + " ROW_NUMBER() OVER (PARTITION BY session_id ORDER BY predicted_at DESC, prediction_id DESC) AS rn"
                + " FROM EligiblePrediction"
                + ") ";
    }

    public boolean isSchemaAvailable() {
        if (connection == null) return false;
        String sql = "SELECT CASE WHEN "
                + "OBJECT_ID(N'dbo.CustomerBehaviorSession',N'U') IS NOT NULL AND "
                + "OBJECT_ID(N'dbo.CustomerBehaviorEvent',N'U') IS NOT NULL AND "
                + "OBJECT_ID(N'dbo.CustomerBehaviorPrediction',N'U') IS NOT NULL "
                + "THEN 1 ELSE 0 END";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (SQLException ex) {
            return false;
        }
    }

    public BehaviorAnalyticsSummary getSummary() {
        String sql = buildSessionCtes(false)
                + "SELECT "
                + " COUNT(*) AS total_sessions,"
                + " SUM(CASE WHEN lp.predicted_label='BROWSING' THEN 1 ELSE 0 END) AS pred_browsing,"
                + " SUM(CASE WHEN lp.predicted_label='CART_NO_PURCHASE' THEN 1 ELSE 0 END) AS pred_cart,"
                + " SUM(CASE WHEN lp.predicted_label='PURCHASE' THEN 1 ELSE 0 END) AS pred_purchase,"
                + " SUM(CASE WHEN COALESCE(e.has_purchase,0)=1 THEN 1 ELSE 0 END) AS actual_purchases,"
                + " SUM(CASE WHEN COALESCE(e.has_purchase,0)=1 OR COALESCE(s.is_closed,0)=1 OR s.last_activity_at <= DATEADD(MINUTE,-30,SYSUTCDATETIME()) THEN 1 ELSE 0 END) AS finalized_sessions,"
                + " SUM(CASE WHEN lp.predicted_label IS NOT NULL AND (COALESCE(e.has_purchase,0)=1 OR COALESCE(s.is_closed,0)=1 OR s.last_activity_at <= DATEADD(MINUTE,-30,SYSUTCDATETIME())) THEN 1 ELSE 0 END) AS finalized_with_prediction,"
                + " SUM(CASE WHEN lp.predicted_label IS NOT NULL "
                + " AND (COALESCE(e.has_purchase,0)=1 OR COALESCE(s.is_closed,0)=1 OR s.last_activity_at <= DATEADD(MINUTE,-30,SYSUTCDATETIME()))"
                + " AND lp.predicted_label = CASE WHEN COALESCE(e.has_purchase,0)=1 THEN 'PURCHASE' WHEN COALESCE(e.cart_count,0)>0 THEN 'CART_NO_PURCHASE' ELSE 'BROWSING' END"
                + " THEN 1 ELSE 0 END) AS matched_finalized"
                + " FROM dbo.CustomerBehaviorSession s"
                + " LEFT JOIN EventAgg e ON e.session_id=s.session_id"
                + " LEFT JOIN EvaluationPrediction lp ON lp.session_id=s.session_id AND lp.rn=1";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            if (rs.next()) {
                return new BehaviorAnalyticsSummary(
                        rs.getLong("total_sessions"),
                        rs.getLong("pred_browsing"),
                        rs.getLong("pred_cart"),
                        rs.getLong("pred_purchase"),
                        rs.getLong("actual_purchases"),
                        rs.getLong("finalized_sessions"),
                        rs.getLong("finalized_with_prediction"),
                        rs.getLong("matched_finalized")
                );
            }
        } catch (SQLException ex) {
            log("đọc behavior analytics summary", ex);
        }
        return new BehaviorAnalyticsSummary(0,0,0,0,0,0,0,0);
    }

    public List<BehaviorSessionAnalytics> getRecentSessions(int limit) {
        int safeLimit = Math.max(1, Math.min(limit, 500));
        boolean hasSource = isSourceColumnAvailable();
        String sql = buildSessionCtes(hasSource)
                + "SELECT TOP " + safeLimit + " s.session_id, s.session_key, s.user_id, u.username, u.fullname,"
                + " DATEADD(HOUR,7,s.started_at) AS started_at_local,"
                + " DATEADD(HOUR,7,s.last_activity_at) AS last_activity_at_local,"
                + " COALESCE(e.event_count,0) AS event_count, COALESCE(e.view_count,0) AS view_count,"
                + " COALESCE(e.cart_count,0) AS cart_count, COALESCE(e.remove_count,0) AS remove_count,"
                + " COALESCE(e.has_purchase,0) AS has_purchase, e.order_id,"
                + " lp.prediction_id AS selected_prediction_id, lp.predicted_label, DATEADD(HOUR,7,lp.predicted_at) AS predicted_at_local, lp.feature_snapshot,"
                + " lp.inference_source,"
                + " CASE WHEN COALESCE(e.has_purchase,0)=1 THEN 'PURCHASE' WHEN COALESCE(e.cart_count,0)>0 THEN 'CART_NO_PURCHASE' ELSE 'BROWSING' END AS observed_label,"
                + " CASE WHEN COALESCE(e.has_purchase,0)=1 OR COALESCE(s.is_closed,0)=1 OR s.last_activity_at <= DATEADD(MINUTE,-30,SYSUTCDATETIME()) THEN 1 ELSE 0 END AS finalized"
                + " FROM dbo.CustomerBehaviorSession s"
                + " LEFT JOIN dbo.Users u ON u.user_id=s.user_id"
                + " LEFT JOIN EventAgg e ON e.session_id=s.session_id"
                + " LEFT JOIN EvaluationPrediction lp ON lp.session_id=s.session_id AND lp.rn=1"
                + " ORDER BY s.session_id DESC";

        List<BehaviorSessionAnalytics> result = new ArrayList<>();
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                String prediction = rs.getString("predicted_label");
                String observed = rs.getString("observed_label");
                boolean finalized = rs.getBoolean("finalized");
                Boolean matched = prediction == null || !finalized ? null : prediction.equals(observed);
                String source = rs.getString("inference_source");
                result.add(new BehaviorSessionAnalytics(
                        rs.getLong("session_id"),
                        rs.getString("session_key"),
                        nullableInt(rs, "user_id"),
                        rs.getString("username"),
                        rs.getString("fullname"),
                        rs.getTimestamp("started_at_local"),
                        rs.getTimestamp("last_activity_at_local"),
                        rs.getInt("event_count"),
                        rs.getInt("view_count"),
                        rs.getInt("cart_count"),
                        rs.getInt("remove_count"),
                        rs.getBoolean("has_purchase"),
                        nullableInt(rs, "order_id"),
                        nullableLong(rs, "selected_prediction_id"),
                        prediction,
                        rs.getTimestamp("predicted_at_local"),
                        rs.getString("feature_snapshot"),
                        observed,
                        finalized,
                        matched,
                        source
                ));
            }
        } catch (SQLException ex) {
            log("đọc danh sách behavior sessions", ex);
        }
        return result;
    }

    public List<BehaviorEventRecord> getEvents(long sessionId) {
        String sql = "SELECT event_id,event_type,product_id,order_id,quantity,cart_value,"
                + "DATEADD(HOUR,7,event_time) AS event_time_local,event_data "
                + "FROM dbo.CustomerBehaviorEvent WHERE session_id=? ORDER BY event_id";
        List<BehaviorEventRecord> result = new ArrayList<>();
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    result.add(new BehaviorEventRecord(
                            rs.getLong("event_id"),
                            rs.getString("event_type"),
                            nullableInt(rs, "product_id"),
                            nullableInt(rs, "order_id"),
                            nullableInt(rs, "quantity"),
                            rs.getBigDecimal("cart_value"),
                            rs.getTimestamp("event_time_local"),
                            rs.getString("event_data")
                    ));
                }
            }
        } catch (SQLException ex) {
            log("đọc event timeline", ex);
        }
        return result;
    }

    public List<BehaviorPredictionRecord> getPredictions(long sessionId) {
        String sql = "SELECT prediction_id,predicted_label,model_version,feature_snapshot,"
                + "DATEADD(HOUR,7,predicted_at) AS predicted_at_local "
                + "FROM dbo.CustomerBehaviorPrediction WHERE session_id=? ORDER BY prediction_id";
        List<BehaviorPredictionRecord> result = new ArrayList<>();
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    result.add(new BehaviorPredictionRecord(
                            rs.getLong("prediction_id"),
                            rs.getString("predicted_label"),
                            rs.getString("model_version"),
                            rs.getString("feature_snapshot"),
                            rs.getTimestamp("predicted_at_local")
                    ));
                }
            }
        } catch (SQLException ex) {
            log("đọc prediction history", ex);
        }
        return result;
    }

    private Integer nullableInt(ResultSet rs, String column) throws SQLException {
        int value = rs.getInt(column);
        return rs.wasNull() ? null : value;
    }

    private Long nullableLong(ResultSet rs, String column) throws SQLException {
        long value = rs.getLong(column);
        return rs.wasNull() ? null : value;
    }

    private void log(String action, SQLException ex) {
        LOGGER.log(Level.WARNING, "Không thể {0}: {1}", new Object[]{action, ex.getMessage()});
    }
}
