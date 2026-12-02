package service;

import dal.BehaviorFeatureDAO;
import dal.BehaviorPredictionDAO;
import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;

/** Connects canonical K5 events, 59-feature visitor-history construction and pure-Java SVM inference. */
public final class BehaviorSessionPredictionCoordinator {
    private static final Logger LOGGER = Logger.getLogger(BehaviorSessionPredictionCoordinator.class.getName());

    private BehaviorSessionPredictionCoordinator() { }

    public static boolean predictAndStore(long sessionId) {
        try {
            BehaviorPredictionService service = BehaviorPredictionService.getInstance();
            if (!service.isAvailable()) {
                LOGGER.log(Level.WARNING, "Behavior SVM K5 chưa sẵn sàng: {0}", service.getLoadError());
                return false;
            }

            Optional<BehaviorFeatures> maybeFeatures;
            try (BehaviorFeatureDAO featureDAO = new BehaviorFeatureDAO()) {
                maybeFeatures = featureDAO.loadFeatures(sessionId);
            }
            if (maybeFeatures.isEmpty()) return false;

            BehaviorFeatures features = maybeFeatures.get();
            Optional<BehaviorPrediction> maybePrediction = service.predict(features);
            if (maybePrediction.isEmpty()) return false;

            try (BehaviorPredictionDAO predictionDAO = new BehaviorPredictionDAO()) {
                // insertPrediction returns true for both a newly stored snapshot and
                // an identical snapshot already stored. This makes retry idempotent.
                return predictionDAO.insertPrediction(sessionId, features, maybePrediction.get());
            }
        } catch (Exception ex) {
            LOGGER.log(Level.WARNING,
                    "Behavior SVM K5 prediction gặp lỗi nhưng request chính vẫn tiếp tục: {0}",
                    ex.getMessage());
            return false;
        }
    }
}
