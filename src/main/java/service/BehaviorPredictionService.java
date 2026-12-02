package service;

import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.io.BufferedInputStream;
import java.io.DataInputStream;
import java.io.EOFException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.zip.GZIPInputStream;

/**
 * Pure-Java inference for the K5 / 59-feature one-vs-one RBF SVM.
 * Pairwise margins are Platt-calibrated and combined using Wu-Lin-Weng coupling.
 * No Python process, native libsvm runtime, or additional Maven dependency is required.
 */
public final class BehaviorPredictionService {
    private static final Logger LOGGER = Logger.getLogger(BehaviorPredictionService.class.getName());
    private static final String MODEL_RESOURCE = "/models/behavior_svm_k5_rbf_59.bin.gz";
    private static final byte[] MAGIC = "BSVMK5R1".getBytes(StandardCharsets.US_ASCII);
    private static final List<String> EXPECTED_CLASSES =
            List.of("BROWSING", "CART_NO_PURCHASE", "PURCHASE");
    private static final int EXPECTED_FEATURE_COUNT = 59;
    private static final int EXPECTED_PAIR_COUNT = 3;

    private final SvmModel model;
    private final String loadError;

    private BehaviorPredictionService() {
        SvmModel loaded = null;
        String error = null;
        try (InputStream raw = BehaviorPredictionService.class.getResourceAsStream(MODEL_RESOURCE)) {
            if (raw == null) {
                throw new IOException("Không tìm thấy SVM model resource " + MODEL_RESOURCE);
            }
            try (DataInputStream input = new DataInputStream(
                    new BufferedInputStream(new GZIPInputStream(raw)))) {
                loaded = readAndValidateModel(input);
            }
        } catch (Exception ex) {
            error = ex.getMessage() == null ? ex.getClass().getSimpleName() : ex.getMessage();
            LOGGER.log(Level.SEVERE, "Không thể tải Behavior SVM: {0}", error);
        }
        model = loaded;
        loadError = error;
    }

    private static final class Holder {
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
        return model == null ? "unavailable" : model.version;
    }

    public List<String> getFeatureOrder() {
        return BehaviorFeatures.FEATURE_ORDER;
    }

    public Optional<BehaviorPrediction> predict(BehaviorFeatures features) {
        return features == null ? Optional.empty() : predict(features.toArray());
    }

    /** Predict from 59 numeric values in BehaviorFeatures.FEATURE_ORDER. */
    public Optional<BehaviorPrediction> predict(double[] rawFeatures) {
        if (model == null || rawFeatures == null || rawFeatures.length != EXPECTED_FEATURE_COUNT) {
            return Optional.empty();
        }
        for (double value : rawFeatures) {
            if (!Double.isFinite(value)) {
                return Optional.empty();
            }
        }

        double[] standardized = new double[EXPECTED_FEATURE_COUNT];
        for (int i = 0; i < EXPECTED_FEATURE_COUNT; i++) {
            standardized[i] = (rawFeatures[i] - model.means[i]) / model.scales[i];
        }

        double[] pairProbabilities = new double[EXPECTED_PAIR_COUNT];
        for (int pairIndex = 0; pairIndex < EXPECTED_PAIR_COUNT; pairIndex++) {
            PairModel pair = model.pairs.get(pairIndex);
            double margin = pair.intercept;
            for (int supportIndex = 0; supportIndex < pair.supportVectors.length; supportIndex++) {
                double squaredDistance = 0.0;
                double[] supportVector = pair.supportVectors[supportIndex];
                for (int featureIndex = 0; featureIndex < EXPECTED_FEATURE_COUNT; featureIndex++) {
                    double difference = standardized[featureIndex] - supportVector[featureIndex];
                    squaredDistance += difference * difference;
                }
                margin += pair.dualCoefficients[supportIndex]
                        * Math.exp(-model.gamma * squaredDistance);
            }
            pairProbabilities[pairIndex] = sigmoid(
                    pair.plattCoefficient * margin + pair.plattIntercept);
        }

        double[] probabilities = coupleWuLinWeng(pairProbabilities);
        int bestClass = 0;
        double bestScore = Math.log(Math.max(probabilities[0], 1e-15)) + model.classOffsets[0];
        for (int i = 1; i < probabilities.length; i++) {
            double score = Math.log(Math.max(probabilities[i], 1e-15)) + model.classOffsets[i];
            if (score > bestScore) {
                bestScore = score;
                bestClass = i;
            }
        }
        return Optional.of(new BehaviorPrediction(model.classes.get(bestClass), probabilities, model.version));
    }

