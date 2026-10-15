package model;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class BehaviorFeaturesTest {
    @Test
    void noCartUsesZeroSentinelLikeTrainingData() {
        BehaviorFeatures features = new BehaviorFeatures(
                12.0, 2, 2, 0, 2,
                -1.0, 12.0, 12.0,
                0, 0, 2, 0, 0,
                0, -1.0, 0.0, 0
        );

        double[] vector = features.toArray();
        assertEquals(0.0, features.getTimeToFirstCartSec(), 1e-12);
        assertEquals(0.0, features.getTimeSinceFirstCartSec(), 1e-12);
        assertEquals(0.0, vector[7], 1e-12);
        assertEquals(0.0, vector[9], 1e-12);
        assertEquals(0.0, vector[20], 1e-12);
        assertEquals(0.0, vector[21], 1e-12);
    }
}
