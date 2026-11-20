package model;

import java.sql.Timestamp;

public class BehaviorSessionAnalytics {
    private final long sessionId;
    private final String sessionKey;
    private final Integer userId;
    private final String username;
    private final String fullname;
    private final Timestamp startedAt;
    private final Timestamp lastActivityAt;
    private final int eventCount;
    private final int viewCount;
    private final int addToCartCount;
    private final int removeFromCartCount;
    private final boolean purchaseOccurred;
    private final Integer orderId;
    private final Long selectedPredictionId;
    private final String latestPrediction;
    private final Timestamp latestPredictionAt;
    private final String featureSnapshot;
    private final String observedLabel;
    private final boolean finalized;
    private final Boolean predictionMatchesOutcome;
    private final String inferenceSource;

    public BehaviorSessionAnalytics(long sessionId,
                                    String sessionKey,
                                    Integer userId,
                                    String username,
                                    String fullname,
                                    Timestamp startedAt,
                                    Timestamp lastActivityAt,
                                    int eventCount,
                                    int viewCount,
                                    int addToCartCount,
                                    int removeFromCartCount,
                                    boolean purchaseOccurred,
                                    Integer orderId,
                                    Long selectedPredictionId,
                                    String latestPrediction,
                                    Timestamp latestPredictionAt,
                                    String featureSnapshot,
                                    String observedLabel,
                                    boolean finalized,
                                    Boolean predictionMatchesOutcome) {
        this(sessionId, sessionKey, userId, username, fullname, startedAt, lastActivityAt,
                eventCount, viewCount, addToCartCount, removeFromCartCount, purchaseOccurred,
                orderId, selectedPredictionId, latestPrediction, latestPredictionAt, featureSnapshot,
                observedLabel, finalized, predictionMatchesOutcome, null);
    }

    public BehaviorSessionAnalytics(long sessionId,
                                    String sessionKey,
                                    Integer userId,
                                    String username,
                                    String fullname,
                                    Timestamp startedAt,
                                    Timestamp lastActivityAt,
                                    int eventCount,
                                    int viewCount,
                                    int addToCartCount,
                                    int removeFromCartCount,
                                    boolean purchaseOccurred,
                                    Integer orderId,
                                    Long selectedPredictionId,
                                    String latestPrediction,
                                    Timestamp latestPredictionAt,
                                    String featureSnapshot,
                                    String observedLabel,
                                    boolean finalized,
                                    Boolean predictionMatchesOutcome,
                                    String inferenceSource) {
        this.sessionId = sessionId;
        this.sessionKey = sessionKey;
        this.userId = userId;
        this.username = username;
        this.fullname = fullname;
        this.startedAt = startedAt;
        this.lastActivityAt = lastActivityAt;
        this.eventCount = eventCount;
        this.viewCount = viewCount;
        this.addToCartCount = addToCartCount;
        this.removeFromCartCount = removeFromCartCount;
        this.purchaseOccurred = purchaseOccurred;
        this.orderId = orderId;
        this.selectedPredictionId = selectedPredictionId;
        this.latestPrediction = latestPrediction;
        this.latestPredictionAt = latestPredictionAt;
        this.featureSnapshot = featureSnapshot;
        this.observedLabel = observedLabel;
        this.finalized = finalized;
        this.predictionMatchesOutcome = predictionMatchesOutcome;
        this.inferenceSource = inferenceSource;
    }

    public String getInferenceSource() {
        return inferenceSource;
    }

    public long getSessionId() { return sessionId; }
    public String getSessionKey() { return sessionKey; }
    public Integer getUserId() { return userId; }
    public String getUsername() { return username; }
    public String getFullname() { return fullname; }
    public Timestamp getStartedAt() { return startedAt; }
    public Timestamp getLastActivityAt() { return lastActivityAt; }
    public int getEventCount() { return eventCount; }
    public int getViewCount() { return viewCount; }
    public int getAddToCartCount() { return addToCartCount; }
    public int getRemoveFromCartCount() { return removeFromCartCount; }
    public boolean isPurchaseOccurred() { return purchaseOccurred; }
    public Integer getOrderId() { return orderId; }
    public Long getSelectedPredictionId() { return selectedPredictionId; }
    public String getLatestPrediction() { return latestPrediction; }
    public Timestamp getLatestPredictionAt() { return latestPredictionAt; }
    public String getFeatureSnapshot() { return featureSnapshot; }
    public String getObservedLabel() { return observedLabel; }
    public boolean isFinalized() { return finalized; }
    public Boolean getPredictionMatchesOutcome() { return predictionMatchesOutcome; }

    public String getCustomerDisplay() {
        if (userId == null) {
            return "Khách vãng lai";
        }
        if (fullname != null && !fullname.isBlank()) {
            return fullname + " · ID " + userId;
        }
        if (username != null && !username.isBlank()) {
            return username + " · ID " + userId;
        }
        return "Khách hàng · ID " + userId;
    }
}
