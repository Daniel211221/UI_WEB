package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Complete 59-feature input contract for the Behavior SVM K5 model.
 * The first 27 values describe the current observable prefix; the final 32
 * values are strictly-prior visitor-history aggregates.
 */
public class BehaviorFeatures {
    private static final List<String> BASE_FEATURE_ORDER = List.of(
            "duration_sec",
            "event_count",
            "view_count",
            "addtocart_count",
            "unique_items",
            "unique_view_items",
            "unique_cart_items",
            "time_to_first_cart_sec",
            "views_after_first_cart",
            "time_since_first_cart_sec",
            "last_event_is_cart",
            "mean_gap_sec",
            "max_gap_sec",
            "weekend",
            "is_returning",
            "cart_event_ratio",
            "cart_repeat_count",
            "log1p_duration_sec",
            "log1p_mean_gap_sec",
            "log1p_max_gap_sec",
            "log1p_time_to_first_cart_sec",
            "log1p_time_since_first_cart_sec",
            "view_repeat_count",
            "item_repeat_count",
            "unique_item_ratio",
            "views_per_sec",
            "cart_position_ratio"
    );

    public static final List<String> FEATURE_ORDER;

    static {
        List<String> names = new ArrayList<>(BASE_FEATURE_ORDER);
        names.addAll(VisitorHistoryFeatures.FEATURE_ORDER);
        FEATURE_ORDER = List.copyOf(names);
    }

    private final double durationSec;
    private final double eventCount;
    private final double viewCount;
    private final double addToCartCount;
    private final double uniqueItems;
    private final double timeToFirstCartSec;
    private final double meanGapSec;
    private final double maxGapSec;
    private final double weekend;
    private final double returning;
    private final double uniqueViewItems;
    private final double uniqueCartItems;
    private final double viewsAfterFirstCart;
    private final double lastEventIsCart;
    private final double timeSinceFirstCartSec;
    private final double cartEventRatio;
    private final double cartRepeatCount;
    private final VisitorHistoryFeatures visitorHistory;
    private final long sourceRevision;

    public BehaviorFeatures(double durationSec, double eventCount, double viewCount,
                            double addToCartCount, double uniqueItems,
                            double timeToFirstCartSec, double meanGapSec, double maxGapSec,
                            double weekend, double returning, double uniqueViewItems,
                            double uniqueCartItems, double viewsAfterFirstCart,
                            double lastEventIsCart, double timeSinceFirstCartSec,
                            double cartEventRatio, double cartRepeatCount,
                            VisitorHistoryFeatures visitorHistory) {
        this(durationSec, eventCount, viewCount, addToCartCount, uniqueItems,
                timeToFirstCartSec, meanGapSec, maxGapSec, weekend, returning,
                uniqueViewItems, uniqueCartItems, viewsAfterFirstCart, lastEventIsCart,
                timeSinceFirstCartSec, cartEventRatio, cartRepeatCount, visitorHistory, 0L);
    }

    /** Revision-aware constructor used by the database-backed K5 feature builder. */
    public BehaviorFeatures(double durationSec, double eventCount, double viewCount,
                            double addToCartCount, double uniqueItems,
                            double timeToFirstCartSec, double meanGapSec, double maxGapSec,
                            double weekend, double returning, double uniqueViewItems,
                            double uniqueCartItems, double viewsAfterFirstCart,
                            double lastEventIsCart, double timeSinceFirstCartSec,
                            double cartEventRatio, double cartRepeatCount,
                            VisitorHistoryFeatures visitorHistory, long sourceRevision) {
        this.durationSec = durationSec;
        this.eventCount = eventCount;
        this.viewCount = viewCount;
        this.addToCartCount = addToCartCount;
        this.uniqueItems = uniqueItems;
        this.timeToFirstCartSec = addToCartCount <= 0.0 ? 0.0 : Math.max(0.0, timeToFirstCartSec);
        this.meanGapSec = meanGapSec;
        this.maxGapSec = maxGapSec;
        this.weekend = weekend;
        this.returning = returning;
        this.uniqueViewItems = uniqueViewItems;
        this.uniqueCartItems = uniqueCartItems;
        this.viewsAfterFirstCart = viewsAfterFirstCart;
        this.lastEventIsCart = lastEventIsCart;
        this.timeSinceFirstCartSec = addToCartCount <= 0.0 ? 0.0 : Math.max(0.0, timeSinceFirstCartSec);
        this.cartEventRatio = cartEventRatio;
        this.cartRepeatCount = cartRepeatCount;
        this.visitorHistory = visitorHistory == null ? VisitorHistoryFeatures.empty(0L) : visitorHistory;
        this.sourceRevision = Math.max(0L, sourceRevision);
    }

