package service;

/** Shared session-boundary rule for the Behavior SVM K5 runtime. */
public final class BehaviorSessionPolicy {
    public static final long INACTIVITY_TIMEOUT_MILLIS = 30L * 60L * 1000L;

    private BehaviorSessionPolicy() { }

    /** A new session begins only when the inactivity gap is strictly greater than 30 minutes. */
    public static boolean startsNewSession(long previousEventMillis, long currentEventMillis) {
        if (currentEventMillis < previousEventMillis) {
            throw new IllegalArgumentException("current event time must not precede previous event time");
        }
        return currentEventMillis - previousEventMillis > INACTIVITY_TIMEOUT_MILLIS;
    }
}
