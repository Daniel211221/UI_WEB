package service;

import com.google.gson.Gson;
import model.SentimentPrediction;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.zip.GZIPInputStream;

/**
 * Drop-in Java inference service for the existing website.
 * V2 Binary Word TF-IDF is attempted first (enabled by default); on load or
 * inference failure the exact original website V1 artifact is used.
 * No Python service, HTTP call, extra Maven dependency, or Behavior-SVM change.
 */
public final class SentimentService {
    private static final Logger LOGGER = Logger.getLogger(SentimentService.class.getName());
    private static final String V2_RESOURCE = "/models/sentiment_svm_v2_candidate.json.gz";
    private static final String V1_RESOURCE = "/models/sentiment_svm_v1.json.gz";

    private static final Pattern URL_PATTERN = Pattern.compile("https?://\\S+|www\\.\\S+", Pattern.CASE_INSENSITIVE);
    private static final Pattern HTML_PATTERN = Pattern.compile("<[^>]+>");
    private static final Pattern POSITIVE_EMOJI = Pattern.compile("[😍🥰😊😁👍❤💯👌]");
    private static final Pattern NEGATIVE_EMOJI = Pattern.compile("[😡🤬😞😢😭👎💔]");
    private static final Pattern TOKEN_PATTERN = Pattern.compile("(?U)\\b\\w+\\b");
    private static final Pattern REPEATED_LETTER = Pattern.compile("(\\p{L})\\1{2,}", Pattern.UNICODE_CASE);

    // Kept identical to the V1 training/inference aliases.
    private static final Map<String, String> TOKEN_NORMALIZATION_V1 = Map.ofEntries(
            Map.entry("k", "không"), Map.entry("ko", "không"), Map.entry("khum", "không"),
            Map.entry("hok", "không"), Map.entry("hong", "không"), Map.entry("hông", "không"),
            Map.entry("sp", "sảnphẩm"), Map.entry("đt", "điệnthoại"), Map.entry("dt", "điệnthoại"),
            Map.entry("nv", "nhânviên"), Map.entry("bh", "bảohành"),
            Map.entry("oke", "ok"), Map.entry("oki", "ok")
    );

    // Extended aliases used by the V2 candidate training pipeline.
    private static final Map<String, String> TOKEN_NORMALIZATION_V2 = Map.ofEntries(
            Map.entry("k", "không"), Map.entry("ko", "không"), Map.entry("khum", "không"),
            Map.entry("hok", "không"), Map.entry("hong", "không"), Map.entry("hông", "không"),
            Map.entry("sp", "sảnphẩm"), Map.entry("đt", "điệnthoại"), Map.entry("dt", "điệnthoại"),
            Map.entry("nv", "nhânviên"), Map.entry("bh", "bảohành"),
            Map.entry("oke", "ok"), Map.entry("oki", "ok"),
            Map.entry("dc", "được"), Map.entry("đc", "được"),
            Map.entry("bthg", "bìnhthường"), Map.entry("mik", "mình"),
            Map.entry("mn", "mọingười"), Map.entry("cx", "cũng"), Map.entry("thik", "thích"),
            Map.entry("thx", "cảmơn"), Map.entry("thanks", "cảmơn"), Map.entry("tks", "cảmơn"),
            Map.entry("thui", "thôi")
    );

    private final SentimentModel v2Model;
    private final SentimentModel v1Model;
    private final String v2LoadError;
    private final String v1LoadError;
    private final boolean v2Enabled;
    private final AtomicBoolean v2RuntimeDisabled = new AtomicBoolean(false);

    private SentimentService() {
        this.v2Enabled = configuredV2Enabled();
        SentimentModel v2 = null;
        SentimentModel v1 = null;
        String v2Error = null;
        String v1Error = null;
        try {
            v2 = loadModel(V2_RESOURCE);
        } catch (IOException | RuntimeException ex) {
            v2Error = safeError(ex);
            LOGGER.log(Level.WARNING, "Không tải được candidate V2; sẽ dùng V1 nếu có. Lỗi: {0}", ex.getClass().getSimpleName());
        }
        try {
            v1 = loadModel(V1_RESOURCE);
        } catch (IOException | RuntimeException ex) {
            v1Error = safeError(ex);
            LOGGER.log(Level.SEVERE, "Không tải được fallback V1. Lỗi: {0}", ex.getClass().getSimpleName());
        }
        this.v2Model = v2;
        this.v1Model = v1;
        this.v2LoadError = v2Error;
        this.v1LoadError = v1Error;
    }

