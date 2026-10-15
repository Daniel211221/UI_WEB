package model;

public class BehaviorAnalyticsSummary {
    private final long totalSessions;
    private final long browsingPredictions;
    private final long cartNoPurchasePredictions;
    private final long purchasePredictions;
    private final long actualPurchases;
    private final long finalizedSessions;
    private final long finalizedWithPrediction;
    private final long matchedFinalizedPredictions;

    public BehaviorAnalyticsSummary(long totalSessions,
                                    long browsingPredictions,
                                    long cartNoPurchasePredictions,
                                    long purchasePredictions,
                                    long actualPurchases,
                                    long finalizedSessions,
                                    long finalizedWithPrediction,
                                    long matchedFinalizedPredictions) {
        this.totalSessions = totalSessions;
        this.browsingPredictions = browsingPredictions;
        this.cartNoPurchasePredictions = cartNoPurchasePredictions;
        this.purchasePredictions = purchasePredictions;
        this.actualPurchases = actualPurchases;
        this.finalizedSessions = finalizedSessions;
        this.finalizedWithPrediction = finalizedWithPrediction;
        this.matchedFinalizedPredictions = matchedFinalizedPredictions;
    }

    public long getTotalSessions() { return totalSessions; }
    public long getBrowsingPredictions() { return browsingPredictions; }
    public long getCartNoPurchasePredictions() { return cartNoPurchasePredictions; }
    public long getPurchasePredictions() { return purchasePredictions; }
    public long getActualPurchases() { return actualPurchases; }
    public long getFinalizedSessions() { return finalizedSessions; }
    public long getFinalizedWithPrediction() { return finalizedWithPrediction; }
    public long getMatchedFinalizedPredictions() { return matchedFinalizedPredictions; }

    public Double getLiveMatchRate() {
        if (finalizedWithPrediction <= 0) {
            return null;
        }
        return (matchedFinalizedPredictions * 100.0) / finalizedWithPrediction;
    }
}
