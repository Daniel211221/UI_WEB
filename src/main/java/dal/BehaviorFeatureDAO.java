package dal;

import model.BehaviorFeatures;
import model.VisitorHistoryFeatures;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.Calendar;
import java.util.TimeZone;
import java.time.DayOfWeek;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Builds the K5 contract: 27 current-prefix features plus 32 strictly-prior visitor-history features. */
public class BehaviorFeatureDAO extends DBContext {
    private static final Logger LOGGER = Logger.getLogger(BehaviorFeatureDAO.class.getName());

    private static Calendar utcCalendar() {
        return Calendar.getInstance(TimeZone.getTimeZone("UTC"));
    }

    private record EventPoint(Timestamp time, String type, Integer productId) { }

    public Optional<BehaviorFeatures> loadFeatures(long sessionId) {
        if (connection == null || sessionId <= 0) return Optional.empty();
        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);
            Optional<BehaviorFeatures> result = loadFeaturesWithinTransaction(sessionId);
            connection.commit();
            return result;
        } catch (SQLException ex) {
            try { connection.rollback(); } catch (SQLException ignored) { }
            logProblem("đọc snapshot feature nhất quán", ex);
            return Optional.empty();
        } finally {
            try { connection.setAutoCommit(oldAutoCommit); } catch (SQLException ignored) { }
        }
    }

    private Optional<BehaviorFeatures> loadFeaturesWithinTransaction(long sessionId) {
        String sessionSql = "SELECT visitor_key, sessionization_version, prediction_revision "
                + "FROM dbo.CustomerBehaviorSession WITH (UPDLOCK, HOLDLOCK) WHERE session_id=?";
        String eventSql = "SELECT event_time, event_type, product_id "
                + "FROM dbo.CustomerBehaviorEvent "
                + "WHERE session_id=? AND event_type IN ('PRODUCT_VIEW','ADD_TO_CART','PURCHASE') "
                + "ORDER BY event_time, event_id";

        String visitorKey;
        short sessionizationVersion;
        long sourceRevision;
        try (PreparedStatement st = connection.prepareStatement(sessionSql)) {
            st.setLong(1, sessionId);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) return Optional.empty();
                visitorKey = rs.getString("visitor_key");
                sessionizationVersion = rs.getShort("sessionization_version");
                sourceRevision = rs.getLong("prediction_revision");
            }
        } catch (SQLException ex) {
            logProblem("đọc behavior session", ex);
            return Optional.empty();
        }

        // Legacy HttpSession-based rows cannot be mixed into K5 visitor history.
        if (sessionizationVersion != 2 || visitorKey == null || visitorKey.isBlank()) {
            LOGGER.warning("Bỏ qua K5 prediction cho legacy session hoặc session thiếu visitor identity: " + sessionId);
            return Optional.empty();
        }

        List<EventPoint> events = new ArrayList<>();
        try (PreparedStatement st = connection.prepareStatement(eventSql)) {
            st.setLong(1, sessionId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    String type = rs.getString("event_type");
                    if ("PURCHASE".equals(type)) {
                        break; // PURCHASE is the outcome/target, never an input feature.
                    }
                    if (events.size() >= 5) {
                        break; // K5 uses at most the first five view/cart events.
                    }
                    int product = rs.getInt("product_id");
                    events.add(new EventPoint(
                            rs.getTimestamp("event_time", utcCalendar()), type,
                            rs.wasNull() ? null : product));
                }
            }
        } catch (SQLException ex) {
            logProblem("đọc behavior events", ex);
            return Optional.empty();
        }
        if (events.isEmpty()) return Optional.empty();

        Timestamp first = events.getFirst().time();
        Timestamp last = events.getLast().time();
        VisitorHistoryFeatures visitorHistory;
        try {
            List<VisitorHistoryFeatures.PriorSession> prior = loadPriorSessions(
                    sessionId, visitorKey, first);
            visitorHistory = VisitorHistoryFeatures.fromPriorSessions(prior, first.getTime());
        } catch (SQLException ex) {
            // A query error, overlapping session, or missing schema is not cold-start.
            logProblem("tính visitor history; K5 prediction bị bỏ qua", ex);
            return Optional.empty();
        }

        int eventCount = events.size();
        int viewCount = 0;
        int addToCartCount = 0;
        int viewsAfterFirstCart = 0;
        Set<Integer> uniqueItems = new HashSet<>();
        Set<Integer> uniqueViewItems = new HashSet<>();
        Set<Integer> uniqueCartItems = new HashSet<>();
        Timestamp firstCart = null;
        Timestamp previous = null;
        double gapTotalSec = 0.0;
        double maxGapSec = 0.0;

        for (EventPoint event : events) {
            if ("PRODUCT_VIEW".equals(event.type())) {
                viewCount++;
                if (event.productId() != null) uniqueViewItems.add(event.productId());
                if (firstCart != null) viewsAfterFirstCart++;
            } else if ("ADD_TO_CART".equals(event.type())) {
                addToCartCount++;
                if (firstCart == null) firstCart = event.time();
                if (event.productId() != null) uniqueCartItems.add(event.productId());
            }
            if (event.productId() != null) uniqueItems.add(event.productId());
            if (previous != null) {
                double gap = Math.max(0.0, event.time().getTime() - previous.getTime()) / 1000.0;
                gapTotalSec += gap;
                maxGapSec = Math.max(maxGapSec, gap);
            }
            previous = event.time();
        }

        double durationSec = Math.max(0.0, last.getTime() - first.getTime()) / 1000.0;
        double timeToFirstCartSec = firstCart == null ? 0.0
                : Math.max(0.0, firstCart.getTime() - first.getTime()) / 1000.0;
        double timeSinceFirstCartSec = firstCart == null ? 0.0
                : Math.max(0.0, last.getTime() - firstCart.getTime()) / 1000.0;
        double meanGapSec = eventCount <= 1 ? 0.0 : gapTotalSec / (eventCount - 1);
        double weekend = isWeekendUtc(first) ? 1.0 : 0.0;
        double returning = visitorHistory.getHistSessions() > 0.0 ? 1.0 : 0.0;
        double lastEventIsCart = "ADD_TO_CART".equals(events.getLast().type()) ? 1.0 : 0.0;
        double cartEventRatio = eventCount == 0 ? 0.0 : (double) addToCartCount / eventCount;
        double cartRepeatCount = Math.max(0, addToCartCount - uniqueCartItems.size());

        return Optional.of(new BehaviorFeatures(
                durationSec, eventCount, viewCount, addToCartCount,
                uniqueItems.size(), timeToFirstCartSec, meanGapSec, maxGapSec,
                weekend, returning, uniqueViewItems.size(), uniqueCartItems.size(),
                viewsAfterFirstCart, lastEventIsCart, timeSinceFirstCartSec,
                cartEventRatio, cartRepeatCount, visitorHistory, sourceRevision));
    }

    private List<VisitorHistoryFeatures.PriorSession> loadPriorSessions(long currentSessionId,
                                                                         String visitorKey,
                                                                         Timestamp currentStart) throws SQLException {
        if (visitorKey == null || visitorKey.isBlank()) {
            throw new SQLException("Thiếu persistent visitor identity; không được giả cold-start.");
        }

        // Detect impossible overlaps separately. Do not hide them by filtering the rows away.
        String overlapSql = "SELECT TOP (1) session_id FROM dbo.CustomerBehaviorSession "
                + "WHERE sessionization_version=2 AND visitor_key=? AND session_id<>? "
                + "AND first_model_event_at < ? "
                + "AND last_model_event_at >= DATEADD(MINUTE,-30,?) "
                + "ORDER BY first_model_event_at, session_id";
        try (PreparedStatement st = connection.prepareStatement(overlapSql)) {
            st.setString(1, visitorKey);
            st.setLong(2, currentSessionId);
            st.setTimestamp(3, currentStart, utcCalendar());
            st.setTimestamp(4, currentStart, utcCalendar());
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    throw new SQLException("Phát hiện K5 visitor session chồng lấn: " + rs.getLong(1));
                }
            }
        }

        String sql = "WITH SessionFacts AS ("
                + " SELECT s.session_id, s.first_model_event_at AS first_event_at, "
                + " s.last_model_event_at AS last_event_at, "
                + " COUNT_BIG(e.event_id) AS event_count, "
                + " SUM(CASE WHEN e.event_type='PRODUCT_VIEW' THEN 1 ELSE 0 END) AS view_count, "
                + " SUM(CASE WHEN e.event_type='ADD_TO_CART' THEN 1 ELSE 0 END) AS cart_count, "
                + " SUM(CASE WHEN e.event_type='PURCHASE' THEN 1 ELSE 0 END) AS buy_count, "
                + " MAX(CASE WHEN e.event_type='ADD_TO_CART' THEN 1 ELSE 0 END) AS has_cart, "
                + " MAX(CASE WHEN e.event_type='PURCHASE' THEN 1 ELSE 0 END) AS has_buy "
                + " FROM dbo.CustomerBehaviorSession s "
                + " INNER JOIN dbo.CustomerBehaviorEvent e ON e.session_id=s.session_id "
                + " AND e.event_type IN ('PRODUCT_VIEW','ADD_TO_CART','PURCHASE') "
                + " WHERE s.session_id<>? AND s.sessionization_version=2 AND s.visitor_key=? "
                + " GROUP BY s.session_id, s.first_model_event_at, s.last_model_event_at"
                + ") "
                + "SELECT session_id, first_event_at, last_event_at, event_count, view_count, cart_count, buy_count, "
                + "has_cart, has_buy, "
                + "CAST(DATEDIFF_BIG(MILLISECOND, first_event_at, last_event_at) AS FLOAT)/1000.0 AS duration_sec "
                + "FROM SessionFacts "
                + "WHERE first_event_at < ? "
                + "AND last_event_at < DATEADD(MINUTE, -30, ?) "
                + "ORDER BY first_event_at, session_id";

        List<VisitorHistoryFeatures.PriorSession> prior = new ArrayList<>();
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setLong(1, currentSessionId);
            st.setString(2, visitorKey);
            st.setTimestamp(3, currentStart, utcCalendar());
            st.setTimestamp(4, currentStart, utcCalendar());
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    prior.add(new VisitorHistoryFeatures.PriorSession(
                            rs.getTimestamp("first_event_at", utcCalendar()).getTime(),
                            rs.getTimestamp("last_event_at", utcCalendar()).getTime(),
                            rs.getDouble("event_count"),
                            rs.getDouble("view_count"),
                            rs.getDouble("cart_count"),
                            rs.getDouble("buy_count"),
                            rs.getDouble("has_cart"),
                            rs.getDouble("has_buy"),
                            rs.getDouble("duration_sec")));
                }
            }
        }
        return prior;
    }

    private boolean isWeekendUtc(Timestamp startTime) {
        DayOfWeek day = startTime.toInstant().atZone(ZoneOffset.UTC).getDayOfWeek();
        return day == DayOfWeek.SATURDAY || day == DayOfWeek.SUNDAY;
    }

    private void logProblem(String action, SQLException ex) {
        LOGGER.log(Level.WARNING, "Không thể {0}: {1}", new Object[]{action, ex.getMessage()});
    }
}
