package service;

import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

import static org.junit.jupiter.api.Assertions.*;

class MlServiceClientTest {
    private static HttpServer server;
    private static String baseUrl;

    @BeforeAll
    static void startServer() throws IOException {
        server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        baseUrl = "http://127.0.0.1:" + server.getAddress().getPort();

        server.createContext("/health", exchange -> writeJson(exchange, 200,
                "{\"status\":\"ok\",\"models\":{\"sentiment\":{\"version\":\""
                        + MlServiceClient.SENTIMENT_V2_VERSION
                        + "\",\"runtime\":\"PYTHON_FASTAPI\",\"sha256\":\""
                        + MlServiceClient.SENTIMENT_V2_SHA256
                        + "\"},\"behavior\":{\"runtime\":\"JAVA_IN_JVM\"}}}"));

        server.createContext("/api/classify-review", exchange -> writeJson(exchange, 200,
                "{\"label\":\"POSITIVE\",\"code\":1,\"decision_margin\":1.25,\"scores\":{},\"model_version\":\""
                        + MlServiceClient.SENTIMENT_V2_VERSION + "\",\"model_sha256\":\""
                        + MlServiceClient.SENTIMENT_V2_SHA256
                        + "\",\"inference_source\":\"PYTHON_API\"}"));

        server.createContext("/error/api/classify-review", exchange ->
                writeJson(exchange, 503, "{\"detail\":\"model unavailable\"}"));

        server.createContext("/no-feature/api/classify-review", exchange ->
                writeJson(exchange, 422, "{\"detail\":\"no usable V2 vocabulary features\"}"));

        server.createContext("/wrong-version/api/classify-review", exchange -> writeJson(exchange, 200,
                "{\"label\":\"POSITIVE\",\"code\":1,\"decision_margin\":1.25,\"scores\":{},\"model_version\":\"legacy-v1\",\"model_sha256\":\""
                        + MlServiceClient.SENTIMENT_V2_SHA256 + "\"}"));

        server.createContext("/wrong-hash/api/classify-review", exchange -> writeJson(exchange, 200,
                "{\"label\":\"POSITIVE\",\"code\":1,\"decision_margin\":1.25,\"scores\":{},\"model_version\":\""
                        + MlServiceClient.SENTIMENT_V2_VERSION + "\",\"model_sha256\":\"wrong-hash\"}"));

        server.start();
    }

    @AfterAll
    static void stopServer() {
        if (server != null) server.stop(0);
    }

    @Test
    void healthCheckReadsCurrentHybridRuntime() {
        MlServiceClient client = new MlServiceClient(baseUrl, Duration.ofSeconds(1), MlServiceClient.Mode.PRIMARY);
        var health = client.healthCheck().orElseThrow();
        assertTrue(health.isHealthy());
        assertTrue(health.responseBody().contains(MlServiceClient.SENTIMENT_V2_VERSION));
        assertTrue(health.responseBody().contains("JAVA_IN_JVM"));
    }

    @Test
    void sentimentEndpointReturnsApprovedV2VersionAndMargin() {
        MlServiceClient client = new MlServiceClient(baseUrl, Duration.ofSeconds(1), MlServiceClient.Mode.PRIMARY);
        var result = client.classifyReview("Laptop dùng ổn, pin tốt").orElseThrow();
        assertEquals("POSITIVE", result.label());
        assertEquals(1, result.code());
        assertEquals(1.25, result.decisionMargin(), 1e-9);
        assertEquals(MlServiceClient.SENTIMENT_V2_VERSION, result.modelVersion());
        assertEquals(MlServiceClient.SENTIMENT_V2_SHA256, result.modelSha256());
    }

    @Test
    void legacyModelVersionIsRejectedForJavaFallback() {
        MlServiceClient client = new MlServiceClient(baseUrl + "/wrong-version", Duration.ofSeconds(1),
                MlServiceClient.Mode.PRIMARY);
        assertTrue(client.classifyReview("Laptop dùng ổn").isEmpty());
    }

    @Test
    void artifactHashMismatchIsRejectedForJavaFallback() {
        MlServiceClient client = new MlServiceClient(baseUrl + "/wrong-hash", Duration.ofSeconds(1),
                MlServiceClient.Mode.PRIMARY);
        assertTrue(client.classifyReview("Laptop dùng ổn").isEmpty());
    }

    @Test
    void disabledClientDoesNotSendRequests() {
        MlServiceClient client = new MlServiceClient(baseUrl, Duration.ofMillis(300), MlServiceClient.Mode.OFF);
        assertTrue(client.healthCheck().isEmpty());
        assertTrue(client.classifyReview("test").isEmpty());
    }



    @Test
    void circuitBreakerCountsHttp200ResponsesWithInvalidModelContract() {
        MlServiceClient client = new MlServiceClient(baseUrl + "/wrong-version", Duration.ofSeconds(1),
                MlServiceClient.Mode.PRIMARY);
        assertTrue(client.classifyReview("first invalid response").isEmpty());
        assertTrue(client.classifyReview("second invalid response").isEmpty());
        assertTrue(client.classifyReview("third invalid response").isEmpty());
        assertTrue(client.isCircuitOpen(),
                "HTTP 200 with invalid model version must count as a failed inference contract");
    }

    @Test
    void noVocabulary422FallsBackWithoutOpeningCircuitBreaker() {
        MlServiceClient client = new MlServiceClient(baseUrl + "/no-feature", Duration.ofSeconds(1),
                MlServiceClient.Mode.PRIMARY);
        assertTrue(client.classifyReview("qxzv qxzv").isEmpty());
        assertTrue(client.classifyReview("plmokn plmokn").isEmpty());
        assertTrue(client.classifyReview("zxqv zxqv").isEmpty());
        assertFalse(client.isCircuitOpen(),
                "HTTP 422 for a review with no V2 vocabulary features is not an API availability failure");
    }

    @Test
    void circuitBreakerOpensAfterThreeConsecutiveApiFailures() {
        MlServiceClient client = new MlServiceClient(baseUrl + "/error", Duration.ofMillis(300),
                MlServiceClient.Mode.PRIMARY);
        assertTrue(client.classifyReview("first attempt").isEmpty());
        assertTrue(client.classifyReview("second attempt").isEmpty());
        assertTrue(client.classifyReview("third attempt").isEmpty());
        assertTrue(client.isCircuitOpen());

        long start = System.nanoTime();
        assertTrue(client.classifyReview("fast-fail while open").isEmpty());
        long elapsedMs = (System.nanoTime() - start) / 1_000_000L;
        assertTrue(elapsedMs < 100, "Open circuit should fail fast, elapsed=" + elapsedMs + "ms");
    }

    @Test
    void malformedBaseUrlIsRejectedEarly() {
        assertThrows(IllegalArgumentException.class,
                () -> new MlServiceClient("not-a-url", Duration.ofMillis(200), MlServiceClient.Mode.PRIMARY));
    }

    private static void writeJson(com.sun.net.httpserver.HttpExchange exchange,
                                  int status, String json) throws IOException {
        byte[] response = json.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "application/json; charset=utf-8");
        exchange.sendResponseHeaders(status, response.length);
        try (OutputStream output = exchange.getResponseBody()) {
            output.write(response);
        }
    }
}
