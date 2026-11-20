package model;

import java.io.Serializable;

/**
 * Đại diện cho điểm nổi bật khía cạnh (Aspect Highlights) của sản phẩm (NV3.9 theo Q2):
 * Trích xuất từ khóa khía cạnh kết hợp với nhãn phân loại cảm xúc SVM của từng câu đánh giá.
 */
public class AspectHighlight implements Serializable {
    private String aspectName;
    private int positiveCount;
    private int negativeCount;

    public AspectHighlight() {
    }

    public AspectHighlight(String aspectName, int positiveCount, int negativeCount) {
        this.aspectName = aspectName;
        this.positiveCount = positiveCount;
        this.negativeCount = negativeCount;
    }

    public String getAspectName() {
        return aspectName;
    }

    public void setAspectName(String aspectName) {
        this.aspectName = aspectName;
    }

    public int getPositiveCount() {
        return positiveCount;
    }

    public void setPositiveCount(int positiveCount) {
        this.positiveCount = positiveCount;
    }

    public int getNegativeCount() {
        return negativeCount;
    }

    public void setNegativeCount(int negativeCount) {
        this.negativeCount = negativeCount;
    }

    public int getTotalMentions() {
        return positiveCount + negativeCount;
    }
}
