package service;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class BehaviorSessionPolicyTest {
    private static final long BASE = 1_000_000L;

    @Test
    void gapBelowThirtyMinutesKeepsSameSession() {
        assertFalse(BehaviorSessionPolicy.startsNewSession(BASE, BASE + 30L * 60L * 1000L - 1L));
    }

    @Test
    void gapExactlyThirtyMinutesKeepsSameSession() {
        assertFalse(BehaviorSessionPolicy.startsNewSession(BASE, BASE + 30L * 60L * 1000L));
    }

    @Test
    void gapGreaterThanThirtyMinutesStartsNewSession() {
        assertTrue(BehaviorSessionPolicy.startsNewSession(BASE, BASE + 30L * 60L * 1000L + 1L));
    }

    @Test
    void decreasingTimeIsRejected() {
        assertThrows(IllegalArgumentException.class,
                () -> BehaviorSessionPolicy.startsNewSession(BASE + 1L, BASE));
    }
}
