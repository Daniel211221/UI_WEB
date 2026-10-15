package model;

import java.sql.Timestamp;

public class BehaviorPredictionRecord {
    private final long predictionId;
    private final String predictedLabel;
    private final String modelVersion;
    private final String featureSnapshot;
    private final Timestamp predictedAt;

    public BehaviorPredictionRecord(long predictionId,
                                    String predictedLabel,
                                    String modelVersion,
                                    String featureSnapshot,
                                    Timestamp predictedAt) {
        this.predictionId = predictionId;
        this.predictedLabel = predictedLabel;
        this.modelVersion = modelVersion;
        this.featureSnapshot = featureSnapshot;
        this.predictedAt = predictedAt;
    }

    public long getPredictionId() { return predictionId; }
    public String getPredictedLabel() { return predictedLabel; }
    public String getModelVersion() { return modelVersion; }
    public String getFeatureSnapshot() { return featureSnapshot; }
    public Timestamp getPredictedAt() { return predictedAt; }
}
