package model;

import java.util.List;

/**
 * Behavior SVM candidate feature vector.
 *
 * The first 17 values are the original behavior features. The last 10 values
 * are deterministic transformations used by behavior-svm-prefix-v4d.
 *
 * IMPORTANT: all values are computed only from events available before the
 * prediction point; Java must keep the same feature order as the Python model.
 */
public class BehaviorFeatures {
    public static final List<String> FEATURE_ORDER = List.of(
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

    public BehaviorFeatures(double durationSec, double eventCount, double viewCount,
                            double addToCartCount, double uniqueItems,
                            double timeToFirstCartSec, double meanGapSec, double maxGapSec,
                            double weekend, double returning, double uniqueViewItems,
                            double uniqueCartItems, double viewsAfterFirstCart,
                            double lastEventIsCart, double timeSinceFirstCartSec,
                            double cartEventRatio, double cartRepeatCount) {
        this.durationSec = durationSec;
        this.eventCount = eventCount;
        this.viewCount = viewCount;
        this.addToCartCount = addToCartCount;
        this.uniqueItems = uniqueItems;
        // Training data uses 0.0 (not -1.0) when no add-to-cart event exists.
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
    }

    /**
     * Returns the exact 27-feature order expected by behavior-svm-prefix-v4d.
     */
    public double[] toArray() {
        double[] base = new double[]{
                durationSec,
                eventCount,
                viewCount,
                addToCartCount,
                uniqueItems,
                uniqueViewItems,
                uniqueCartItems,
                timeToFirstCartSec,
                viewsAfterFirstCart,
                timeSinceFirstCartSec,
                lastEventIsCart,
                meanGapSec,
                maxGapSec,
                weekend,
                returning,
                cartEventRatio,
                cartRepeatCount
        };

        double logDuration = log1pNonNegative(durationSec);
        double logMeanGap = log1pNonNegative(meanGapSec);
        double logMaxGap = log1pNonNegative(maxGapSec);
        double logTimeToFirstCart = log1pNonNegative(timeToFirstCartSec);
        double logTimeSinceFirstCart = log1pNonNegative(timeSinceFirstCartSec);
        double viewRepeatCount = Math.max(0.0, viewCount - uniqueViewItems);
        double itemRepeatCount = Math.max(0.0, eventCount - uniqueItems);
        double uniqueItemRatio = eventCount <= 0.0 ? 0.0 : uniqueItems / eventCount;
        double viewsPerSec = viewCount / (durationSec + 1.0);
        double cartPositionRatio = addToCartCount > 0.0
                ? 1.0 - clamp(viewsAfterFirstCart / Math.max(eventCount, 1.0), 0.0, 1.0)
                : 0.0;

        double[] result = new double[27];
        System.arraycopy(base, 0, result, 0, base.length);
        result[17] = logDuration;
        result[18] = logMeanGap;
        result[19] = logMaxGap;
        result[20] = logTimeToFirstCart;
        result[21] = logTimeSinceFirstCart;
        result[22] = viewRepeatCount;
        result[23] = itemRepeatCount;
        result[24] = uniqueItemRatio;
        result[25] = viewsPerSec;
        result[26] = cartPositionRatio;
        return result;
    }

    private static double log1pNonNegative(double value) {
        return Math.log1p(Math.max(0.0, value));
    }

    private static double clamp(double value, double min, double max) {
        return Math.max(min, Math.min(max, value));
    }

    public double getDurationSec(){return durationSec;}
    public double getEventCount(){return eventCount;}
    public double getViewCount(){return viewCount;}
    public double getAddToCartCount(){return addToCartCount;}
    public double getUniqueItems(){return uniqueItems;}
    public double getTimeToFirstCartSec(){return timeToFirstCartSec;}
    public double getMeanGapSec(){return meanGapSec;}
    public double getMaxGapSec(){return maxGapSec;}
    public double getWeekend(){return weekend;}
    public double getReturning(){return returning;}
    public double getUniqueViewItems(){return uniqueViewItems;}
    public double getUniqueCartItems(){return uniqueCartItems;}
    public double getViewsAfterFirstCart(){return viewsAfterFirstCart;}
    public double getLastEventIsCart(){return lastEventIsCart;}
    public double getTimeSinceFirstCartSec(){return timeSinceFirstCartSec;}
    public double getCartEventRatio(){return cartEventRatio;}
    public double getCartRepeatCount(){return cartRepeatCount;}
}