    private static SvmModel readAndValidateModel(DataInputStream input) throws IOException {
        byte[] magic = input.readNBytes(MAGIC.length);
        if (!java.util.Arrays.equals(MAGIC, magic)) {
            throw new IOException("SVM model magic/version header không hợp lệ");
        }
        String version = readUtf(input);
        int featureCount = input.readInt();
        int pairCount = input.readInt();
        double gamma = input.readDouble();
        double c = input.readDouble();
        if (featureCount != EXPECTED_FEATURE_COUNT || pairCount != EXPECTED_PAIR_COUNT) {
            throw new IOException("SVM model phải có 59 feature và 3 binary heads");
        }
        if (!Double.isFinite(gamma) || gamma <= 0.0 || !Double.isFinite(c) || c <= 0.0) {
            throw new IOException("SVM kernel/configuration không hợp lệ");
        }

        List<String> classes = new ArrayList<>(EXPECTED_CLASSES.size());
        for (int i = 0; i < EXPECTED_CLASSES.size(); i++) {
            classes.add(readUtf(input));
        }
        if (!EXPECTED_CLASSES.equals(classes)) {
            throw new IOException("Thứ tự class SVM không khớp: " + classes);
        }
        for (int i = 0; i < featureCount; i++) {
            String actual = readUtf(input);
            String expected = BehaviorFeatures.FEATURE_ORDER.get(i);
            if (!expected.equals(actual)) {
                throw new IOException("SVM feature order mismatch tại " + i + ": " + actual);
            }
        }

        double[] means = readDoubleArray(input, featureCount);
        double[] scales = readDoubleArray(input, featureCount);
        for (int i = 0; i < featureCount; i++) {
            if (!Double.isFinite(means[i]) || !Double.isFinite(scales[i]) || scales[i] <= 0.0) {
                throw new IOException("SVM scaler chứa giá trị không hợp lệ tại feature " + i);
            }
        }

        List<PairModel> pairs = new ArrayList<>(pairCount);
        int[][] expectedPairs = {{0, 1}, {0, 2}, {1, 2}};
        for (int pairIndex = 0; pairIndex < pairCount; pairIndex++) {
            int classI = input.readInt();
            int classJ = input.readInt();
            if (classI != expectedPairs[pairIndex][0] || classJ != expectedPairs[pairIndex][1]) {
                throw new IOException("SVM pair order không hợp lệ tại head " + pairIndex);
            }
            int supportCount = input.readInt();
            if (supportCount <= 0 || supportCount > 100_000) {
                throw new IOException("SVM support vector count không hợp lệ: " + supportCount);
            }
            double[][] supportVectors = new double[supportCount][featureCount];
            for (int row = 0; row < supportCount; row++) {
                for (int col = 0; col < featureCount; col++) {
                    supportVectors[row][col] = input.readDouble();
                    if (!Double.isFinite(supportVectors[row][col])) {
                        throw new IOException("SVM support vector chứa NaN/Infinity");
                    }
                }
            }
            double[] dual = readDoubleArray(input, supportCount);
            double intercept = input.readDouble();
            double plattCoefficient = input.readDouble();
            double plattIntercept = input.readDouble();
            if (!Double.isFinite(intercept) || !Double.isFinite(plattCoefficient)
                    || !Double.isFinite(plattIntercept)) {
                throw new IOException("SVM head chứa tham số không hữu hạn");
            }
            for (double value : dual) {
                if (!Double.isFinite(value)) {
                    throw new IOException("SVM dual coefficient không hữu hạn");
                }
            }
            pairs.add(new PairModel(classI, classJ, supportVectors, dual,
                    intercept, plattCoefficient, plattIntercept));
        }
        double[] offsets = readDoubleArray(input, EXPECTED_CLASSES.size());
        for (double offset : offsets) {
            if (!Double.isFinite(offset)) {
                throw new IOException("SVM decision offset không hữu hạn");
            }
        }
        if (input.read() != -1) {
            throw new IOException("SVM model có dữ liệu thừa sau phần kết thúc");
        }
        return new SvmModel(version, List.copyOf(classes), gamma, c, means, scales,
                List.copyOf(pairs), offsets);
    }

    private static String readUtf(DataInputStream input) throws IOException {
        int length = input.readUnsignedShort();
        byte[] bytes = input.readNBytes(length);
        if (bytes.length != length) {
            throw new EOFException("SVM model bị cắt giữa chuỗi UTF-8");
        }
        return new String(bytes, StandardCharsets.UTF_8);
    }

