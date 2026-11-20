package model;

import java.sql.Timestamp;

/**
 * Kết quả phân tích cảm xúc gắn với một Feedback.
 * finalLabel là nhãn do quản trị viên sửa và được ưu tiên hơn nhãn SVM.
 */
public class FeedbackAnalysis {
    private int feedbackId;
    private String predictedLabel;
    private Double decisionMargin;
    private String finalLabel;
    private String modelVersion;
    private Timestamp analyzedAt;
    private boolean needsAttention;
    private String inferenceSource = "IN_JVM";

    public String getInferenceSource() {
        return inferenceSource != null ? inferenceSource : "IN_JVM";
    }

    public void setInferenceSource(String inferenceSource) {
        this.inferenceSource = inferenceSource;
    }

    public int getFeedbackId() {
        return feedbackId;
    }

    public void setFeedbackId(int feedbackId) {
        this.feedbackId = feedbackId;
    }

    public String getPredictedLabel() {
        return predictedLabel;
    }

    public void setPredictedLabel(String predictedLabel) {
        this.predictedLabel = predictedLabel;
    }

    public Double getDecisionMargin() {
        return decisionMargin;
    }

    public void setDecisionMargin(Double decisionMargin) {
        this.decisionMargin = decisionMargin;
    }

    public String getFinalLabel() {
        return finalLabel;
    }

    public void setFinalLabel(String finalLabel) {
        this.finalLabel = finalLabel;
    }

    public String getModelVersion() {
        return modelVersion;
    }

    public void setModelVersion(String modelVersion) {
        this.modelVersion = modelVersion;
    }

    public Timestamp getAnalyzedAt() {
        return analyzedAt;
    }

    public void setAnalyzedAt(Timestamp analyzedAt) {
        this.analyzedAt = analyzedAt;
    }

    public boolean isNeedsAttention() {
        return needsAttention;
    }

    public void setNeedsAttention(boolean needsAttention) {
        this.needsAttention = needsAttention;
    }

    public String getEffectiveLabel() {
        return finalLabel == null || finalLabel.isBlank() ? predictedLabel : finalLabel;
    }

    public boolean isOverridden() {
        return finalLabel != null && !finalLabel.isBlank();
    }

    public String getVietnameseLabel() {
        String label = getEffectiveLabel();
        if ("POSITIVE".equals(label)) {
            return "Tích cực";
        }
        if ("NEUTRAL".equals(label)) {
            return "Trung tính";
        }
        if ("NEGATIVE".equals(label)) {
            return "Tiêu cực";
        }
        return "Chưa phân tích";
    }
}
