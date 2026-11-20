package service;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import model.BehaviorFeatures;
import model.BehaviorPrediction;
import model.SentimentPrediction;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpTimeoutException;
import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * HTTP Client giao tiếp với ML Service Python theo tiêu chuẩn Kế hoạch v2.0:
 * - Đặt phẳng trong package service/
 * - Cấu hình linh hoạt: URL, timeout cấu hình được (ml.service.timeout.ms), công tắc bật/tắt (ml.service.enabled)
 * - Cơ chế Circuit Breaker (ngắt tạm thời 30s sau 3 lần lỗi liên tiếp để không làm chậm request)
 * - Đọc đúng model_version thật từ API, không tự điền giả định
 */
public class MlServiceClient {
    private static final Logger LOGGER = Logger.getLogger(MlServiceClient.class.getName());

    public static final String DEFAULT_BASE_URL = "http://127.0.0.1:8000";
    public static final long DEFAULT_TIMEOUT_MS = 800L; // 800 ms theo Kế hoạch v2.0
    public static final int FAILURE_THRESHOLD = 3;
    public static final long OPEN_DURATION_MS = 30000L;

    private static volatile MlServiceClient instance;

    private final HttpClient httpClient;
    private final Gson gson;
    private final String baseUrl;
    private final Duration timeout;
    private final Duration reviewTimeout;
    private final Duration behaviorTimeout;
    private final boolean enabled;

    // Circuit Breaker state
    private final AtomicInteger consecutiveFailures = new AtomicInteger(0);
    private final AtomicLong lastFailureTime = new AtomicLong(0L);
    private final AtomicBoolean circuitOpen = new AtomicBoolean(false);

    public MlServiceClient() {
        this(resolveBaseUrl(), resolveReviewTimeout(), resolveBehaviorTimeout(), resolveEnabled());
    }

    public MlServiceClient(String baseUrl, Duration timeout, boolean enabled) {
        this(baseUrl, timeout, timeout, enabled);
    }

    public MlServiceClient(String baseUrl, Duration reviewTimeout, Duration behaviorTimeout, boolean enabled) {
        this.baseUrl = baseUrl == null ? DEFAULT_BASE_URL : baseUrl.replaceAll("/+$", "");
        this.reviewTimeout = reviewTimeout == null ? Duration.ofMillis(DEFAULT_TIMEOUT_MS) : reviewTimeout;
        this.behaviorTimeout = behaviorTimeout == null ? Duration.ofMillis(DEFAULT_TIMEOUT_MS) : behaviorTimeout;
        this.timeout = this.reviewTimeout; // fallback / backward compatibility
        this.enabled = enabled;
        Duration maxTimeout = this.reviewTimeout.compareTo(this.behaviorTimeout) >= 0 ? this.reviewTimeout : this.behaviorTimeout;
        this.httpClient = HttpClient.newBuilder()
                .connectTimeout(maxTimeout)
                .build();
        this.gson = new Gson();
    }

    public static MlServiceClient getInstance() {
        if (instance == null) {
            synchronized (MlServiceClient.class) {
                if (instance == null) {
                    instance = new MlServiceClient();
                }
            }
        }
        return instance;
    }

    /**
     * Cho phép reset instance phục vụ unit test.
     */
    public static void setInstance(MlServiceClient newInstance) {
        synchronized (MlServiceClient.class) {
            instance = newInstance;
        }
    }

    private static String resolveBaseUrl() {
        String env = System.getenv("ML_SERVICE_URL");
        if (env == null || env.isBlank()) {
            env = System.getenv("ML_SERVICE_BASE_URL");
        }
        if (env != null && !env.isBlank()) return env.trim();
        String prop = System.getProperty("ml.service.url");
        if (prop == null || prop.isBlank()) {
            prop = System.getProperty("ml.service.base.url");
        }
        if (prop != null && !prop.isBlank()) return prop.trim();
        return DEFAULT_BASE_URL;
    }

    private static Duration resolveTimeout() {
        String env = System.getenv("ML_SERVICE_TIMEOUT_MS");
        if (env != null && !env.isBlank()) {
            try { return Duration.ofMillis(Long.parseLong(env.trim())); } catch (NumberFormatException ignored) {}
        }
        String prop = System.getProperty("ml.service.timeout.ms");
        if (prop != null && !prop.isBlank()) {
            try { return Duration.ofMillis(Long.parseLong(prop.trim())); } catch (NumberFormatException ignored) {}
        }
        return Duration.ofMillis(DEFAULT_TIMEOUT_MS);
    }

