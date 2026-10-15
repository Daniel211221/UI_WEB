package service;

import com.google.gson.annotations.SerializedName;

import java.util.List;

/**
 * Cấu trúc RBF SVM được xuất từ Python/scikit-learn.
 * Model này chứa cả StandardScaler và các tham số LIBSVM cần cho suy luận Java.
 */
final class BehaviorSvmModel {
    @SerializedName("model_version")
    private String modelVersion;

    @SerializedName("feature_order")
    private List<String> featureOrder;

    private List<String> classes;
    @SerializedName("C")
    private double c;
    private double gamma;

    @SerializedName("scaler_mean")
    private double[] scalerMean;

    @SerializedName("scaler_scale")
    private double[] scalerScale;

    @SerializedName("support_vectors")
    private double[][] supportVectors;

    @SerializedName("dual_coef")
    private double[][] dualCoef;

    private double[] intercept;

    @SerializedName("n_support")
    private int[] nSupport;

    String getModelVersion() {
        return modelVersion;
    }

    List<String> getFeatureOrder() {
        return featureOrder;
    }

    List<String> getClasses() {
        return classes;
    }

    double getC() {
        return c;
    }

    double getGamma() {
        return gamma;
    }

    double[] getScalerMean() {
        return scalerMean;
    }

    double[] getScalerScale() {
        return scalerScale;
    }

    double[][] getSupportVectors() {
        return supportVectors;
    }

    double[][] getDualCoef() {
        return dualCoef;
    }

    double[] getIntercept() {
        return intercept;
    }

    int[] getNSupport() {
        return nSupport;
    }

    void validate() {
        if (modelVersion == null || modelVersion.isBlank()) {
            throw new IllegalStateException("Behavior SVM không có model_version");
        }
        if (featureOrder == null || featureOrder.isEmpty()) {
            throw new IllegalStateException("Behavior SVM không có feature_order");
        }
        if (classes == null || classes.size() < 2) {
            throw new IllegalStateException("Behavior SVM không có danh sách class hợp lệ");
        }
        if (!(gamma > 0.0) || !Double.isFinite(gamma)) {
            throw new IllegalStateException("Behavior SVM có gamma không hợp lệ");
        }
        if (scalerMean == null || scalerScale == null
                || scalerMean.length != featureOrder.size()
                || scalerScale.length != featureOrder.size()) {
            throw new IllegalStateException("StandardScaler không khớp số lượng feature");
        }
        for (double scale : scalerScale) {
            if (!(scale > 0.0) || !Double.isFinite(scale)) {
                throw new IllegalStateException("StandardScaler chứa scale không hợp lệ");
            }
        }
        if (nSupport == null || nSupport.length != classes.size()) {
            throw new IllegalStateException("n_support không khớp số class");
        }
        int totalSupport = 0;
        for (int count : nSupport) {
            if (count < 0) {
                throw new IllegalStateException("n_support chứa giá trị âm");
            }
            totalSupport += count;
        }
        if (supportVectors == null || supportVectors.length != totalSupport) {
            throw new IllegalStateException("Số support vector không khớp n_support");
        }
        for (double[] vector : supportVectors) {
            if (vector == null || vector.length != featureOrder.size()) {
                throw new IllegalStateException("Support vector không khớp feature_order");
            }
        }
        if (dualCoef == null || dualCoef.length != classes.size() - 1) {
            throw new IllegalStateException("dual_coef không đúng số hàng LIBSVM");
        }
        for (double[] row : dualCoef) {
            if (row == null || row.length != totalSupport) {
                throw new IllegalStateException("dual_coef không khớp số support vector");
            }
        }
        int pairCount = classes.size() * (classes.size() - 1) / 2;
        if (intercept == null || intercept.length != pairCount) {
            throw new IllegalStateException("intercept không đúng số bộ phân loại one-vs-one");
        }
    }
}
