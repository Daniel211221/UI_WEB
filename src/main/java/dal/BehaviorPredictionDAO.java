package dal;

import com.google.gson.Gson;
import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Stores Behavior SVM predictions without changing the shopping transaction. */
public class BehaviorPredictionDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(BehaviorPredictionDAO.class.getName());
    private static final Gson GSON = new Gson();

    public boolean insertPrediction(long sessionId,
                                    BehaviorFeatures features,
                                    BehaviorPrediction prediction) {
        if (connection == null || sessionId <= 0 || features == null || prediction == null) {
            return false;
        }

        String sqlWithSource = "INSERT INTO dbo.CustomerBehaviorPrediction "
                + "(session_id, predicted_label, score_browsing, score_cart_no_purchase, "
                + "score_purchase, model_version, feature_snapshot, inference_source) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        String source = prediction.getInferenceSource() != null ? prediction.getInferenceSource() : "IN_JVM";

        try (PreparedStatement st = connection.prepareStatement(sqlWithSource)) {
            st.setLong(1, sessionId);
            st.setString(2, prediction.getLabel());
            st.setNull(3, Types.DOUBLE);
            st.setNull(4, Types.DOUBLE);
            st.setNull(5, Types.DOUBLE);
            st.setString(6, prediction.getModelVersion());
            st.setNString(7, featureSnapshot(features, prediction));
            st.setString(8, source);
            return st.executeUpdate() == 1;
        } catch (SQLException ex) {
            // Fallback nếu cột inference_source chưa tồn tại trong DB
            if (ex.getMessage() != null && ex.getMessage().contains("inference_source")) {
                return insertPredictionLegacy(sessionId, features, prediction);
            }
            LOGGER.log(Level.WARNING,
                    "Không thể lưu Behavior SVM prediction cho session {0}: {1}",
                    new Object[]{sessionId, ex.getMessage()});
            return false;
        }
    }

    private boolean insertPredictionLegacy(long sessionId,
                                          BehaviorFeatures features,
                                          BehaviorPrediction prediction) {
        String sql = "INSERT INTO dbo.CustomerBehaviorPrediction "
                + "(session_id, predicted_label, score_browsing, score_cart_no_purchase, "
                + "score_purchase, model_version, feature_snapshot) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, sessionId);
            st.setString(2, prediction.getLabel());
            st.setNull(3, Types.DOUBLE);
            st.setNull(4, Types.DOUBLE);
            st.setNull(5, Types.DOUBLE);
            st.setString(6, prediction.getModelVersion());
            st.setNString(7, featureSnapshot(features, prediction));
            return st.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.WARNING,
                    "Không thể lưu Behavior SVM prediction legacy cho session {0}: {1}",
                    new Object[]{sessionId, ex.getMessage()});
            return false;
        }
    }

    /**
     * Lấy nhãn SVM mới nhất của behavior session hiện tại để cá nhân hóa UI.
     * Không thay đổi dữ liệu prediction và không ảnh hưởng quá trình huấn luyện/inference.
     */
    public String findLatestLabelBySessionKey(String sessionKey) {
        if (connection == null || sessionKey == null || sessionKey.isBlank()) {
            return null;
        }

        String sql = "SELECT TOP 1 p.predicted_label "
                + "FROM dbo.CustomerBehaviorPrediction p "
                + "INNER JOIN dbo.CustomerBehaviorSession s ON s.session_id = p.session_id "
                + "WHERE s.session_key = ? "
                + "ORDER BY p.predicted_at DESC, p.prediction_id DESC";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, sessionKey);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? rs.getString("predicted_label") : null;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.FINE,
                    "Không thể đọc prediction mới nhất cho behavior session: {0}",
                    ex.getMessage());
            return null;
        }
    }

    private String featureSnapshot(BehaviorFeatures f, BehaviorPrediction prediction) {
        Map<String, Object> snapshot = new LinkedHashMap<>();
        snapshot.put("duration_sec", f.getDurationSec());
        snapshot.put("event_count", f.getEventCount());
        snapshot.put("view_count", f.getViewCount());
        snapshot.put("addtocart_count", f.getAddToCartCount());
        snapshot.put("unique_items", f.getUniqueItems());
        snapshot.put("time_to_first_cart_sec", f.getTimeToFirstCartSec());
        snapshot.put("mean_gap_sec", f.getMeanGapSec());
        snapshot.put("max_gap_sec", f.getMaxGapSec());
        snapshot.put("weekend", f.getWeekend());
        snapshot.put("is_returning", f.getReturning());
        snapshot.put("unique_view_items", f.getUniqueViewItems());
        snapshot.put("unique_cart_items", f.getUniqueCartItems());
        snapshot.put("views_after_first_cart", f.getViewsAfterFirstCart());
        snapshot.put("last_event_is_cart", f.getLastEventIsCart());
        snapshot.put("time_since_first_cart_sec", f.getTimeSinceFirstCartSec());
        snapshot.put("cart_event_ratio", f.getCartEventRatio());
        snapshot.put("cart_repeat_count", f.getCartRepeatCount());
        double[] vector = f.toArray();
        snapshot.put("log1p_duration_sec", vector[17]);
        snapshot.put("log1p_mean_gap_sec", vector[18]);
        snapshot.put("log1p_max_gap_sec", vector[19]);
        snapshot.put("log1p_time_to_first_cart_sec", vector[20]);
        snapshot.put("log1p_time_since_first_cart_sec", vector[21]);
        snapshot.put("view_repeat_count", vector[22]);
        snapshot.put("item_repeat_count", vector[23]);
        snapshot.put("unique_item_ratio", vector[24]);
        snapshot.put("views_per_sec", vector[25]);
        snapshot.put("cart_position_ratio", vector[26]);
        snapshot.put("votes", prediction.getVotes());
        snapshot.put("pairwise_decision_values", prediction.getPairwiseDecisionValues());
        return GSON.toJson(snapshot);
    }
}
