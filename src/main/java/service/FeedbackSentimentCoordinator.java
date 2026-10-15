package service;

import dal.FeedbackAnalysisDAO;
import java.util.List;
import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Feedback;
import model.FeedbackAnalysis;
import model.SentimentPrediction;

/**
 * Điều phối suy luận và lưu kết quả. Mọi lỗi AI đều được cô lập để không làm
 * thất bại thao tác thêm/sửa feedback vốn có của website.
 */
public final class FeedbackSentimentCoordinator {
    private static final Logger LOGGER = Logger.getLogger(FeedbackSentimentCoordinator.class.getName());

    private FeedbackSentimentCoordinator() {
    }

    public static boolean analyzeAndStore(int feedbackId, String comment) {
        try {
            Optional<SentimentPrediction> prediction = SentimentService.getInstance().predict(comment);
            if (prediction.isEmpty()) {
                return false;
            }

            SentimentPrediction result = prediction.get();
            FeedbackAnalysis analysis = new FeedbackAnalysis();
            analysis.setFeedbackId(feedbackId);
            analysis.setPredictedLabel(result.getLabel());
            analysis.setDecisionMargin(result.getDecisionMargin());
            analysis.setModelVersion(result.getModelVersion());
            analysis.setNeedsAttention("NEGATIVE".equals(result.getLabel()));

            return new FeedbackAnalysisDAO().savePrediction(analysis);
        } catch (RuntimeException ex) {
            LOGGER.log(Level.WARNING,
                    "Không thể phân tích feedback #{0}; feedback gốc vẫn được giữ nguyên.", feedbackId);
            return false;
        }
    }

    public static int reanalyzeAll(List<Feedback> feedbacks) {
        int successCount = 0;
        for (Feedback feedback : feedbacks) {
            if (analyzeAndStore(feedback.getFeedback_id(), feedback.getComment())) {
                successCount++;
            }
        }
        return successCount;
    }
}
