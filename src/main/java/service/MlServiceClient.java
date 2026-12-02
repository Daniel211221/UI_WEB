package service;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Locale;
import java.util.Set;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * HTTP adapter for the current Python Sentiment V2 microservice.
 * Behavior SVM K5 is intentionally Java-only and is not sent to the legacy V4D API.
 */
public final class MlServiceClient {
    private static final Logger LOGGER = Logger.getLogger(MlServiceClient.class.getName());
    public static final String DEFAULT_BASE_URL = "http://127.0.0.1:8000";
    public static final Duration DEFAULT_TIMEOUT = Duration.ofMillis(800);
    public static final String SENTIMENT_V2_VERSION = "svm-vietnamese-binary-word-tfidf-exp1-20261119";
    public static final String SENTIMENT_V2_SHA256 = "8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312";

    private static final int FAILURE_THRESHOLD = 3;
    private static final long OPEN_DURATION_MS = 30_000L;
    private static volatile MlServiceClient instance;

    public enum Mode { OFF, PRIMARY }

    private final HttpClient httpClient;
    private final Gson gson = new Gson();
    private final String baseUrl;
    private final Duration timeout;
    private final Mode mode;

    private final AtomicInteger consecutiveFailures = new AtomicInteger();
    private final AtomicLong circuitOpenedAt = new AtomicLong();
    private final AtomicBoolean circuitOpen = new AtomicBoolean();
    private final AtomicBoolean halfOpenProbeInFlight = new AtomicBoolean();

    public record HealthResult(String status, String responseBody) {
        public boolean isHealthy() {
            return "ok".equalsIgnoreCase(status) || "healthy".equalsIgnoreCase(status);
        }
    }

    public record SentimentApiResult(String label, int code, double decisionMargin,
                                     String modelVersion, String modelSha256) { }

    public MlServiceClient() {
        this(resolveBaseUrl(), resolveTimeout(), resolveMode());
    }

    /** Constructor retained for isolated HTTP contract tests. */
    public MlServiceClient(String baseUrl, Duration timeout, boolean enabled) {
        this(baseUrl, timeout, enabled ? Mode.PRIMARY : Mode.OFF);
    }

    public MlServiceClient(String baseUrl, Duration timeout, Mode mode) {
        this.baseUrl = normalizeBaseUrl(baseUrl);
        this.timeout = timeout == null || timeout.isZero() || timeout.isNegative()
                ? DEFAULT_TIMEOUT : timeout;
        this.mode = mode == null ? Mode.OFF : mode;
        this.httpClient = HttpClient.newBuilder()
                .connectTimeout(this.timeout)
                .followRedirects(HttpClient.Redirect.NEVER)
                .build();
    }

    public static MlServiceClient getInstance() {
        MlServiceClient current = instance;
        if (current == null) {
            synchronized (MlServiceClient.class) {
                current = instance;
                if (current == null) {
                    current = new MlServiceClient();
                    instance = current;
                }
            }
        }
        return current;
    }

    public static void setInstanceForTests(MlServiceClient client) {
        synchronized (MlServiceClient.class) {
            instance = client;
        }
    }

    public String getBaseUrl() { return baseUrl; }
    public Duration getTimeout() { return timeout; }
    public Mode getMode() { return mode; }
    public boolean isEnabled() { return mode != Mode.OFF; }
    public boolean isPrimaryModeEnabled() { return mode == Mode.PRIMARY; }

    public boolean isCircuitOpen() {
        if (!circuitOpen.get()) return false;
        if (System.currentTimeMillis() - circuitOpenedAt.get() < OPEN_DURATION_MS) return true;
        // HALF-OPEN permits exactly one in-flight probe. Other callers fail fast.
        return !halfOpenProbeInFlight.compareAndSet(false, true);
    }

    public void resetCircuitBreaker() {
        consecutiveFailures.set(0);
        circuitOpenedAt.set(0L);
        halfOpenProbeInFlight.set(false);
        circuitOpen.set(false);
    }

