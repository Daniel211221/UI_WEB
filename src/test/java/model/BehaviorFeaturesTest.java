package model;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class BehaviorFeaturesTest {
    @Test
    void baseFeatureExpansionKeepsTheExpectedPositionsAndColdStartRates() {
        long startMs = 1_440_000_000_000L;
        VisitorHistoryFeatures history = VisitorHistoryFeatures.empty(startMs);
        BehaviorFeatures features = new BehaviorFeatures(
                12.0, 2, 2, 0, 2,
                -1.0, 12.0, 12.0,
                0, 0, 2, 0, 0,
                0, -1.0, 0.0, 0,
                history
        );

        double[] vector = features.toArray();
        assertEquals(59, vector.length);
        assertEquals(0.0, features.getTimeToFirstCartSec(), 1e-12);
        assertEquals(0.0, features.getTimeSinceFirstCartSec(), 1e-12);
        assertEquals(0.0, vector[7], 1e-12);
        assertEquals(0.0, vector[9], 1e-12);
        assertEquals(0.0, vector[20], 1e-12);
        assertEquals(0.0, vector[21], 1e-12);
        assertEquals(0.0, vector[27], 1e-12); // hist_sessions
        assertEquals(1.0 / 3.0, vector[45], 1e-12); // cold-start purchase rate
        assertEquals(0.5, vector[48], 1e-12); // cold-start cart-to-buy rate
    }


    @Test
    void sourceRevisionIsPersistenceMetadataAndDoesNotChangeThe59FeatureVector() {
        long startMs = 1_700_000_000_000L;
        VisitorHistoryFeatures history = VisitorHistoryFeatures.empty(startMs);
        BehaviorFeatures base = new BehaviorFeatures(
                12.0, 2, 2, 0, 2, -1.0, 12.0, 12.0,
                0, 0, 2, 0, 0, 0, -1.0, 0.0, 0, history, 1L);
        BehaviorFeatures laterRevision = new BehaviorFeatures(
                12.0, 2, 2, 0, 2, -1.0, 12.0, 12.0,
                0, 0, 2, 0, 0, 0, -1.0, 0.0, 0, history, 9L);
        assertEquals(1L, base.getSourceRevision());
        assertEquals(9L, laterRevision.getSourceRevision());
        org.junit.jupiter.api.Assertions.assertArrayEquals(base.toArray(), laterRevision.toArray(), 0.0);
    }

    @Test
    void visitorHistoryUsesOnlyPriorSessionsAndMatchesTrainingFormulas() {
        long currentStart = 1_700_000_000_000L;
        List<VisitorHistoryFeatures.PriorSession> prior = List.of(
                new VisitorHistoryFeatures.PriorSession(
                        currentStart - 10_000_000L, currentStart - 9_000_000L,
                        3, 2, 1, 0, 1, 0, 1.0),
                new VisitorHistoryFeatures.PriorSession(
                        currentStart - 5_000_000L, currentStart - 4_000_000L,
                        4, 3, 0, 1, 0, 1, 1.0)
        );
        double[] values = VisitorHistoryFeatures.fromPriorSessions(prior, currentStart).toArray();

        assertEquals(2.0, values[0], 1e-12); // hist_sessions
        assertEquals(7.0, values[1], 1e-12); // hist_event_count
        assertEquals(5.0, values[2], 1e-12); // hist_view_count
        assertEquals(1.0, values[3], 1e-12); // hist_cart_count
        assertEquals(1.0, values[4], 1e-12); // hist_buy_count
        assertEquals(1.0, values[5], 1e-12); // number of sessions with cart
        assertEquals(1.0, values[6], 1e-12); // number of sessions with purchase
        assertEquals(0.0, values[7], 1e-12); // browse-only sessions
        assertEquals(1.0, values[8], 1e-12); // cart-only sessions
        assertEquals(2.0, values[9], 1e-12); // summed session duration
        assertEquals(4.0, values[10], 1e-12); // previous event count
        assertEquals(3.0, values[11], 1e-12); // previous view count
        assertEquals(0.0, values[12], 1e-12); // previous cart count
        assertEquals(1.0, values[13], 1e-12); // previous buy count
        assertEquals(1.0, values[14], 1e-12); // previous duration
        assertEquals(0.0, values[15], 1e-12); // previous has cart
        assertEquals(1.0, values[16], 1e-12); // previous has buy
        assertEquals(4_000_000.0 / 3_600_000.0, values[17], 1e-12);
        assertEquals(2.0 / 5.0, values[18], 1e-12);
        assertEquals(2.0 / 5.0, values[19], 1e-12);
        assertEquals(1.0 / 5.0, values[20], 1e-12);
        assertEquals(2.0 / 3.0, values[21], 1e-12);
        assertEquals(2.0 / 27.0, values[22], 1e-12);
        assertEquals(2.0 / 27.0, values[23], 1e-12);
        assertEquals(6.0 / 27.0, values[24], 1e-12);
        assertEquals(1.0, values[25], 1e-12);
        assertEquals(0.0, values[26], 1e-12);
    }
}
