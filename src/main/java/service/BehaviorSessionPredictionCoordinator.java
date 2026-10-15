package service;

import dal.BehaviorFeatureDAO;
import dal.BehaviorPredictionDAO;
import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * One safe orchestration point: DB events -> session features -> RBF SVM -> DB prediction.
 * Any ML failure is isolated from the normal shopping request.
 */
public final class BehaviorSessionPredictionCoordinator {
    private static final Logger LOGGER = Logger.getLogger(BehaviorSessionPredictionCoordinator.class.getName());

    private BehaviorSessionPredictionCoordinator() {
    }

    public static void predictAndStore(long sessionId) {
        try {
            BehaviorPredictionService service = BehaviorPredictionService.getInstance();
            if (!service.isAvailable()) {
                LOGGER.log(Level.WARNING, "Behavior SVM chưa sẵn sàng: {0}", service.getLoadError());
                return;
            }

            Optional<BehaviorFeatures> maybeFeatures = new BehaviorFeatureDAO().loadFeatures(sessionId);
            if (maybeFeatures.isEmpty()) {
                return;
            }

            BehaviorFeatures features = maybeFeatures.get();
            Optional<BehaviorPrediction> maybePrediction = service.predict(features);
            if (maybePrediction.isEmpty()) {
                return;
            }

            new BehaviorPredictionDAO().insertPrediction(sessionId, features, maybePrediction.get());
        } catch (Exception ex) {
            LOGGER.log(Level.WARNING,
                    "Behavior SVM prediction gặp lỗi nhưng request chính vẫn tiếp tục: {0}",
                    ex.getMessage());
        }
    }
}