    private static double[] readDoubleArray(DataInputStream input, int length) throws IOException {
        double[] result = new double[length];
        for (int i = 0; i < length; i++) {
            result[i] = input.readDouble();
        }
        return result;
    }

    private static double sigmoid(double value) {
        if (value >= 0.0) {
            double exp = Math.exp(-value);
            return 1.0 / (1.0 + exp);
        }
        double exp = Math.exp(value);
        return exp / (1.0 + exp);
    }

    /** Wu-Lin-Weng coupling for q[i,j] = P(class j | class i or class j). */
    private static double[] coupleWuLinWeng(double[] q) {
        final double epsilon = 1e-7;
        double q01 = clamp(q[0], epsilon, 1.0 - epsilon);
        double q02 = clamp(q[1], epsilon, 1.0 - epsilon);
        double q12 = clamp(q[2], epsilon, 1.0 - epsilon);
        double[][] r = new double[3][3];
        r[0][1] = 1.0 - q01; r[1][0] = q01;
        r[0][2] = 1.0 - q02; r[2][0] = q02;
        r[1][2] = 1.0 - q12; r[2][1] = q12;

        double[][] matrix = new double[3][3];
        for (int t = 0; t < 3; t++) {
            for (int j = 0; j < 3; j++) {
                matrix[t][t] += r[j][t] * r[j][t];
                if (j != t) {
                    matrix[t][j] = -r[j][t] * r[t][j];
                }
            }
        }

        double[] p = {1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0};
        for (int iteration = 0; iteration < 100; iteration++) {
            double[] qp = multiply(matrix, p);
            double pqp = dot(p, qp);
            double maxDifference = 0.0;
            for (int t = 0; t < 3; t++) {
                double qtt = Math.max(matrix[t][t], 1e-15);
                double difference = (-qp[t] + pqp) / qtt;
                double denominator = Math.max(1.0 + difference, 1e-12);
                p[t] += difference;
                pqp = (pqp + difference * (difference * matrix[t][t] + 2.0 * qp[t]))
                        / (denominator * denominator);
                for (int j = 0; j < 3; j++) {
                    qp[j] = (qp[j] + difference * matrix[t][j]) / denominator;
                    p[j] /= denominator;
                }
                maxDifference = Math.max(maxDifference, Math.abs(difference));
            }
            double sum = 0.0;
            for (int i = 0; i < 3; i++) {
                p[i] = Math.max(p[i], 1e-15);
                sum += p[i];
            }
            for (int i = 0; i < 3; i++) {
                p[i] /= sum;
            }
            if (maxDifference < 1e-8) {
                break;
            }
        }
        return p;
    }

    private static double[] multiply(double[][] matrix, double[] vector) {
        double[] result = new double[3];
        for (int i = 0; i < 3; i++) {
            result[i] = dot(matrix[i], vector);
        }
        return result;
    }

    private static double dot(double[] left, double[] right) {
        double result = 0.0;
        for (int i = 0; i < left.length; i++) {
            result += left[i] * right[i];
        }
        return result;
    }

    private static double clamp(double value, double min, double max) {
        return Math.max(min, Math.min(max, value));
    }

    private static final class SvmModel {
        private final String version;
        private final List<String> classes;
        private final double gamma;
        @SuppressWarnings("unused")
        private final double c;
        private final double[] means;
        private final double[] scales;
        private final List<PairModel> pairs;
        private final double[] classOffsets;

        private SvmModel(String version, List<String> classes, double gamma, double c,
                         double[] means, double[] scales, List<PairModel> pairs,
                         double[] classOffsets) {
            this.version = version;
            this.classes = classes;
            this.gamma = gamma;
            this.c = c;
            this.means = means;
            this.scales = scales;
            this.pairs = pairs;
            this.classOffsets = classOffsets;
        }
    }

    private static final class PairModel {
        @SuppressWarnings("unused")
        private final int classI;
        @SuppressWarnings("unused")
        private final int classJ;
        private final double[][] supportVectors;
        private final double[] dualCoefficients;
        private final double intercept;
        private final double plattCoefficient;
        private final double plattIntercept;

        private PairModel(int classI, int classJ, double[][] supportVectors,
                          double[] dualCoefficients, double intercept,
                          double plattCoefficient, double plattIntercept) {
            this.classI = classI;
            this.classJ = classJ;
            this.supportVectors = supportVectors;
            this.dualCoefficients = dualCoefficients;
            this.intercept = intercept;
            this.plattCoefficient = plattCoefficient;
            this.plattIntercept = plattIntercept;
        }
    }
}
