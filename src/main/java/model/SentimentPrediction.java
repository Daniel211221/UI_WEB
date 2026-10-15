package model;

/**
 * Kết quả suy luận của mô hình SVM cho một nội dung feedback.
 * decisionMargin là khoảng cách giữa điểm số cao nhất và cao nhì,
 * không phải xác suất phần trăm.
 */
public class SentimentPrediction {
    private final String label;
    private final double decisionMargin;
    private final String modelVersion;

    public SentimentPrediction(String label, double decisionMargin, String modelVersion) {
        this.label = label;
        this.decisionMargin = decisionMargin;
        this.modelVersion = modelVersion;
    }

    public String getLabel() {
        return label;
    }

    public double getDecisionMargin() {
        return decisionMargin;
    }

    public String getModelVersion() {
        return modelVersion;
    }
}
