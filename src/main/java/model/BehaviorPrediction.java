package model;

import java.util.Arrays;

/**
 * Kết quả dự đoán hành vi. voteMargin chỉ là độ chênh số phiếu one-vs-one,
 * không phải xác suất.
 */
public class BehaviorPrediction {
    private final String label;
    private final int[] votes;
    private final double[] pairwiseDecisionValues;
    private final String modelVersion;
    private String inferenceSource = "IN_JVM";

    public BehaviorPrediction(String label,
                              int[] votes,
                              double[] pairwiseDecisionValues,
                              String modelVersion) {
        this(label, votes, pairwiseDecisionValues, modelVersion, "IN_JVM");
    }

    public BehaviorPrediction(String label,
                              int[] votes,
                              double[] pairwiseDecisionValues,
                              String modelVersion,
                              String inferenceSource) {
        this.label = label;
        this.votes = votes == null ? new int[0] : Arrays.copyOf(votes, votes.length);
        this.pairwiseDecisionValues = pairwiseDecisionValues == null
                ? new double[0]
                : Arrays.copyOf(pairwiseDecisionValues, pairwiseDecisionValues.length);
        this.modelVersion = modelVersion;
        this.inferenceSource = inferenceSource != null ? inferenceSource : "IN_JVM";
    }

    public String getInferenceSource() {
        return inferenceSource != null ? inferenceSource : "IN_JVM";
    }

    public void setInferenceSource(String inferenceSource) {
        this.inferenceSource = inferenceSource;
    }

    public String getLabel() {
        return label;
    }

    public int[] getVotes() {
        return Arrays.copyOf(votes, votes.length);
    }

    public double[] getPairwiseDecisionValues() {
        return Arrays.copyOf(pairwiseDecisionValues, pairwiseDecisionValues.length);
    }

    public String getModelVersion() {
        return modelVersion;
    }

    public int getVoteMargin() {
        if (votes.length < 2) {
            return votes.length == 1 ? votes[0] : 0;
        }
        int best = Integer.MIN_VALUE;
        int second = Integer.MIN_VALUE;
        for (int vote : votes) {
            if (vote > best) {
                second = best;
                best = vote;
            } else if (vote > second) {
                second = vote;
            }
        }
        return best - second;
    }
}
