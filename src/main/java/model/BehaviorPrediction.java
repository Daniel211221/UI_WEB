package model;

import java.util.Arrays;

/** Result of the multiclass Behavior SVM model. */
public class BehaviorPrediction {
    private final String label;
    private final double[] probabilities;
    private final String modelVersion;

    public BehaviorPrediction(String label, double[] probabilities, String modelVersion) {
        this.label = label;
        this.probabilities = probabilities == null ? new double[0] : Arrays.copyOf(probabilities, probabilities.length);
        this.modelVersion = modelVersion;
    }

    public String getLabel() {
        return label;
    }

    /** Pairwise-Platt/Wu-Lin-Weng probabilities; not calibrated to natural website prevalence. */
    public double[] getProbabilities() {
        return Arrays.copyOf(probabilities, probabilities.length);
    }

    public double getProbability(int classIndex) {
        return classIndex < 0 || classIndex >= probabilities.length ? Double.NaN : probabilities[classIndex];
    }

    public String getModelVersion() {
        return modelVersion;
    }
}