    private static Duration resolveReviewTimeout() {
        String env = System.getenv("ML_SERVICE_REVIEW_TIMEOUT_MS");
        if (env != null && !env.isBlank()) {
            try { return Duration.ofMillis(Long.parseLong(env.trim())); } catch (NumberFormatException ignored) {}
        }
        String prop = System.getProperty("ml.service.review.timeout.ms");
        if (prop != null && !prop.isBlank()) {
            try { return Duration.ofMillis(Long.parseLong(prop.trim())); } catch (NumberFormatException ignored) {}
        }
        return resolveTimeout();
    }

    private static Duration resolveBehaviorTimeout() {
        String env = System.getenv("ML_SERVICE_BEHAVIOR_TIMEOUT_MS");
        if (env != null && !env.isBlank()) {
            try { return Duration.ofMillis(Long.parseLong(env.trim())); } catch (NumberFormatException ignored) {}
        }
        String prop = System.getProperty("ml.service.behavior.timeout.ms");
        if (prop != null && !prop.isBlank()) {
            try { return Duration.ofMillis(Long.parseLong(prop.trim())); } catch (NumberFormatException ignored) {}
        }
        return resolveTimeout();
    }

    private static boolean resolveEnabled() {
        String env = System.getenv("ML_SERVICE_ENABLED");
        if (env != null && !env.isBlank()) return Boolean.parseBoolean(env.trim());
        String prop = System.getProperty("ml.service.enabled");
        if (prop != null && !prop.isBlank()) return Boolean.parseBoolean(prop.trim());
        return false; // Mặc định TẮT theo Kế hoạch v2.0 (bật khi cấu hình biến môi trường hoặc system property)
    }

    public String getBaseUrl() { return baseUrl; }
    public Duration getTimeout() { return timeout; }
    public Duration getReviewTimeout() { return reviewTimeout; }
    public Duration getBehaviorTimeout() { return behaviorTimeout; }
    public boolean isEnabled() { return enabled; }

    public boolean isCircuitOpen() {
        if (!circuitOpen.get()) return false;
        long now = System.currentTimeMillis();
        if (now - lastFailureTime.get() > OPEN_DURATION_MS) {
            return false; // Half-open: cho phép thử lại
        }
        return true; // Vẫn đang trong thời gian ngắt tạm 30s
    }

    public void recordSuccess() {
        consecutiveFailures.set(0);
        circuitOpen.set(false);
    }

    public void recordFailure() {
        int fails = consecutiveFailures.incrementAndGet();
        lastFailureTime.set(System.currentTimeMillis());
        if (fails >= FAILURE_THRESHOLD) {
            circuitOpen.set(true);
            LOGGER.log(Level.WARNING,
                    "ML Service Circuit Breaker kích hoạt OPEN: {0} lần lỗi liên tiếp. Ngắt tạm 30s để không làm chậm web.",
                    fails);
        }
    }

    public void resetCircuitBreaker() {
        consecutiveFailures.set(0);
        lastFailureTime.set(0L);
        circuitOpen.set(false);
    }