    private static String safeError(Exception ex) {
        String message = ex.getMessage();
        if (message == null || message.isBlank()) return ex.getClass().getSimpleName();
        // Resource/model errors only; never include review content.
        return ex.getClass().getSimpleName() + ": " + message;
    }

    private static class Holder {
        private static final SentimentService INSTANCE = new SentimentService();
    }

    public static SentimentService getInstance() { return Holder.INSTANCE; }

    public boolean isAvailable() { return (v2Enabled && v2Model != null) || v1Model != null; }

    public String getLoadError() {
        if (!isAvailable()) return "Không tải được cả model V2 lẫn V1. V2=" + v2LoadError + "; V1=" + v1LoadError;
        return v2LoadError;
    }

    public String getModelVersion() {
        SentimentModel active = activeModel();
        return active == null ? null : active.getVersion();
    }

    public String getLoadedResource() {
        return activeIsV2() ? V2_RESOURCE : (v1Model == null ? null : V1_RESOURCE);
    }

    public String getInferenceMode() {
        if (activeIsV2()) return "JAVA_V2_BINARY_TFIDF";
        if (v2Enabled && (v2Model == null || v2RuntimeDisabled.get())) return "JAVA_V1_FALLBACK";
        return "JAVA_V1";
    }

    public Optional<SentimentPrediction> predict(String text) {
        if (text == null || text.isBlank()) return Optional.empty();

        if (v2Enabled && v2Model != null && !v2RuntimeDisabled.get()) {
            try {
                Optional<SentimentPrediction> prediction = predictWithModel(v2Model, text);
                if (prediction.isPresent()) return prediction;
                // If the candidate has no usable feature for this input, retry the legacy model.
            } catch (RuntimeException ex) {
                v2RuntimeDisabled.set(true);
                LOGGER.log(Level.SEVERE,
                        "Candidate Sentiment V2 gặp lỗi suy luận; chuyển sang V1. Lỗi: {0}",
                        ex.getClass().getSimpleName());
            }
        }

        if (v1Model != null) {
            try {
                return predictWithModel(v1Model, text);
            } catch (RuntimeException ex) {
                LOGGER.log(Level.SEVERE, "Sentiment V1 fallback gặp lỗi suy luận. Lỗi: {0}",
                        ex.getClass().getSimpleName());
            }
        }
        return Optional.empty();
    }

    private SentimentModel activeModel() {
        return activeIsV2() ? v2Model : v1Model;
    }

    private boolean activeIsV2() {
        return v2Enabled && v2Model != null && !v2RuntimeDisabled.get();
    }

    private Optional<SentimentPrediction> predictWithModel(SentimentModel model, String text) {
        boolean v2 = model.isV2FeatureMode();
        List<String> tokens = tokenize(text, v2);
        if (tokens.isEmpty()) return Optional.empty();

        Map<Integer, Integer> termFrequency = new TreeMap<>();
        for (int i = 0; i < tokens.size(); i++) {
            addTerm(model, v2 ? "w:" + tokens.get(i) : tokens.get(i), termFrequency);
            if (i > 0) {
                String bigram = tokens.get(i - 1) + " " + tokens.get(i);
                addTerm(model, v2 ? "w:" + bigram : bigram, termFrequency);
            }
            if (v2 && model.getWordNgramMax() >= 3 && i > 1) {
                String trigram = tokens.get(i - 2) + " " + tokens.get(i - 1) + " " + tokens.get(i);
                addTerm(model, "w:" + trigram, termFrequency);
            }
            if (v2 && model.hasCharacterFeatures()) {
                addCharacterNgrams(model, tokens.get(i), "c:", termFrequency);
                addCharacterNgrams(model, foldDiacritics(tokens.get(i)), "f:", termFrequency);
            }
        }
        if (termFrequency.isEmpty()) return Optional.empty();

        Map<Integer, Double> tfIdf = new TreeMap<>();
        double normSquared = 0.0;
        for (Map.Entry<Integer, Integer> entry : termFrequency.entrySet()) {
            int index = entry.getKey();
            double tf = model.isBinaryTf() ? 1.0 : 1.0 + Math.log(entry.getValue());
            double value = tf * model.getIdf()[index];
            tfIdf.put(index, value);
            normSquared += value * value;
        }
        double norm = Math.sqrt(normSquared);
        if (norm == 0.0) return Optional.empty();

        double[] scores = new double[model.getClasses().size()];
        for (int classIndex = 0; classIndex < scores.length; classIndex++) {
            double score = model.getIntercept()[classIndex];
            double[] classWeights = model.getWeights()[classIndex];
            for (Map.Entry<Integer, Double> entry : tfIdf.entrySet()) {
                score += classWeights[entry.getKey()] * (entry.getValue() / norm);
            }
            double[] offsets = model.getDecisionOffsets();
            if (offsets != null) score += offsets[classIndex];
            scores[classIndex] = score;
        }

        int bestIndex = 0;
        int secondIndex = scores.length > 1 ? 1 : 0;
        if (scores.length > 1 && scores[secondIndex] > scores[bestIndex]) {
            int swap = bestIndex;
            bestIndex = secondIndex;
            secondIndex = swap;
        }
        for (int i = 2; i < scores.length; i++) {
            if (scores[i] > scores[bestIndex]) {
                secondIndex = bestIndex;
                bestIndex = i;
            } else if (scores[i] > scores[secondIndex]) {
                secondIndex = i;
            }
        }
        double margin = scores[bestIndex] - scores[secondIndex];
        return Optional.of(new SentimentPrediction(model.getClasses().get(bestIndex), margin, model.getVersion()));
    }

