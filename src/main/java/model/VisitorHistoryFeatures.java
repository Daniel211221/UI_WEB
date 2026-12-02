package model;

import java.util.List;

/**
 * Visitor-level history features, computed only from sessions strictly before
 * the current behavior session. Feature order mirrors the Python training set.
 */
public final class VisitorHistoryFeatures {
    public static final List<String> FEATURE_ORDER = List.of(
            "hist_sessions",
            "hist_event_count",
            "hist_view_count",
            "hist_cart_count",
            "hist_buy_count",
            "hist_has_cart",
            "hist_has_buy",
            "hist_has_browse",
            "hist_has_cart_only",
            "hist_duration_sec",
            "prev_event_count",
            "prev_view_count",
            "prev_cart_count",
            "prev_buy_count",
            "prev_duration_sec",
            "prev_has_cart",
            "prev_has_buy",
            "hours_since_prev_session",
            "hist_purchase_rate",
            "hist_cart_rate",
            "hist_browse_rate",
            "hist_cart_to_buy_rate",
            "hist_buy_per_event",
            "hist_cart_per_event",
            "hist_view_per_event",
            "last_session_bought",
            "last_session_carted",
            "start_hour_sin",
            "start_hour_cos",
            "start_dow_sin",
            "start_dow_cos",
            "start_month_approx"
    );

    /** Aggregate facts for one completed prior session. Counts only view/cart/purchase events. */
    public record PriorSession(long firstEventMillis,
                               long lastEventMillis,
                               double eventCount,
                               double viewCount,
                               double cartCount,
                               double buyCount,
                               double hasCart,
                               double hasBuy,
                               double durationSec) {
    }

    private final double[] values;

    private VisitorHistoryFeatures(double[] values) {
        if (values == null || values.length != FEATURE_ORDER.size()) {
            throw new IllegalArgumentException("Visitor history must contain exactly 32 values");
        }
        this.values = values.clone();
        for (double value : this.values) {
            if (!Double.isFinite(value)) {
                throw new IllegalArgumentException("Visitor history contains a non-finite value");
            }
        }
    }

    public static VisitorHistoryFeatures fromPriorSessions(List<PriorSession> priorSessions,
                                                            long currentSessionStartMillis) {
        List<PriorSession> prior = priorSessions == null ? List.of() : priorSessions;

        double histSessions = prior.size();
        double histEventCount = 0.0;
        double histViewCount = 0.0;
        double histCartCount = 0.0;
        double histBuyCount = 0.0;
        double histHasCart = 0.0;
        double histHasBuy = 0.0;
        double histHasBrowse = 0.0;
        double histHasCartOnly = 0.0;
        double histDurationSec = 0.0;

        for (PriorSession session : prior) {
            histEventCount += session.eventCount();
            histViewCount += session.viewCount();
            histCartCount += session.cartCount();
            histBuyCount += session.buyCount();
            histHasCart += session.hasCart() > 0.0 ? 1.0 : 0.0;
            histHasBuy += session.hasBuy() > 0.0 ? 1.0 : 0.0;
            histHasBrowse += session.hasCart() <= 0.0 && session.hasBuy() <= 0.0 ? 1.0 : 0.0;
            histHasCartOnly += session.hasCart() > 0.0 && session.hasBuy() <= 0.0 ? 1.0 : 0.0;
            histDurationSec += session.durationSec();
        }

        PriorSession previous = prior.isEmpty() ? null : prior.get(prior.size() - 1);
        double prevEventCount = previous == null ? 0.0 : previous.eventCount();
        double prevViewCount = previous == null ? 0.0 : previous.viewCount();
        double prevCartCount = previous == null ? 0.0 : previous.cartCount();
        double prevBuyCount = previous == null ? 0.0 : previous.buyCount();
        double prevDurationSec = previous == null ? 0.0 : previous.durationSec();
        double prevHasCart = previous == null ? 0.0 : previous.hasCart();
        double prevHasBuy = previous == null ? 0.0 : previous.hasBuy();
        double hoursSincePrevious = previous == null
                ? 0.0
                : Math.max(0.0, currentSessionStartMillis - previous.lastEventMillis()) / 3_600_000.0;

        long dayMillis = Math.floorDiv(currentSessionStartMillis, 86_400_000L);
        int hour = (int) Math.floorMod(Math.floorDiv(currentSessionStartMillis, 3_600_000L), 24L);
        int dayOfWeek = (int) Math.floorMod(dayMillis + 3L, 7L);
        double startHourSin = Math.sin(2.0 * Math.PI * hour / 24.0);
        double startHourCos = Math.cos(2.0 * Math.PI * hour / 24.0);
        double startDowSin = Math.sin(2.0 * Math.PI * dayOfWeek / 7.0);
        double startDowCos = Math.cos(2.0 * Math.PI * dayOfWeek / 7.0);
        double startMonthApprox = Math.floorMod(Math.floorDiv(currentSessionStartMillis, 2_592_000_000L), 12L);

        double[] result = new double[]{
                histSessions,
                histEventCount,
                histViewCount,
                histCartCount,
                histBuyCount,
                histHasCart,
                histHasBuy,
                histHasBrowse,
                histHasCartOnly,
                histDurationSec,
                prevEventCount,
                prevViewCount,
                prevCartCount,
                prevBuyCount,
                prevDurationSec,
                prevHasCart,
                prevHasBuy,
                hoursSincePrevious,
                (histHasBuy + 1.0) / (histSessions + 3.0),
                (histHasCart + 1.0) / (histSessions + 3.0),
                (histHasBrowse + 1.0) / (histSessions + 3.0),
                (histHasBuy + 1.0) / (histHasCart + 2.0),
                (histBuyCount + 1.0) / (histEventCount + 20.0),
                (histCartCount + 1.0) / (histEventCount + 20.0),
                (histViewCount + 1.0) / (histEventCount + 20.0),
                prevHasBuy,
                prevHasCart,
                startHourSin,
                startHourCos,
                startDowSin,
                startDowCos,
                startMonthApprox
        };
        return new VisitorHistoryFeatures(result);
    }

    public static VisitorHistoryFeatures empty(long currentSessionStartMillis) {
        return fromPriorSessions(List.of(), currentSessionStartMillis);
    }

    public double[] toArray() {
        return values.clone();
    }

    public double getHistSessions() {
        return values[0];
    }
}
