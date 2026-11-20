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
 * Điều phối suy luận và lưu kết quả cảm xúc đánh giá (Kế hoạch v2.0):
 * - Giữ luồng ĐỒNG BỘ với timeout ngắn để khách hàng thấy nhãn ngay sau khi gửi (NV3.3).
 * - Ghi rõ inference_source: 'PYTHON_API' khi gọi qua mạng, 'IN_JVM_FALLBACK' khi dùng in-JVM.
 * - Cô lập lỗi hoàn toàn để không ảnh hưởng nghiệp vụ website.
 */
public final class FeedbackSentimentCoordinator {
    private static final Logger LOGGER = Logger.getLogger(FeedbackSentimentCoordinator.class.getName());

    private FeedbackSentimentCoordinator() {
    }

    public static boolean analyzeAndStore(int feedbackId, String comment) {
        try {
            Optional<SentimentPrediction> prediction = Optional.empty();
            String source = "IN_JVM";

            // 1. Ưu tiên gọi dịch vụ Python ML Service qua cổng 8000 (đồng bộ, timeout ngắn)
            MlServiceClient client = MlServiceClient.getInstance();
            if (client.isEnabled() && !client.isCircuitOpen()) {
                try {
                    prediction = client.classifyReview(comment);
                    if (prediction.isPresent()) {
                        source = "PYTHON_API";
                    }
                } catch (Exception ex) {
                    LOGGER.log(Level.WARNING, "Lỗi khi gọi MlServiceClient classifyReview: {0}", ex.getMessage());
                }
            }

            // 2. Cơ chế Fallback in-JVM an toàn (Fail-Safe)
            if (prediction.isEmpty()) {
                prediction = SentimentService.getInstance().predict(comment);
                source = client.isEnabled() ? "IN_JVM_FALLBACK" : "IN_JVM";
            }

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
            analysis.setInferenceSource(source);

            return new FeedbackAnalysisDAO().savePrediction(analysis);
        } catch (RuntimeException ex) {
            LOGGER.log(Level.WARNING,
                    "Không thể phân tích feedback #{0}; feedback gốc vẫn được giữ nguyên an toàn.", feedbackId);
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
