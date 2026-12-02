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
 * Sentiment route: Python API V2 is primary when enabled; Java V2/V1 is the
 * in-process fallback. Only the approved V2 model version is accepted from API.
 */
public final class FeedbackSentimentCoordinator {
    private static final Logger LOGGER = Logger.getLogger(FeedbackSentimentCoordinator.class.getName());

    private FeedbackSentimentCoordinator() { }

    private record RoutedPrediction(SentimentPrediction prediction, String inferenceSource) { }

    public static boolean analyzeAndStore(int feedbackId, String comment) {
        try {
            Optional<RoutedPrediction> routed = predict(comment);
            if (routed.isEmpty()) return false;

            RoutedPrediction selected = routed.get();
            SentimentPrediction result = selected.prediction();
            FeedbackAnalysis analysis = new FeedbackAnalysis();
            analysis.setFeedbackId(feedbackId);
            analysis.setPredictedLabel(result.getLabel());
            analysis.setDecisionMargin(result.getDecisionMargin());
            analysis.setModelVersion(result.getModelVersion());
            analysis.setInferenceSource(selected.inferenceSource());
            analysis.setNeedsAttention("NEGATIVE".equals(result.getLabel()));
            try (FeedbackAnalysisDAO dao = new FeedbackAnalysisDAO()) {
                return dao.savePrediction(analysis);
            }
        } catch (RuntimeException ex) {
            LOGGER.log(Level.WARNING,
                    "Không thể phân tích feedback #{0}; feedback gốc vẫn được giữ nguyên.", feedbackId);
            return false;
        }
    }

    private static Optional<RoutedPrediction> predict(String comment) {
        MlServiceClient api = MlServiceClient.getInstance();
        if (api.isPrimaryModeEnabled()) {
            Optional<MlServiceClient.SentimentApiResult> apiResult = api.classifyReview(comment);
            if (apiResult.isPresent()) {
                MlServiceClient.SentimentApiResult value = apiResult.get();
                if (MlServiceClient.SENTIMENT_V2_VERSION.equals(value.modelVersion())) {
                    return Optional.of(new RoutedPrediction(
                            new SentimentPrediction(value.label(), value.decisionMargin(), value.modelVersion()),
                            "PYTHON_API"));
                }
            }
            LOGGER.warning("Python Sentiment V2 unavailable or invalid; falling back to Java SentimentService.");
        }

        Optional<SentimentPrediction> local = SentimentService.getInstance().predict(comment);
        return local.map(prediction -> new RoutedPrediction(prediction, "IN_JVM"));
    }

    public static int reanalyzeAll(List<Feedback> feedbacks) {
        int successCount = 0;
        for (Feedback feedback : feedbacks) {
            if (analyzeAndStore(feedback.getFeedback_id(), feedback.getComment())) successCount++;
        }
        return successCount;
    }
}
