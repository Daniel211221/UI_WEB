package service;

import dal.BehaviorPredictionDAO;
import jakarta.servlet.http.HttpSession;
import java.util.HashSet;
import java.util.Set;

/**
 * Legacy HttpSession-based personalization helper retained for compatibility.
 * It is not wired into the K5 visitor-session runtime; do not use it for K5 identity.
 */
@Deprecated(forRemoval = false)
public final class BehaviorPersonalizationService {
    private static final String SESSION_KEY_ATTRIBUTE = "behaviorSessionKey";
    private static final String SESSION_LAST_ACTIVITY_ATTRIBUTE = "behaviorSessionLastActivityEpochMs";
    private static final long SESSION_TIMEOUT_MS = 30L * 60L * 1000L;
    private static final String PERSONALIZATION_SESSION_KEY_ATTRIBUTE =
            "behaviorPersonalizationSessionKey";
    private static final String PERSONALIZATION_SHOWN_LABELS_ATTRIBUTE =
            "behaviorPersonalizationShownLabels";

    private BehaviorPersonalizationService() {
    }

    /**
     * Returns the newest valid Behavior label only if that label has not yet been
     * shown during the CURRENT behavior session.
     *
     * Example:
     * BROWSING -> shown once
     * BROWSING -> not shown again
     * CART_NO_PURCHASE -> shown once when the model changes label
     *
     * When a new 30-minute behavior session starts, the shown-label set is reset.
     */
    public static String resolveLatestUnshownLabelAndMarkShown(HttpSession session) {
        if (session == null) {
            return null;
        }

        Object keyObject = session.getAttribute(SESSION_KEY_ATTRIBUTE);
        if (!(keyObject instanceof String sessionKey) || sessionKey.isBlank()) {
            return null;
        }

        Object lastActivityObject = session.getAttribute(SESSION_LAST_ACTIVITY_ATTRIBUTE);
        if (lastActivityObject instanceof Number lastActivity) {
            long idleMs = System.currentTimeMillis() - lastActivity.longValue();
            if (idleMs > SESSION_TIMEOUT_MS) {
                return null;
            }
        }

        String label;
        try (BehaviorPredictionDAO dao = new BehaviorPredictionDAO()) {
            label = dao.findLatestLabelBySessionKey(sessionKey);
        }
        if (!isSupportedLabel(label)) {
            return null;
        }

        synchronized (session) {
            String rememberedSessionKey =
                    (String) session.getAttribute(PERSONALIZATION_SESSION_KEY_ATTRIBUTE);

            @SuppressWarnings("unchecked")
            Set<String> shownLabels =
                    (Set<String>) session.getAttribute(PERSONALIZATION_SHOWN_LABELS_ATTRIBUTE);

            // New behavior session => allow labels to be shown again.
            if (!sessionKey.equals(rememberedSessionKey) || shownLabels == null) {
                shownLabels = new HashSet<>();
                session.setAttribute(PERSONALIZATION_SESSION_KEY_ATTRIBUTE, sessionKey);
                session.setAttribute(PERSONALIZATION_SHOWN_LABELS_ATTRIBUTE, shownLabels);
            }

            if (shownLabels.contains(label)) {
                return null;
            }

            shownLabels.add(label);
            return label;
        }
    }

    private static boolean isSupportedLabel(String label) {
        return "BROWSING".equals(label)
                || "CART_NO_PURCHASE".equals(label)
                || "PURCHASE".equals(label);
    }
}
