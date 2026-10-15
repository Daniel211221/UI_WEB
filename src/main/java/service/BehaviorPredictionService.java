package service;

import com.google.gson.Gson;
import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.zip.GZIPInputStream;

/**
 * Suy luận StandardScaler + RBF SVM prefix-v4d ngay trong Java/Tomcat.
 *
 * Python chỉ được dùng để huấn luyện/export model. Khi website chạy, Java đọc
 * support vectors + dual coefficients và tái hiện phép dự đoán LIBSVM.
 */
public final class BehaviorPredictionService {
    private static final Logger LOGGER = Logger.getLogger(BehaviorPredictionService.class.getName());
    private static final String MODEL_RESOURCE = "/models/behavior_svm_prefix_v4d.json.gz";

    private final BehaviorSvmModel model;
    private final String loadError;
    private final int[] supportStart;

    private BehaviorPredictionService() {
        BehaviorSvmModel loadedModel = null;
        String error = null;
        int[] starts = null;

        try (InputStream raw = BehaviorPredictionService.class.getResourceAsStream(MODEL_RESOURCE)) {
            if (raw == null) {
                throw new IOException("Không tìm thấy " + MODEL_RESOURCE);
            }
            try (GZIPInputStream gzip = new GZIPInputStream(raw);
                 InputStreamReader reader = new InputStreamReader(gzip, StandardCharsets.UTF_8)) {
                loadedModel = new Gson().fromJson(reader, BehaviorSvmModel.class);
                if (loadedModel == null) {
                    throw new IOException("Nội dung Behavior SVM rỗng");
                }
                loadedModel.validate();
                if (!BehaviorFeatures.FEATURE_ORDER.equals(loadedModel.getFeatureOrder())) {
                    throw new IllegalStateException(
                            "Feature order của Java không khớp model: " + loadedModel.getFeatureOrder());
                }
                starts = buildSupportStarts(loadedModel.getNSupport());
            }
        } catch (IOException | RuntimeException ex) {
            error = ex.getMessage();
            LOGGER.log(Level.SEVERE, "Không thể tải Behavior SVM: {0}", error);
        }

        model = loadedModel;
        loadError = error;
        supportStart = starts;
    }

    private static class Holder {
        private static final BehaviorPredictionService INSTANCE = new BehaviorPredictionService();
    }

    public static BehaviorPredictionService getInstance() {
        return Holder.INSTANCE;
    }

    public boolean isAvailable() {
        return model != null;
    }

    public String getLoadError() {
        return loadError;
    }

    public String getModelVersion() {
        return model == null ? null : model.getModelVersion();
    }

    public List<String> getFeatureOrder() {
        return model == null ? List.of() : List.copyOf(model.getFeatureOrder());
    }

    public Optional<BehaviorPrediction> predict(BehaviorFeatures features) {
        if (features == null) {
            return Optional.empty();
        }
        return predict(features.toArray());
    }

    /**
     * Dự đoán từ feature vector theo đúng thứ tự getFeatureOrder().
     */
    public Optional<BehaviorPrediction> predict(double[] rawFeatures) {
        if (model == null || rawFeatures == null
                || rawFeatures.length != model.getFeatureOrder().size()) {
            return Optional.empty();
        }
        for (double value : rawFeatures) {
            if (!Double.isFinite(value)) {
                return Optional.empty();
            }
        }

        double[] x = standardize(rawFeatures);
        double[] kernelValues = rbfAgainstAllSupportVectors(x);

        int classCount = model.getClasses().size();
        int pairCount = classCount * (classCount - 1) / 2;
        int[] votes = new int[classCount];
        double[] decisionValues = new double[pairCount];

        int pair = 0;
        int[] nSupport = model.getNSupport();
        double[][] dualCoef = model.getDualCoef();
        double[] intercept = model.getIntercept();

        // LIBSVM/scikit-learn one-vs-one decision logic.
        for (int i = 0; i < classCount; i++) {
            for (int j = i + 1; j < classCount; j++) {
                int si = supportStart[i];
                int sj = supportStart[j];
                int ci = nSupport[i];
                int cj = nSupport[j];

                double sum = 0.0;

                // Support vectors that belong to class i use row (j - 1).
                for (int k = 0; k < ci; k++) {
                    sum += dualCoef[j - 1][si + k] * kernelValues[si + k];
                }

                // Support vectors that belong to class j use row i.
                for (int k = 0; k < cj; k++) {
                    sum += dualCoef[i][sj + k] * kernelValues[sj + k];
                }

                // scikit-learn exports intercept_ = -rho, hence + intercept here.
                sum += intercept[pair];
                decisionValues[pair] = sum;

                if (sum > 0.0) {
                    votes[i]++;
                } else {
                    votes[j]++;
                }
                pair++;
            }
        }

        int bestClass = 0;
        for (int i = 1; i < votes.length; i++) {
            // Keep the first class on a tie, matching LIBSVM's vote loop.
            if (votes[i] > votes[bestClass]) {
                bestClass = i;
            }
        }

        return Optional.of(new BehaviorPrediction(
                model.getClasses().get(bestClass),
                votes,
                decisionValues,
                model.getModelVersion()
        ));
    }

    private double[] standardize(double[] rawFeatures) {
        double[] standardized = new double[rawFeatures.length];
        double[] mean = model.getScalerMean();
        double[] scale = model.getScalerScale();
        for (int i = 0; i < rawFeatures.length; i++) {
            standardized[i] = (rawFeatures[i] - mean[i]) / scale[i];
        }
        return standardized;
    }

    private double[] rbfAgainstAllSupportVectors(double[] x) {
        double[][] supportVectors = model.getSupportVectors();
        double[] values = new double[supportVectors.length];
        double gamma = model.getGamma();

        for (int i = 0; i < supportVectors.length; i++) {
            double squaredDistance = 0.0;
            double[] sv = supportVectors[i];
            for (int j = 0; j < x.length; j++) {
                double diff = x[j] - sv[j];
                squaredDistance += diff * diff;
            }
            values[i] = Math.exp(-gamma * squaredDistance);
        }
        return values;
    }

    private static int[] buildSupportStarts(int[] nSupport) {
        int[] starts = new int[nSupport.length];
        int total = 0;
        for (int i = 0; i < nSupport.length; i++) {
            starts[i] = total;
            total += nSupport[i];
        }
        return starts;
    }
}
