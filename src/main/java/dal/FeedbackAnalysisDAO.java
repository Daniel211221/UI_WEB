package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.FeedbackAnalysis;

public class FeedbackAnalysisDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(FeedbackAnalysisDAO.class.getName());

    public boolean savePrediction(FeedbackAnalysis analysis) {
        if (connection == null || analysis == null || !isValidLabel(analysis.getPredictedLabel())) {
            return false;
        }

        String sql = "MERGE dbo.FeedbackAnalysis WITH (HOLDLOCK) AS target "
                + "USING (SELECT ? AS feedback_id) AS source "
                + "ON target.feedback_id = source.feedback_id "
                + "WHEN MATCHED THEN UPDATE SET predicted_label = ?, decision_margin = ?, "
                + "model_version = ?, inference_source = ?, analyzed_at = SYSDATETIME(), "
                + "needs_attention = CASE WHEN target.final_label IS NULL THEN ? "
                + "WHEN target.final_label = 'NEGATIVE' THEN 1 ELSE 0 END "
                + "WHEN NOT MATCHED THEN INSERT "
                + "(feedback_id, predicted_label, decision_margin, model_version, inference_source, analyzed_at, needs_attention) "
                + "VALUES (?, ?, ?, ?, ?, SYSDATETIME(), ?);";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, analysis.getFeedbackId());
            st.setString(2, analysis.getPredictedLabel());
            setNullableDouble(st, 3, analysis.getDecisionMargin());
            st.setString(4, analysis.getModelVersion());
            st.setString(5, normalizeInferenceSource(analysis.getInferenceSource()));
            st.setBoolean(6, analysis.isNeedsAttention());
            st.setInt(7, analysis.getFeedbackId());
            st.setString(8, analysis.getPredictedLabel());
            setNullableDouble(st, 9, analysis.getDecisionMargin());
            st.setString(10, analysis.getModelVersion());
            st.setString(11, normalizeInferenceSource(analysis.getInferenceSource()));
            st.setBoolean(12, analysis.isNeedsAttention());
            st.executeUpdate();
            return true;
        } catch (SQLException ex) {
            logDatabaseProblem("lưu dự đoán", ex);
            return false;
        }
    }

    public Map<Integer, FeedbackAnalysis> getAllAsMap() {
        Map<Integer, FeedbackAnalysis> result = new HashMap<>();
        if (connection == null) {
            return result;
        }

        String sql = "SELECT feedback_id, predicted_label, decision_margin, final_label, "
                + "model_version, inference_source, analyzed_at, needs_attention FROM dbo.FeedbackAnalysis";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                FeedbackAnalysis analysis = new FeedbackAnalysis();
                analysis.setFeedbackId(rs.getInt("feedback_id"));
                analysis.setPredictedLabel(rs.getString("predicted_label"));
                double margin = rs.getDouble("decision_margin");
                analysis.setDecisionMargin(rs.wasNull() ? null : margin);
                analysis.setFinalLabel(rs.getString("final_label"));
                analysis.setModelVersion(rs.getString("model_version"));
                analysis.setInferenceSource(rs.getString("inference_source"));
                analysis.setAnalyzedAt(rs.getTimestamp("analyzed_at"));
                analysis.setNeedsAttention(rs.getBoolean("needs_attention"));
                result.put(analysis.getFeedbackId(), analysis);
            }
        } catch (SQLException ex) {
            logDatabaseProblem("đọc kết quả phân tích", ex);
        }
        return result;
    }

    public boolean setFinalLabel(int feedbackId, String finalLabel) {
        if (connection == null || !isValidLabel(finalLabel)) {
            return false;
        }

        String sql = "UPDATE dbo.FeedbackAnalysis SET final_label = ?, "
                + "needs_attention = CASE WHEN ? = 'NEGATIVE' THEN 1 ELSE 0 END "
                + "WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, finalLabel);
            st.setString(2, finalLabel);
            st.setInt(3, feedbackId);
            return st.executeUpdate() > 0;
        } catch (SQLException ex) {
            logDatabaseProblem("sửa nhãn cảm xúc", ex);
            return false;
        }
    }

    public boolean clearFinalLabel(int feedbackId) {
        if (connection == null) {
            return false;
        }

        String sql = "UPDATE dbo.FeedbackAnalysis SET final_label = NULL, "
                + "needs_attention = CASE WHEN predicted_label = 'NEGATIVE' THEN 1 ELSE 0 END "
                + "WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, feedbackId);
            return st.executeUpdate() > 0;
        } catch (SQLException ex) {
            logDatabaseProblem("khôi phục nhãn SVM", ex);
            return false;
        }
    }

    public void deleteAnalysis(int feedbackId) {
        if (connection == null) {
            return;
        }
        String sql = "DELETE FROM dbo.FeedbackAnalysis WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, feedbackId);
            st.executeUpdate();
        } catch (SQLException ex) {
            logDatabaseProblem("xoá kết quả cũ sau khi khách sửa feedback", ex);
        }
    }

    public void markHandled(int feedbackId) {
        if (connection == null) {
            return;
        }
        String sql = "UPDATE dbo.FeedbackAnalysis SET needs_attention = 0 WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, feedbackId);
            st.executeUpdate();
        } catch (SQLException ex) {
            logDatabaseProblem("đánh dấu đã xử lý", ex);
        }
    }

    public boolean isTableAvailable() {
        if (connection == null) {
            return false;
        }
        String sql = "SELECT CASE WHEN OBJECT_ID(N'dbo.FeedbackAnalysis', N'U') IS NULL THEN 0 ELSE 1 END";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (SQLException ex) {
            return false;
        }
    }

    /**
     * Live sentiment distribution by laptop brand, using the effective label:
     * administrator override first, otherwise the stored Sentiment SVM prediction.
     * This deliberately queries the current FeedbackAnalysis contract rather than
     * reviving Phuoc's legacy prediction implementation.
     */
    public List<Map<String, Object>> getBrandSentimentStats() {
        List<Map<String, Object>> result = new ArrayList<>();
        if (connection == null) {
            return result;
        }

        String sql = "SELECT b.brand_name, "
                + "SUM(CASE WHEN COALESCE(fa.final_label, fa.predicted_label) = 'POSITIVE' THEN 1 ELSE 0 END) AS positive_count, "
                + "SUM(CASE WHEN COALESCE(fa.final_label, fa.predicted_label) = 'NEUTRAL' THEN 1 ELSE 0 END) AS neutral_count, "
                + "SUM(CASE WHEN COALESCE(fa.final_label, fa.predicted_label) = 'NEGATIVE' THEN 1 ELSE 0 END) AS negative_count "
                + "FROM dbo.Feedback f "
                + "JOIN dbo.FeedbackAnalysis fa ON f.feedback_id = fa.feedback_id "
                + "JOIN dbo.Products p ON f.product_id = p.product_id "
                + "JOIN dbo.Brands b ON p.brand_id = b.brand_id "
                + "LEFT JOIN dbo.Categories c ON p.category_id = c.category_id "
                + "WHERE f.status_fb = 1 "
                + "AND (c.category_name LIKE N'%Laptop%' OR p.category_id = 1) "
                + "AND COALESCE(fa.final_label, fa.predicted_label) IN ('POSITIVE','NEUTRAL','NEGATIVE') "
                + "GROUP BY b.brand_name "
                + "ORDER BY positive_count DESC, b.brand_name ASC";

        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                int positive = rs.getInt("positive_count");
                int neutral = rs.getInt("neutral_count");
                int negative = rs.getInt("negative_count");
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("brandName", rs.getString("brand_name"));
                row.put("positive", positive);
                row.put("neutral", neutral);
                row.put("negative", negative);
                row.put("total", positive + neutral + negative);
                result.add(row);
            }
        } catch (SQLException ex) {
            logDatabaseProblem("thống kê sentiment theo thương hiệu laptop", ex);
        }
        return result;
    }

    public static boolean isValidLabel(String label) {
        return "POSITIVE".equals(label) || "NEUTRAL".equals(label) || "NEGATIVE".equals(label);
    }

    private void setNullableDouble(PreparedStatement st, int parameterIndex, Double value) throws SQLException {
        if (value == null) {
            st.setNull(parameterIndex, Types.DOUBLE);
        } else {
            st.setDouble(parameterIndex, value);
        }
    }

    private static String normalizeInferenceSource(String source) {
        if ("PYTHON_API".equals(source)) return "PYTHON_API";
        return "IN_JVM";
    }

    private void logDatabaseProblem(String action, SQLException ex) {
        LOGGER.log(Level.WARNING,
                "Không thể {0} cho FeedbackAnalysis. Hãy chạy migration Sentiment TEST nếu thiếu cột inference_source. Chi tiết: {1}",
                new Object[]{action, ex.getMessage()});
    }
}
