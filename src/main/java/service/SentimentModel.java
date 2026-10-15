package service;

import java.util.List;
import java.util.Map;

/**
 * Cấu trúc model được xuất bởi ml/train_sentiment_svm.py.
 */
class SentimentModel {
    private String version;
    private List<String> classes;
    private Map<String, Integer> vocabulary;
    private double[] idf;
    private double[][] weights;
    private double[] intercept;

    String getVersion() {
        return version;
    }

    List<String> getClasses() {
        return classes;
    }

    Map<String, Integer> getVocabulary() {
        return vocabulary;
    }

    double[] getIdf() {
        return idf;
    }

    double[][] getWeights() {
        return weights;
    }

    double[] getIntercept() {
        return intercept;
    }

    void validate() {
        if (version == null || version.isBlank()) {
            throw new IllegalStateException("Model không có version");
        }
        if (classes == null || classes.size() < 2) {
            throw new IllegalStateException("Danh sách lớp của model không hợp lệ");
        }
        if (vocabulary == null || vocabulary.isEmpty() || idf == null || idf.length == 0) {
            throw new IllegalStateException("Từ điển TF-IDF của model không hợp lệ");
        }
        if (weights == null || weights.length != classes.size()
                || intercept == null || intercept.length != classes.size()) {
            throw new IllegalStateException("Trọng số SVM không đúng số lớp");
        }
        for (double[] row : weights) {
            if (row == null || row.length != idf.length) {
                throw new IllegalStateException("Trọng số SVM không khớp từ điển TF-IDF");
            }
        }
    }
}