    private static void addTerm(SentimentModel model, String term, Map<Integer, Integer> tf) {
        Integer index = model.getVocabulary().get(term);
        if (index != null) tf.merge(index, 1, Integer::sum);
    }

    private static void addCharacterNgrams(SentimentModel model, String token, String prefix,
                                           Map<Integer, Integer> termFrequency) {
        int[] points = (" " + token + " ").codePoints().toArray();
        for (int n = 3; n <= 5 && n <= points.length; n++) {
            for (int start = 0; start + n <= points.length; start++) {
                addTerm(model, prefix + new String(points, start, n), termFrequency);
            }
        }
    }

    static List<String> tokenize(String rawText, boolean v2) {
        String normalized = Normalizer.normalize(rawText, Normalizer.Form.NFKC).toLowerCase(Locale.ROOT);
        normalized = URL_PATTERN.matcher(normalized).replaceAll(" url ");
        normalized = HTML_PATTERN.matcher(normalized).replaceAll(" ");
        normalized = POSITIVE_EMOJI.matcher(normalized).replaceAll(" emopos ");
        normalized = NEGATIVE_EMOJI.matcher(normalized).replaceAll(" emoneg ");
        Map<String, String> aliases = v2 ? TOKEN_NORMALIZATION_V2 : TOKEN_NORMALIZATION_V1;
        List<String> tokens = new ArrayList<>();
        Matcher matcher = TOKEN_PATTERN.matcher(normalized);
        while (matcher.find()) {
            String token = REPEATED_LETTER.matcher(matcher.group()).replaceAll("$1$1");
            tokens.add(aliases.getOrDefault(token, token));
        }
        return tokens;
    }

    private static String foldDiacritics(String token) {
        String decomposed = Normalizer.normalize(token.replace('đ', 'd').replace('Đ', 'D'), Normalizer.Form.NFD);
        return decomposed.replaceAll("\\p{Mn}+", "");
    }

    private static SentimentModel loadModel(String resource) throws IOException {
        try (InputStream raw = SentimentService.class.getResourceAsStream(resource)) {
            if (raw == null) throw new IOException("Không tìm thấy model resource " + resource);
            try (GZIPInputStream gzip = new GZIPInputStream(raw);
                 InputStreamReader reader = new InputStreamReader(gzip, StandardCharsets.UTF_8)) {
                SentimentModel model = new Gson().fromJson(reader, SentimentModel.class);
                if (model == null) throw new IOException("Model JSON rỗng: " + resource);
                model.validate();
                return model;
            }
        }
    }

    private static boolean configuredV2Enabled() {
        String value = System.getProperty("sentiment.model.v2.enabled");
        if (value == null || value.isBlank()) value = System.getenv("SENTIMENT_MODEL_V2_ENABLED");
        // V2 is the prepared candidate default for this integration package.
        // Set false to force the original in-website V1 artifact.
        return value == null || value.isBlank() || Boolean.parseBoolean(value.trim());
    }
}
