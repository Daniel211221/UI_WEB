package service;

import com.google.gson.Gson;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.zip.GZIPInputStream;
import model.SentimentPrediction;

/**
 * Suy luận Linear SVM ngay trong Java từ trọng số được huấn luyện ngoại tuyến.
 * Không cần chạy thêm Python khi deploy website.
 */
public final class SentimentService {
    private static final Logger LOGGER = Logger.getLogger(SentimentService.class.getName());
    private static final String MODEL_RESOURCE = "/models/sentiment_svm_v1.json.gz";

    private static final Pattern URL_PATTERN = Pattern.compile("https?://\\S+|www\\.\\S+", Pattern.CASE_INSENSITIVE);
    private static final Pattern HTML_PATTERN = Pattern.compile("<[^>]+>");
    private static final Pattern POSITIVE_EMOJI = Pattern.compile("[😍🥰😊😁👍❤💯👌]");
    private static final Pattern NEGATIVE_EMOJI = Pattern.compile("[😡🤬😞😢😭👎💔]");
    private static final Pattern TOKEN_PATTERN = Pattern.compile("(?U)\\b\\w+\\b");
    private static final Pattern REPEATED_LETTER = Pattern.compile("(\\p{L})\\1{2,}", Pattern.UNICODE_CASE);

    private static final Map<String, String> TOKEN_NORMALIZATION = Map.ofEntries(
            Map.entry("k", "không"),
            Map.entry("ko", "không"),
            Map.entry("khum", "không"),
            Map.entry("hok", "không"),
            Map.entry("hong", "không"),
            Map.entry("hông", "không"),
            Map.entry("sp", "sảnphẩm"),
            Map.entry("đt", "điệnthoại"),
            Map.entry("dt", "điệnthoại"),
            Map.entry("nv", "nhânviên"),
            Map.entry("bh", "bảohành"),
            Map.entry("oke", "ok"),
            Map.entry("oki", "ok")
    );

    private final SentimentModel model;
    private final String loadError;

    private SentimentService() {
        SentimentModel loadedModel = null;
        String error = null;

        try (InputStream raw = SentimentService.class.getResourceAsStream(MODEL_RESOURCE)) {
            if (raw == null) {
                throw new IOException("Không tìm thấy " + MODEL_RESOURCE);
            }
            try (GZIPInputStream gzip = new GZIPInputStream(raw);
                 InputStreamReader reader = new InputStreamReader(gzip, StandardCharsets.UTF_8)) {
                loadedModel = new Gson().fromJson(reader, SentimentModel.class);
                if (loadedModel == null) {
                    throw new IOException("Nội dung model rỗng");
                }
                loadedModel.validate();
            }
        } catch (IOException | RuntimeException ex) {
            error = ex.getMessage();
            LOGGER.log(Level.SEVERE, "Không thể tải mô hình phân tích cảm xúc: {0}", error);
        }

        model = loadedModel;
        loadError = error;
    }

    private static class Holder {
        private static final SentimentService INSTANCE = new SentimentService();
    }

    public static SentimentService getInstance() {
        return Holder.INSTANCE;
    }

    public boolean isAvailable() {
        return model != null;
    }

    public String getLoadError() {
        return loadError;
    }

    public String getModelVersion() {
        return model == null ? null : model.getVersion();
    }

    public Optional<SentimentPrediction> predict(String text) {
        if (model == null || text == null || text.isBlank()) {
            return Optional.empty();
        }

        List<String> tokens = tokenize(text);
        if (tokens.isEmpty()) {
            return Optional.empty();
        }

        Map<Integer, Integer> termFrequency = new HashMap<>();
        for (int i = 0; i < tokens.size(); i++) {
            addTerm(tokens.get(i), termFrequency);
            if (i > 0) {
                addTerm(tokens.get(i - 1) + " " + tokens.get(i), termFrequency);
            }
        }

        if (termFrequency.isEmpty()) {
            return Optional.empty();
        }

        Map<Integer, Double> tfIdf = new HashMap<>();
        double normSquared = 0.0;
        for (Map.Entry<Integer, Integer> entry : termFrequency.entrySet()) {
            int index = entry.getKey();
            double sublinearTf = 1.0 + Math.log(entry.getValue());
            double value = sublinearTf * model.getIdf()[index];
            tfIdf.put(index, value);
            normSquared += value * value;
        }

        double norm = Math.sqrt(normSquared);
        if (norm == 0.0) {
            return Optional.empty();
        }

        double[] scores = new double[model.getClasses().size()];
        for (int classIndex = 0; classIndex < scores.length; classIndex++) {
            double score = model.getIntercept()[classIndex];
            double[] classWeights = model.getWeights()[classIndex];
            for (Map.Entry<Integer, Double> entry : tfIdf.entrySet()) {
                score += classWeights[entry.getKey()] * (entry.getValue() / norm);
            }
            scores[classIndex] = score;
        }

        int bestIndex = 0;
        int secondIndex = scores.length > 1 ? 1 : 0;
        if (scores.length > 1 && scores[secondIndex] > scores[bestIndex]) {
            int temp = bestIndex;
            bestIndex = secondIndex;
            secondIndex = temp;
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
        return Optional.of(new SentimentPrediction(
                model.getClasses().get(bestIndex),
                margin,
                model.getVersion()
        ));
    }

    private void addTerm(String term, Map<Integer, Integer> termFrequency) {
        Integer index = model.getVocabulary().get(term);
        if (index != null) {
            termFrequency.merge(index, 1, Integer::sum);
        }
    }

    static List<String> tokenize(String rawText) {
        String normalized = Normalizer.normalize(rawText, Normalizer.Form.NFKC)
                .toLowerCase(Locale.ROOT);
        normalized = URL_PATTERN.matcher(normalized).replaceAll(" url ");
        normalized = HTML_PATTERN.matcher(normalized).replaceAll(" ");
        normalized = POSITIVE_EMOJI.matcher(normalized).replaceAll(" emopos ");
        normalized = NEGATIVE_EMOJI.matcher(normalized).replaceAll(" emoneg ");

        List<String> tokens = new ArrayList<>();
        Matcher matcher = TOKEN_PATTERN.matcher(normalized);
        while (matcher.find()) {
            String token = REPEATED_LETTER.matcher(matcher.group()).replaceAll("$1$1");
            tokens.add(TOKEN_NORMALIZATION.getOrDefault(token, token));
        }
        return tokens;
    }
}