    /** Convenience constructor for isolated feature tests and cold-start vectors. */
    public BehaviorFeatures(double durationSec, double eventCount, double viewCount,
                            double addToCartCount, double uniqueItems,
                            double timeToFirstCartSec, double meanGapSec, double maxGapSec,
                            double weekend, double returning, double uniqueViewItems,
                            double uniqueCartItems, double viewsAfterFirstCart,
                            double lastEventIsCart, double timeSinceFirstCartSec,
                            double cartEventRatio, double cartRepeatCount) {
        this(durationSec, eventCount, viewCount, addToCartCount, uniqueItems,
                timeToFirstCartSec, meanGapSec, maxGapSec, weekend, returning,
                uniqueViewItems, uniqueCartItems, viewsAfterFirstCart, lastEventIsCart,
                timeSinceFirstCartSec, cartEventRatio, cartRepeatCount,
                VisitorHistoryFeatures.empty(0L));
    }

    /** Returns all 59 values in the exact order used to train the model. */
    public double[] toArray() {
        double[] result = new double[FEATURE_ORDER.size()];
        result[0] = durationSec;
        result[1] = eventCount;
        result[2] = viewCount;
        result[3] = addToCartCount;
        result[4] = uniqueItems;
        result[5] = uniqueViewItems;
        result[6] = uniqueCartItems;
        result[7] = timeToFirstCartSec;
        result[8] = viewsAfterFirstCart;
        result[9] = timeSinceFirstCartSec;
        result[10] = lastEventIsCart;
        result[11] = meanGapSec;
        result[12] = maxGapSec;
        result[13] = weekend;
        result[14] = returning;
        result[15] = cartEventRatio;
        result[16] = cartRepeatCount;
        result[17] = log1pNonNegative(durationSec);
        result[18] = log1pNonNegative(meanGapSec);
        result[19] = log1pNonNegative(maxGapSec);
        result[20] = log1pNonNegative(timeToFirstCartSec);
        result[21] = log1pNonNegative(timeSinceFirstCartSec);
        result[22] = Math.max(0.0, viewCount - uniqueViewItems);
        result[23] = Math.max(0.0, eventCount - uniqueItems);
        result[24] = eventCount <= 0.0 ? 0.0 : uniqueItems / eventCount;
        result[25] = viewCount / (durationSec + 1.0);
        result[26] = addToCartCount > 0.0
                ? 1.0 - clamp(viewsAfterFirstCart / Math.max(eventCount, 1.0), 0.0, 1.0)
                : 0.0;
        double[] history = visitorHistory.toArray();
        System.arraycopy(history, 0, result, BASE_FEATURE_ORDER.size(), history.length);
        return result;
    }

    private static double log1pNonNegative(double value) {
        return Math.log1p(Math.max(0.0, value));
    }

    private static double clamp(double value, double min, double max) {
        return Math.max(min, Math.min(max, value));
    }

    public VisitorHistoryFeatures getVisitorHistory() { return visitorHistory; }
    /** Monotonic database revision captured with the source event snapshot; not an ML feature. */
    public long getSourceRevision() { return sourceRevision; }
    public double getDurationSec() { return durationSec; }
    public double getEventCount() { return eventCount; }
    public double getViewCount() { return viewCount; }
    public double getAddToCartCount() { return addToCartCount; }
    public double getUniqueItems() { return uniqueItems; }
    public double getTimeToFirstCartSec() { return timeToFirstCartSec; }
    public double getMeanGapSec() { return meanGapSec; }
    public double getMaxGapSec() { return maxGapSec; }
    public double getWeekend() { return weekend; }
    public double getReturning() { return returning; }
    public double getUniqueViewItems() { return uniqueViewItems; }
    public double getUniqueCartItems() { return uniqueCartItems; }
    public double getViewsAfterFirstCart() { return viewsAfterFirstCart; }
    public double getLastEventIsCart() { return lastEventIsCart; }
    public double getTimeSinceFirstCartSec() { return timeSinceFirstCartSec; }
    public double getCartEventRatio() { return cartEventRatio; }
    public double getCartRepeatCount() { return cartRepeatCount; }
}