    public java.util.Optional<HealthResult> healthCheck() {
        if (!isEnabled() || isCircuitOpen()) return java.util.Optional.empty();
        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + "/health"))
                    .timeout(timeout)
                    .header("Accept", "application/json")
                    .GET()
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                recordFailure();
                LOGGER.log(Level.WARNING, "Python ML API /health returned HTTP {0}", response.statusCode());
                return java.util.Optional.empty();
            }
            JsonObject json = JsonParser.parseString(response.body()).getAsJsonObject();
            String status = json.has("status") && !json.get("status").isJsonNull()
                    ? json.get("status").getAsString() : "unknown";
            HealthResult result = new HealthResult(status, response.body());
            if (result.isHealthy()) recordSuccess(); else recordFailure();
            return java.util.Optional.of(result);
        } catch (IOException ex) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Cannot reach Python ML API /health: {0}", ex.getMessage());
            return java.util.Optional.empty();
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            recordFailure();
            LOGGER.log(Level.WARNING, "Interrupted while checking Python ML API /health");
            return java.util.Optional.empty();
        } catch (RuntimeException ex) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Invalid Python ML API /health response: {0}", ex.getMessage());
            return java.util.Optional.empty();
        }
    }

    public java.util.Optional<SentimentApiResult> classifyReview(String text) {
        if (!isEnabled() || text == null || text.isBlank() || isCircuitOpen()) {
            return java.util.Optional.empty();
        }

        JsonObject payload = new JsonObject();
        payload.addProperty("text", text);
        java.util.Optional<JsonObject> response = postJson("/api/classify-review", payload, "sentiment");
        if (response.isEmpty()) return java.util.Optional.empty();

        try {
            JsonObject json = response.get();
            String label = requiredString(json, "label");
            if (!Set.of("POSITIVE", "NEUTRAL", "NEGATIVE").contains(label)) {
                throw new IllegalStateException("API returned an unsupported sentiment label: " + label);
            }
            int expectedCode = switch (label) {
                case "NEGATIVE" -> 0;
                case "POSITIVE" -> 1;
                case "NEUTRAL" -> 2;
                default -> -1;
            };
            int code = json.has("code") && !json.get("code").isJsonNull()
                    ? json.get("code").getAsInt() : -1;
            double margin = json.has("decision_margin") && !json.get("decision_margin").isJsonNull()
                    ? json.get("decision_margin").getAsDouble() : Double.NaN;
            String version = optionalString(json, "model_version", "UNKNOWN");
            String modelSha256 = optionalString(json, "model_sha256", "UNKNOWN");
            if (code != expectedCode || !Double.isFinite(margin) || margin < 0.0) {
                throw new IllegalStateException("API response code/decision_margin is invalid");
            }
            if (!SENTIMENT_V2_VERSION.equals(version)) {
                throw new IllegalStateException("API model version mismatch: " + version);
            }
            if (!SENTIMENT_V2_SHA256.equalsIgnoreCase(modelSha256)) {
                throw new IllegalStateException("API Sentiment V2 artifact SHA-256 mismatch");
            }
            // A transport-level HTTP 200 is not a successful inference until the
            // complete model contract (label/code/margin/version/hash) is valid.
            recordSuccess();
            return java.util.Optional.of(new SentimentApiResult(label, code, margin, version, modelSha256));
        } catch (RuntimeException ex) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Invalid Python Sentiment V2 response: {0}", ex.getMessage());
            return java.util.Optional.empty();
        }
    }

    private java.util.Optional<JsonObject> postJson(String path, JsonObject payload, String task) {
        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(baseUrl + path))
                    .timeout(timeout)
                    .header("Content-Type", "application/json; charset=utf-8")
                    .header("Accept", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(payload)))
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 422 && "sentiment".equals(task)) {
                // The API is reachable and healthy, but the review has no usable V2
                // vocabulary features. Fall back to Java without penalizing the circuit.
                recordSuccess();
                LOGGER.fine("Python Sentiment V2 returned HTTP 422 (no usable V2 features); using Java fallback.");
                return java.util.Optional.empty();
            }
            if (response.statusCode() != 200) {
                recordFailure();
                LOGGER.log(Level.WARNING, "Python ML API {0} returned HTTP {1}",
                        new Object[]{task, response.statusCode()});
                return java.util.Optional.empty();
            }
            JsonObject json = JsonParser.parseString(response.body()).getAsJsonObject();
            // classifyReview() validates the task-specific contract before recording success.
            return java.util.Optional.of(json);
        } catch (IOException ex) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Cannot reach Python ML API {0}: {1}", new Object[]{task, ex.getMessage()});
            return java.util.Optional.empty();
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            recordFailure();
            LOGGER.log(Level.WARNING, "Interrupted during Python ML API {0} request", task);
            return java.util.Optional.empty();
        } catch (RuntimeException ex) {
            recordFailure();
            LOGGER.log(Level.WARNING, "Invalid Python ML API {0} response: {1}", new Object[]{task, ex.getMessage()});
            return java.util.Optional.empty();
        }
    }

    private void recordSuccess() {
        consecutiveFailures.set(0);
        circuitOpenedAt.set(0L);
        halfOpenProbeInFlight.set(false);
        circuitOpen.set(false);
    }

    private void recordFailure() {
        long now = System.currentTimeMillis();
        if (circuitOpen.get()) {
            circuitOpenedAt.set(now);
            halfOpenProbeInFlight.set(false);
            LOGGER.warning("Python ML API half-open probe failed; circuit remains OPEN for another 30 seconds.");
            return;
        }
        int failures = consecutiveFailures.incrementAndGet();
        if (failures >= FAILURE_THRESHOLD && circuitOpen.compareAndSet(false, true)) {
            circuitOpenedAt.set(now);
            halfOpenProbeInFlight.set(false);
            LOGGER.warning("Python ML API circuit breaker OPEN for 30 seconds after 3 consecutive failures.");
        }
    }

    private static String requiredString(JsonObject json, String key) {
        if (!json.has(key) || json.get(key).isJsonNull() || json.get(key).getAsString().isBlank()) {
            throw new IllegalStateException("API response is missing required field '" + key + "'");
        }
        return json.get(key).getAsString();
    }

    private static String optionalString(JsonObject json, String key, String fallback) {
        return json.has(key) && !json.get(key).isJsonNull() ? json.get(key).getAsString() : fallback;
    }

    private static String normalizeBaseUrl(String value) {
        String candidate = value == null || value.isBlank() ? DEFAULT_BASE_URL : value.trim();
        while (candidate.endsWith("/")) candidate = candidate.substring(0, candidate.length() - 1);
        URI uri = URI.create(candidate);
        if (!"http".equalsIgnoreCase(uri.getScheme()) && !"https".equalsIgnoreCase(uri.getScheme())) {
            throw new IllegalArgumentException("ML_SERVICE_BASE_URL must use http or https");
        }
        if (uri.getHost() == null) throw new IllegalArgumentException("ML_SERVICE_BASE_URL must contain a valid host");
        return candidate;
    }

    private static String resolveBaseUrl() {
        return readSetting("ML_SERVICE_BASE_URL", "ml.service.base.url",
                readSetting("ML_SERVICE_URL", "ml.service.url", DEFAULT_BASE_URL));
    }

    private static Duration resolveTimeout() {
        String raw = readSetting("ML_SERVICE_TIMEOUT_MS", "ml.service.timeout.ms", "800");
        try {
            long millis = Long.parseLong(raw);
            return millis > 0 && millis <= 10_000 ? Duration.ofMillis(millis) : DEFAULT_TIMEOUT;
        } catch (NumberFormatException ex) {
            return DEFAULT_TIMEOUT;
        }
    }

    private static Mode resolveMode() {
        String raw = readSetting("ML_SERVICE_MODE", "ml.service.mode", "PRIMARY")
                .trim().toUpperCase(Locale.ROOT);
        try {
            return Mode.valueOf(raw);
        } catch (IllegalArgumentException ex) {
            LOGGER.warning("Unknown ML_SERVICE_MODE='" + raw + "'; falling back to OFF.");
            return Mode.OFF;
        }
    }

    private static String readSetting(String envName, String propertyName, String fallback) {
        String value = System.getenv(envName);
        if (value == null || value.isBlank()) value = System.getProperty(propertyName);
        return value == null || value.isBlank() ? fallback : value.trim();
    }
}
