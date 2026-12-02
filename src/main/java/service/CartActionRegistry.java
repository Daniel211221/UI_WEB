package service;

import java.io.Serial;
import java.io.Serializable;
import java.time.Duration;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Per-HttpSession idempotency ledger for cart mutations in the project's single-Tomcat
 * deployment. It records the action fingerprint and the exact telemetry payload so an
 * AJAX/navigation retry does not mutate the cart twice and can replay the same event.
 * A multi-node deployment must replace this with a shared SQL ledger.
 */
public final class CartActionRegistry implements Serializable {
    @Serial private static final long serialVersionUID = 2L;
    private static final int MAX_ENTRIES = 1024;
    private static final long MAX_AGE_MILLIS = Duration.ofHours(24).toMillis();

    public enum Status { NEW_ACTION, ALREADY_COMPLETED, KEY_REUSED_FOR_DIFFERENT_PRODUCT }

    public record ActionSnapshot(Status status, String eventType, int eventQuantity, String eventData)
            implements Serializable {
        @Serial private static final long serialVersionUID = 1L;
    }

    private record Entry(String fingerprint, long completedAtMillis,
                         String eventType, int eventQuantity, String eventData) implements Serializable {
        @Serial private static final long serialVersionUID = 1L;
    }

    private final LinkedHashMap<String, Entry> completedActions = new LinkedHashMap<>(128, 0.75f, true);

    public synchronized Status inspect(String actionId, int productId) {
        return inspectAction(actionId, "PRODUCT:" + productId).status();
    }

    public synchronized void markCompleted(String actionId, int productId) {
        markCompleted(actionId, "PRODUCT:" + productId, null, 0, null);
    }

    public synchronized ActionSnapshot inspectAction(String actionId, String fingerprint) {
        purgeExpired();
        Entry entry = completedActions.get(actionId);
        if (entry == null) return new ActionSnapshot(Status.NEW_ACTION, null, 0, null);
        if (!entry.fingerprint().equals(fingerprint)) {
            return new ActionSnapshot(Status.KEY_REUSED_FOR_DIFFERENT_PRODUCT,
                    entry.eventType(), entry.eventQuantity(), entry.eventData());
        }
        return new ActionSnapshot(Status.ALREADY_COMPLETED,
                entry.eventType(), entry.eventQuantity(), entry.eventData());
    }

    public synchronized void markCompleted(String actionId, String fingerprint,
                                           String eventType, int eventQuantity, String eventData) {
        purgeExpired();
        completedActions.put(actionId, new Entry(fingerprint, System.currentTimeMillis(),
                eventType, Math.max(0, eventQuantity), eventData));
        while (completedActions.size() > MAX_ENTRIES) {
            Iterator<Map.Entry<String, Entry>> iterator = completedActions.entrySet().iterator();
            if (!iterator.hasNext()) break;
            iterator.next();
            iterator.remove();
        }
    }

    private void purgeExpired() {
        long cutoff = System.currentTimeMillis() - MAX_AGE_MILLIS;
        Iterator<Map.Entry<String, Entry>> iterator = completedActions.entrySet().iterator();
        while (iterator.hasNext()) {
            if (iterator.next().getValue().completedAtMillis() < cutoff) iterator.remove();
        }
    }
}
