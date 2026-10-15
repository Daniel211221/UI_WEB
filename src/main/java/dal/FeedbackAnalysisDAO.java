package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.HashMap;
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
                + "model_version = ?, analyzed_at = SYSDATETIME(), "
                + "needs_attention = CASE WHEN target.final_label IS NULL THEN ? "
                + "WHEN target.final_label = 'NEGATIVE' THEN 1 ELSE 0 END "
                + "WHEN NOT MATCHED THEN INSERT "
                + "(feedback_id, predicted_label, decision_margin, model_version, analyzed_at, needs_attention) "
                + "VALUES (?, ?, ?, ?, SYSDATETIME(), ?);";

        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, analysis.getFeedbackId());
            st.setString(2, analysis.getPredictedLabel());
            setNullableDouble(st, 3, analysis.getDecisionMargin());
            st.setString(4, analysis.getModelVersion());
            st.setBoolean(5, analysis.isNeedsAttention());
            st.setInt(6, analysis.getFeedbackId());
            st.setString(7, analysis.getPredictedLabel());
            setNullableDouble(st, 8, analysis.getDecisionMargin());
            st.setString(9, analysis.getModelVersion());
            st.setBoolean(10, analysis.isNeedsAttention());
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
                + "model_version, analyzed_at, needs_attention FROM dbo.FeedbackAnalysis";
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

    private void logDatabaseProblem(String action, SQLException ex) {
        LOGGER.log(Level.WARNING,
                "Không thể {0} cho FeedbackAnalysis. Hãy chạy database/feedback_sentiment_svm.sql. Chi tiết: {1}",
                new Object[]{action, ex.getMessage()});
    }
}