    public boolean isHealthy() {
        if (!enabled || isCircuitOpen()) return false;
        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/health"))
                    .timeout(Duration.ofMillis(1000))
                    .GET()
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            boolean ok = response.statusCode() == 200;
            if (ok) recordSuccess(); else recordFailure();
            return ok;
        } catch (Exception e) {
            recordFailure();
            return false;
        }
    }

    public Optional<SentimentPrediction> classifyReview(String text) {
        if (!enabled || text == null || text.isBlank() || isCircuitOpen()) {
            return Optional.empty();
        }

        try {
            Map<String, String> payload = Map.of("text", text);
            String jsonBody = gson.toJson(payload);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/api/classify-review"))
                    .timeout(reviewTimeout)
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(jsonBody))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() == 200) {
                recordSuccess();
                JsonObject json = JsonParser.parseString(response.body()).getAsJsonObject();
                String label = json.get("label").getAsString();
                double decisionMargin = json.has("decision_margin") ? json.get("decision_margin").getAsDouble() : 0.0;
                String modelVersion = json.has("model_version") && !json.get("model_version").isJsonNull()
                        ? json.get("model_version").getAsString() : "UNKNOWN";

                return Optional.of(new SentimentPrediction(label, decisionMargin, modelVersion));
            } else {
                recordFailure();
                LOGGER.log(Level.WARNING, "ML Service classify-review trả về HTTP {0}: {1}",
                        new Object[]{response.statusCode(), response.body()});
                return Optional.empty();
            }
        } catch (HttpTimeoutException te) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Timeout khi gọi ML Service classify-review ({0} ms)", reviewTimeout.toMillis());
            return Optional.empty();
        } catch (IOException | InterruptedException e) {
            if (e instanceof InterruptedException) Thread.currentThread().interrupt();
            recordFailure();
            LOGGER.log(Level.WARNING, "Lỗi kết nối ML Service classify-review: {0}", e.getMessage());
            return Optional.empty();
        }
    }

    public Optional<BehaviorPrediction> predictBehavior(BehaviorFeatures f) {
        if (!enabled || f == null || isCircuitOpen()) {
            return Optional.empty();
        }

        try {
            Map<String, Object> featureMap = new HashMap<>();
            featureMap.put("duration_sec", f.getDurationSec());
            featureMap.put("event_count", f.getEventCount());
            featureMap.put("view_count", f.getViewCount());
            featureMap.put("addtocart_count", f.getAddToCartCount());
            featureMap.put("unique_items", f.getUniqueItems());
            featureMap.put("unique_view_items", f.getUniqueViewItems());
            featureMap.put("unique_cart_items", f.getUniqueCartItems());
            featureMap.put("time_to_first_cart_sec", f.getTimeToFirstCartSec());
            featureMap.put("views_after_first_cart", f.getViewsAfterFirstCart());
            featureMap.put("time_since_first_cart_sec", f.getTimeSinceFirstCartSec());
            featureMap.put("last_event_is_cart", f.getLastEventIsCart());
            featureMap.put("mean_gap_sec", f.getMeanGapSec());
            featureMap.put("max_gap_sec", f.getMaxGapSec());
            featureMap.put("weekend", f.getWeekend());
            featureMap.put("is_returning", f.getReturning());
            featureMap.put("cart_event_ratio", f.getCartEventRatio());
            featureMap.put("cart_repeat_count", f.getCartRepeatCount());

            Map<String, Object> rootPayload = Map.of("features", featureMap);
            String jsonBody = gson.toJson(rootPayload);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/api/predict-behavior"))
                    .timeout(behaviorTimeout)
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(jsonBody))
                    .build();

            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() == 200) {
                recordSuccess();
                JsonObject json = JsonParser.parseString(response.body()).getAsJsonObject();
                String label = json.get("label").getAsString();
                String modelVersion = json.has("model_version") && !json.get("model_version").isJsonNull()
                        ? json.get("model_version").getAsString() : "UNKNOWN";

                int[] votes = new int[0];
                if (json.has("votes") && json.get("votes").isJsonArray()) {
                    JsonArray arr = json.getAsJsonArray("votes");
                    votes = new int[arr.size()];
                    for (int i = 0; i < arr.size(); i++) votes[i] = arr.get(i).getAsInt();
                }

                double[] decisionValues = new double[0];
                if (json.has("decision_values") && json.get("decision_values").isJsonArray()) {
                    JsonArray arr = json.getAsJsonArray("decision_values");
                    decisionValues = new double[arr.size()];
                    for (int i = 0; i < arr.size(); i++) decisionValues[i] = arr.get(i).getAsDouble();
                }

                return Optional.of(new BehaviorPrediction(label, votes, decisionValues, modelVersion, "PYTHON_API"));
            } else {
                recordFailure();
                LOGGER.log(Level.WARNING, "ML Service predict-behavior trả về HTTP {0}: {1}",
                        new Object[]{response.statusCode(), response.body()});
                return Optional.empty();
            }
        } catch (HttpTimeoutException te) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Timeout khi gọi ML Service predict-behavior ({0} ms)", behaviorTimeout.toMillis());
            return Optional.empty();
        } catch (IOException | InterruptedException e) {
            if (e instanceof InterruptedException) Thread.currentThread().interrupt();
            recordFailure();
            LOGGER.log(Level.WARNING, "Lỗi kết nối ML Service predict-behavior: {0}", e.getMessage());
            return Optional.empty();
        }
    }
}
