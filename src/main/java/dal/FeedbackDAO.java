package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Feedback;
import model.FeedbackAnalysis;
import model.FeedbackMedia;
import model.FeedbackReply;

public class FeedbackDAO extends DBContext {

    // Định nghĩa hằng số Trạng thái theo yêu cầu của bạn
    public static final int STATUS_SHOW = 1; // 1: Hiển thị
    public static final int STATUS_HIDE = 0; // 0: Đã ẩn

    // =========================================================================
    // KHU VỰC DÀNH CHO KHÁCH HÀNG (CLIENT SIDE)
    // =========================================================================

    /**
     * Kiểm tra xem user đã từng mua sản phẩm này và đơn hàng đã "Đã giao" hay chưa
     */
    public boolean checkUserPurchased(int userId, int productId) {
        String sql = "SELECT COUNT(*) FROM Orders o "
                + "JOIN OrderDetails od ON o.order_id = od.order_id "
                + "WHERE o.user_id = ? AND od.product_id = ? AND o.status_od = N'Đã giao'";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, userId);
            st.setInt(2, productId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * KIỂM TRA ĐÃ ĐÁNH GIÁ CHƯA: Kiểm tra xem user này đã đánh giá sản phẩm này trước đó chưa
     */
    public boolean hasUserReviewedProduct(int userId, int productId) {
        String sql = "SELECT COUNT(*) FROM Feedback WHERE user_id = ? AND product_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, userId);
            st.setInt(2, productId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Thêm mới một Đánh giá (Feedback) - Trạng thái mặc định là 1 (Hiển thị)
     */
    public int insertFeedback(Feedback fb) {
        String sql = "INSERT INTO Feedback (product_id, user_id, rating, comment, is_purchased, edit_count, status_fb, created_at, likes) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, GETDATE(), 0)";
        try (PreparedStatement st = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            st.setInt(1, fb.getProduct_id());
            st.setInt(2, fb.getUser_id());
            st.setInt(3, fb.getRating());
            st.setString(4, fb.getComment());
            st.setBoolean(5, fb.isPurchased());
            st.setInt(6, 0);
            st.setInt(7, STATUS_SHOW);

            int affectedRows = st.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = st.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        return generatedKeys.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public String toggleReaction(int feedbackId, int userId, int reactionType) {
        int currentReaction = 0;
        String checkSql = "SELECT reaction_type FROM FeedbackReactions WHERE feedback_id = ? AND user_id = ?";
        try (PreparedStatement st = connection.prepareStatement(checkSql)) {
            st.setInt(1, feedbackId);
            st.setInt(2, userId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    currentReaction = rs.getInt("reaction_type");
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }

        String deleteReaction = "DELETE FROM FeedbackReactions WHERE feedback_id = ? AND user_id = ?";
        String insertReaction = "INSERT INTO FeedbackReactions (feedback_id, user_id, reaction_type) VALUES (?, ?, ?)";
        String updateReaction = "UPDATE FeedbackReactions SET reaction_type = ? WHERE feedback_id = ? AND user_id = ?";

        try {
            connection.setAutoCommit(false);

            if (currentReaction == reactionType) {
                try (PreparedStatement st = connection.prepareStatement(deleteReaction)) {
                    st.setInt(1, feedbackId);
                    st.setInt(2, userId);
                    st.executeUpdate();
                }
                String updateFb = (reactionType == 1)
                        ? "UPDATE Feedback SET likes = likes - 1 WHERE feedback_id = ? AND likes > 0"
                        : "UPDATE Feedback SET dislikes = dislikes - 1 WHERE feedback_id = ? AND dislikes > 0";
                try (PreparedStatement st = connection.prepareStatement(updateFb)) {
                    st.setInt(1, feedbackId);
                    st.executeUpdate();
                }
                connection.commit();
                return "cleared";
            } else {
                if (currentReaction == 0) {
                    try (PreparedStatement st = connection.prepareStatement(insertReaction)) {
                        st.setInt(1, feedbackId);
                        st.setInt(2, userId);
                        st.setInt(3, reactionType);
                        st.executeUpdate();
                    }
                    String updateFb = (reactionType == 1)
                            ? "UPDATE Feedback SET likes = likes + 1 WHERE feedback_id = ?"
                            : "UPDATE Feedback SET dislikes = dislikes + 1 WHERE feedback_id = ?";
                    try (PreparedStatement st = connection.prepareStatement(updateFb)) {
                        st.setInt(1, feedbackId);
                        st.executeUpdate();
                    }
                } else {
                    try (PreparedStatement st = connection.prepareStatement(updateReaction)) {
                        st.setInt(1, reactionType);
                        st.setInt(2, feedbackId);
                        st.setInt(3, userId);
                        st.executeUpdate();
                    }
                    String updateFb = (reactionType == 1)
                            ? "UPDATE Feedback SET likes = likes + 1, dislikes = dislikes - 1 WHERE feedback_id = ? AND dislikes > 0"
                            : "UPDATE Feedback SET dislikes = dislikes + 1, likes = likes - 1 WHERE feedback_id = ? AND likes > 0";
                    try (PreparedStatement st = connection.prepareStatement(updateFb)) {
                        st.setInt(1, feedbackId);
                        st.executeUpdate();
                    }
                }
                connection.commit();
                return (reactionType == 1) ? "liked" : "disliked";
            }
        } catch (SQLException e) {
            try { connection.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            e.printStackTrace();
        } finally {
            try { connection.setAutoCommit(true); } catch (SQLException e) { e.printStackTrace(); }
        }
        return "error";
    }

    /**
     * Lưu thông tin đường dẫn Ảnh/Video của bài Đánh giá
     */
    public void insertFeedbackMedia(FeedbackMedia media) {
        String sql = "INSERT INTO FeedbackMedia (feedback_id, media_url, media_type) VALUES (?, ?, ?)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, media.getFeedback_id());
            st.setString(2, media.getMedia_url());
            st.setString(3, media.getMedia_type());
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * Lấy danh sách toàn bộ đánh giá đang hiển thị của sản phẩm
     */
    public List<Feedback> getFeedbacksByProductId(int productId, int currentUserId) {
        List<Feedback> list = new ArrayList<>();
        String sql = "SELECT f.*, u.fullname, r.reply_text, "
                + "ISNULL(fr.reaction_type, 0) AS user_reaction, "
                + "fa.predicted_label, fa.final_label, fa.decision_margin, fa.needs_attention, fa.model_version, fa.analyzed_at, fa.inference_source "
                + "FROM Feedback f "
                + "JOIN Users u ON f.user_id = u.user_id "
                + "LEFT JOIN FeedbackAnalysis fa ON f.feedback_id = fa.feedback_id "
                + "LEFT JOIN FeedbackReplies r ON f.feedback_id = r.feedback_id "
                + "LEFT JOIN FeedbackReactions fr ON f.feedback_id = fr.feedback_id AND fr.user_id = ? "
                + "WHERE f.product_id = ? AND f.status_fb = ? "
                + "ORDER BY f.created_at DESC";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, currentUserId);
            st.setInt(2, productId);
            st.setInt(3, STATUS_SHOW);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToFeedback(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * LỌC THEO SAO: Lấy danh sách đánh giá theo số sao lựa chọn (Ví dụ: Chỉ xem các bài 5 sao)
     */
    public List<Feedback> getFeedbacksByProductIdAndStar(int productId, int star, int currentUserId) {
        List<Feedback> list = new ArrayList<>();
        String sql = "SELECT f.*, u.fullname, r.reply_text, "
                + "ISNULL(fr.reaction_type, 0) AS user_reaction, "
                + "fa.predicted_label, fa.final_label, fa.decision_margin, fa.needs_attention, fa.model_version, fa.analyzed_at, fa.inference_source "
                + "FROM Feedback f "
                + "JOIN Users u ON f.user_id = u.user_id "
                + "LEFT JOIN FeedbackAnalysis fa ON f.feedback_id = fa.feedback_id "
                + "LEFT JOIN FeedbackReplies r ON f.feedback_id = r.feedback_id "
                + "LEFT JOIN FeedbackReactions fr ON f.feedback_id = fr.feedback_id AND fr.user_id = ? "
                + "WHERE f.product_id = ? AND f.rating = ? AND f.status_fb = ? "
                + "ORDER BY f.created_at DESC";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, currentUserId);
            st.setInt(2, productId);
            st.setInt(3, star);
            st.setInt(4, STATUS_SHOW);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToFeedback(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * COUNT FEEDBACK: Đếm tổng số lượng đánh giá đang hiển thị của sản phẩm
     */
    public int getTotalFeedbackCount(int productId) {
        String sql = "SELECT COUNT(*) FROM Feedback WHERE product_id = ? AND status_fb = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setInt(2, STATUS_SHOW);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * AVERAGE RATING: Tính số điểm đánh giá trung bình của sản phẩm
     */
    public double getAverageRating(int productId) {
        String sql = "SELECT AVG(CAST(rating AS FLOAT)) FROM Feedback WHERE product_id = ? AND status_fb = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setInt(2, STATUS_SHOW);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    // Làm tròn đến 1 chữ số thập phân (Ví dụ: 4.7)
                    return Math.round(rs.getDouble(1) * 10.0) / 10.0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    /**
     * THỐNG KÊ SỐ SAO: Đếm số lượng đánh giá cho từng loại sao từ 1 đến 5
     * Kết quả trả về Map với Key là số sao (1-5), Value là tổng số lượng bài viết của sao đó
     */
    public Map<Integer, Integer> getStarStatistics(int productId) {
        Map<Integer, Integer> stats = new HashMap<>();
        // Khởi tạo mặc định từ 1 đến 5 sao đều bằng 0 bài đánh giá
        for (int i = 1; i <= 5; i++) {
            stats.put(i, 0);
        }

        String sql = "SELECT rating, COUNT(*) as count FROM Feedback WHERE product_id = ? AND status_fb = ? GROUP BY rating";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setInt(2, STATUS_SHOW);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    stats.put(rs.getInt("rating"), rs.getInt("count"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return stats;
    }

    /**
     * Lấy danh sách file Media (Ảnh/Video) theo ID Đánh giá
     */
    public List<FeedbackMedia> getMediaByFeedbackId(int feedbackId) {
        List<FeedbackMedia> list = new ArrayList<>();
        String sql = "SELECT * FROM FeedbackMedia WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, feedbackId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    FeedbackMedia m = new FeedbackMedia(
                            rs.getInt("media_id"),
                            rs.getInt("feedback_id"),
                            rs.getString("media_url"),
                            rs.getString("media_type")
                    );
                    list.add(m);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Lấy câu trả lời của Admin đối với đánh giá đó (Nếu có)
     */
    public FeedbackReply getReplyByFeedbackId(int feedbackId) {
        String sql = "SELECT * FROM FeedbackReplies WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, feedbackId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return new FeedbackReply(
                            rs.getInt("reply_id"),
                            rs.getInt("feedback_id"),
                            rs.getInt("admin_id"),
                            rs.getString("reply_text"),
                            rs.getTimestamp("created_at")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Cập nhật chỉnh sửa đánh giá từ khách hàng (Chỉ cho phép nếu edit_count == 0)
     */
    public boolean updateFeedback(Feedback fb) {
        String sql = "UPDATE Feedback SET rating = ?, comment = ?, edit_count = edit_count + 1, updated_at = GETDATE() "
                + "WHERE feedback_id = ? AND edit_count = 0";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, fb.getRating());
            st.setString(2, fb.getComment());
            st.setInt(3, fb.getFeedback_id());

            int rows = st.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // =========================================================================
    // KHU VỰC DÀNH CHO QUẢN TRỊ VIÊN (ADMIN SIDE)
    // =========================================================================

    /**
     * Admin xem toàn bộ feedback trong hệ thống (Cả hiển thị và đã ẩn)
     */
    public List<Feedback> getAllFeedbacks() {
        List<Feedback> list = new ArrayList<>();
        String sql = "SELECT f.*, u.fullname, r.reply_text FROM Feedback f "
                + "JOIN Users u ON f.user_id = u.user_id "
                + "LEFT JOIN FeedbackReplies r ON f.feedback_id = r.feedback_id "
                + "ORDER BY f.created_at DESC";
        try (PreparedStatement st = connection.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSetToFeedback(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Ẩn/Hiện feedback dựa trên mã số truyền vào (Dùng STATUS_SHOW hoặc STATUS_HIDE)
     */
    public void updateFeedbackStatus(int feedbackId, int status) {
        String sql = "UPDATE Feedback SET status_fb = ? WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, status);
            st.setInt(2, feedbackId);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * Xóa feedback spam
     */
    public void deleteFeedback(int feedbackId) {
        String sql = "DELETE FROM Feedback WHERE feedback_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, feedbackId);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * Admin trả lời hoặc sửa lại câu trả lời
     */
    public void insertOrUpdateReply(FeedbackReply reply) {
        String checkSql = "SELECT COUNT(*) FROM FeedbackReplies WHERE feedback_id = ?";
        String insertSql = "INSERT INTO FeedbackReplies (feedback_id, admin_id, reply_text, created_at) VALUES (?, ?, ?, GETDATE())";
        String updateSql = "UPDATE FeedbackReplies SET admin_id = ?, reply_text = ?, created_at = GETDATE() WHERE feedback_id = ?";

        try (PreparedStatement stCheck = connection.prepareStatement(checkSql)) {
            stCheck.setInt(1, reply.getFeedback_id());
            try (ResultSet rs = stCheck.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    try (PreparedStatement stUpdate = connection.prepareStatement(updateSql)) {
                        stUpdate.setInt(1, reply.getAdmin_id());
                        stUpdate.setString(2, reply.getReply_text());
                        stUpdate.setInt(3, reply.getFeedback_id());
                        stUpdate.executeUpdate();
                    }
                } else {
                    try (PreparedStatement stInsert = connection.prepareStatement(insertSql)) {
                        stInsert.setInt(1, reply.getFeedback_id());
                        stInsert.setInt(2, reply.getAdmin_id());
                        stInsert.setString(3, reply.getReply_text());
                        stInsert.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // Helper method gom cụm để tái sử dụng code đọc dữ liệu
    private Feedback mapResultSetToFeedback(ResultSet rs) throws SQLException {
        Feedback fb = new Feedback();
        fb.setFeedback_id(rs.getInt("feedback_id"));
        fb.setProduct_id(rs.getInt("product_id"));
        fb.setUser_id(rs.getInt("user_id"));
        fb.setRating(rs.getInt("rating"));
        fb.setComment(rs.getString("comment"));
        fb.setPurchased(rs.getBoolean("is_purchased"));
        fb.setEdit_count(rs.getInt("edit_count"));
        fb.setLikes(rs.getInt("likes"));
        fb.setDislikes(rs.getInt("dislikes"));
        fb.setStatus_fb(String.valueOf(rs.getInt("status_fb")));
        fb.setCreated_at(rs.getTimestamp("created_at"));
        fb.setUpdated_at(rs.getTimestamp("updated_at"));
        fb.setFullname(rs.getString("fullname"));

        try { fb.setReply_text(rs.getString("reply_text")); } catch (Exception e) {}
        try { fb.setUserReaction(rs.getInt("user_reaction")); } catch (Exception e) {}

        try {
            String predLabel = rs.getString("predicted_label");
            if (predLabel != null) {
                FeedbackAnalysis fa = new FeedbackAnalysis();
                fa.setFeedbackId(fb.getFeedback_id());
                fa.setPredictedLabel(predLabel);
                fa.setFinalLabel(rs.getString("final_label"));
                Object marginObj = rs.getObject("decision_margin");
                fa.setDecisionMargin(marginObj != null ? ((Number) marginObj).doubleValue() : null);
                fa.setNeedsAttention(rs.getBoolean("needs_attention"));
                fa.setModelVersion(rs.getString("model_version"));
                fa.setAnalyzedAt(rs.getTimestamp("analyzed_at"));
                try {
                    String source = rs.getString("inference_source");
                    if (source != null && !source.isEmpty()) {
                        fa.setInferenceSource(source);
                    }
                } catch (Exception ignored) {}
                fb.setAnalysis(fa);
            }
        } catch (Exception ignored) {}

        return fb;
    }

    /**
     * Thống kê cảm xúc của sản phẩm (SVM Sentiment)
     */
    public Map<String, Integer> getSentimentStatistics(int productId) {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("POSITIVE", 0);
        stats.put("NEGATIVE", 0);
        stats.put("NEUTRAL", 0);

        String sql = "SELECT COALESCE(fa.final_label, fa.predicted_label) AS label, COUNT(*) AS cnt "
                + "FROM Feedback f "
                + "JOIN FeedbackAnalysis fa ON f.feedback_id = fa.feedback_id "
                + "WHERE f.product_id = ? AND f.status_fb = ? "
                + "GROUP BY COALESCE(fa.final_label, fa.predicted_label)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, productId);
            st.setInt(2, STATUS_SHOW);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    String label = rs.getString("label");
                    if (label != null && stats.containsKey(label)) {
                        stats.put(label, rs.getInt("cnt"));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return stats;
    }
}