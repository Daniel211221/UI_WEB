package service;

import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** Schema compatible with the website V1 and the Binary Word TF-IDF V2 artifact. */
class SentimentModel {
    private String version;
    private String featureMode;             // null for original V1
    private List<String> classes;
    private Map<String, Integer> vocabulary;
    private double[] idf;
    private double[][] weights;
    private double[] intercept;
    private double[] decisionOffsets;       // optional; null for current active artifacts
    private Integer wordNgramMax;           // absent in V1; default 2
    private Boolean binaryTf;               // absent in V1; default false
    private transient boolean characterFeatures; // derived once during validate()

    String getVersion() { return version; }
    String getFeatureMode() { return featureMode; }
    List<String> getClasses() { return classes; }
    Map<String, Integer> getVocabulary() { return vocabulary; }
    double[] getIdf() { return idf; }
    double[][] getWeights() { return weights; }
    double[] getIntercept() { return intercept; }
    double[] getDecisionOffsets() { return decisionOffsets; }
    int getWordNgramMax() { return wordNgramMax == null ? 2 : wordNgramMax; }
    boolean isBinaryTf() { return Boolean.TRUE.equals(binaryTf); }

    boolean isV2FeatureMode() {
        return "word_char_accentfold_v2".equals(featureMode);
    }

    boolean hasCharacterFeatures() { return characterFeatures; }

    void validate() {
        if (version == null || version.isBlank()) {
            throw new IllegalStateException("Model không có version");
        }
        if (featureMode != null && !isV2FeatureMode()) {
            throw new IllegalStateException("featureMode không được hỗ trợ: " + featureMode);
        }
        if (classes == null || classes.size() != 3
                || !classes.contains("NEGATIVE") || !classes.contains("NEUTRAL") || !classes.contains("POSITIVE")) {
            throw new IllegalStateException("Danh sách lớp của model không hợp lệ");
        }
        if (vocabulary == null || vocabulary.isEmpty() || idf == null || idf.length == 0
                || vocabulary.size() != idf.length) {
            throw new IllegalStateException("Vocabulary và IDF không hợp lệ hoặc không cùng kích thước");
        }
        if (isV2FeatureMode() && getWordNgramMax() != 2 && getWordNgramMax() != 3) {
            throw new IllegalStateException("wordNgramMax không được hỗ trợ: " + getWordNgramMax());
        }
        if (isBinaryTf() && (!isV2FeatureMode()
                || vocabulary.keySet().stream().anyMatch(key -> key == null || !key.startsWith("w:")))) {
            throw new IllegalStateException("binaryTf chỉ hỗ trợ artifact V2 word-only");
        }
        characterFeatures = false;
        if (isV2FeatureMode()) {
            for (String key : vocabulary.keySet()) {
                if (key == null || key.length() <= 2
                        || !(key.startsWith("w:") || key.startsWith("c:") || key.startsWith("f:"))) {
                    throw new IllegalStateException("Feature V2 thiếu namespace hoặc rỗng");
                }
                if (key.startsWith("c:") || key.startsWith("f:")) characterFeatures = true;
            }
        }

        Set<Integer> seen = new HashSet<>();
        for (Map.Entry<String, Integer> entry : vocabulary.entrySet()) {
            Integer index = entry.getValue();
            if (entry.getKey() == null || index == null || index < 0 || index >= idf.length || !seen.add(index)) {
                throw new IllegalStateException("Vocabulary chứa index không hợp lệ hoặc trùng");
            }
        }
        if (seen.size() != idf.length) {
            throw new IllegalStateException("Vocabulary thiếu index trong vùng IDF");
        }
        for (double value : idf) {
            if (!Double.isFinite(value) || value < 0.0) {
                throw new IllegalStateException("IDF chứa giá trị không hợp lệ");
            }
        }
        if (weights == null || weights.length != classes.size()
                || intercept == null || intercept.length != classes.size()) {
            throw new IllegalStateException("Trọng số SVM không đúng số lớp");
        }
        for (double[] row : weights) {
            if (row == null || row.length != idf.length) {
                throw new IllegalStateException("Trọng số SVM không khớp từ điển TF-IDF");
            }
            for (double value : row) {
                if (!Double.isFinite(value)) throw new IllegalStateException("Trọng số không hữu hạn");
            }
        }
        for (double value : intercept) {
            if (!Double.isFinite(value)) throw new IllegalStateException("Intercept không hữu hạn");
        }
        if (decisionOffsets != null) {
            if (decisionOffsets.length != classes.size()) {
                throw new IllegalStateException("Decision offsets không đúng số lớp");
            }
            for (double value : decisionOffsets) {
                if (!Double.isFinite(value)) throw new IllegalStateException("Decision offset không hữu hạn");
            }
        }
    }
}
