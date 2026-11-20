package service;

import com.sun.net.httpserver.HttpServer;
import model.BehaviorFeatures;
import model.BehaviorPrediction;
import model.SentimentPrediction;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

class MlServiceClientTest {

    private static HttpServer mockServer;
    private static int mockPort;

    @BeforeAll
    static void startMockServer() throws IOException {
        // Mở Mock HTTP Server trên cổng ngẫu nhiên của localhost
        mockServer = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        mockPort = mockServer.getAddress().getPort();

        // 1. Endpoint /health trả 200 OK
        mockServer.createContext("/health", exchange -> {
            byte[] resp = "{\"status\":\"ok\"}".getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, resp.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(resp);
            }
        });

        // 2. Endpoint /api/classify-review chuẩn 200 OK
        mockServer.createContext("/api/classify-review", exchange -> {
            String path = exchange.getRequestURI().getPath();
            byte[] resp = ("{\"label\":\"POSITIVE\",\"code\":2,\"decision_margin\":1.385,"
                    + "\"scores\":{\"NEGATIVE\":-0.8,\"NEUTRAL\":-0.5,\"POSITIVE\":1.385},"
                    + "\"model_version\":\"svm-uit-visfd-1.0.0\"}").getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, resp.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(resp);
            }
        });

        // 3. Endpoint /api/predict-behavior chuẩn 200 OK
        mockServer.createContext("/api/predict-behavior", exchange -> {
            byte[] resp = ("{\"label\":\"PURCHASE\",\"model_version\":\"behavior-svm-prefix-v4d-candidate\","
                    + "\"scores\":{\"BROWSING\":-0.2,\"CART_NO_PURCHASE\":0.1,\"PURCHASE\":0.8},"
                    + "\"votes\":[0,1,2],\"decision_values\":[0.1,-0.2,0.8]}").getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, resp.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(resp);
            }
        });

        // 4. Endpoint /api/error-500 giả lập lỗi server
        mockServer.createContext("/api/error-500", exchange -> {
            byte[] resp = "{\"detail\":\"Internal Error\"}".getBytes(StandardCharsets.UTF_8);
            exchange.sendResponseHeaders(500, resp.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(resp);
            }
        });

        // 5. Endpoint /slow-server/api/classify-review giả lập mạng bị trễ 700 ms
        mockServer.createContext("/slow-server/api/classify-review", exchange -> {
            try {
                Thread.sleep(700);
            } catch (InterruptedException ignored) {}
            byte[] resp = ("{\"label\":\"POSITIVE\",\"code\":2,\"decision_margin\":1.0,"
                    + "\"scores\":{},\"model_version\":\"svm-uit-visfd-1.0.0\"}").getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, resp.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(resp);
            }
        });

        mockServer.start();
    }

    @AfterAll
    static void stopMockServer() {
        if (mockServer != null) {
            mockServer.stop(0);
        }
    }

    @Test
    @DisplayName("Mock Server 200 OK: classifyReview nhận đúng label và model_version thật")
    void testSuccessfulReviewClassificationWithMockServer() {
        MlServiceClient client = new MlServiceClient("http://127.0.0.1:" + mockPort, Duration.ofMillis(1000), true);
        assertTrue(client.isHealthy());

        Optional<SentimentPrediction> result = client.classifyReview("Laptop này rất tốt, bàn phím gõ sướng");
        assertTrue(result.isPresent());
        assertEquals("POSITIVE", result.get().getLabel());
        assertEquals(1.385, result.get().getDecisionMargin(), 1e-4);
        assertEquals("svm-uit-visfd-1.0.0", result.get().getModelVersion(), "Phải đọc đúng model_version thật từ API");
    }

    @Test
    @DisplayName("Mock Server 200 OK: predictBehavior nhận đúng nhãn PURCHASE và model_version thật")
    void testSuccessfulBehaviorPredictionWithMockServer() {
        MlServiceClient client = new MlServiceClient("http://127.0.0.1:" + mockPort, Duration.ofMillis(1000), true);

        BehaviorFeatures features = new BehaviorFeatures(
                120.0, 5.0, 3.0, 2.0, 3.0,
                30.0, 20.0, 50.0, 0.0, 1.0,
                2.0, 1.0, 1.0, 1.0, 60.0,
                0.4, 0.0
        );

        Optional<BehaviorPrediction> result = client.predictBehavior(features);
        assertTrue(result.isPresent());
        assertEquals("PURCHASE", result.get().getLabel());
        assertEquals("behavior-svm-prefix-v4d-candidate", result.get().getModelVersion(), "Phải đọc đúng model_version thật từ API");
        assertEquals("PYTHON_API", result.get().getInferenceSource());
    }

    @Test
    @DisplayName("Mock Server 500 Error: xử lý an toàn trả về Optional.empty()")
    void testServerErrorReturnsEmpty() {
        MlServiceClient client = new MlServiceClient("http://127.0.0.1:" + mockPort + "/api/error-500", Duration.ofMillis(500), true);
        Optional<SentimentPrediction> result = client.classifyReview("Test error");
        assertTrue(result.isEmpty());
    }

    @Test
    @DisplayName("API chậm hơn timeout: client timeout sau 200 ms khi server delay 700 ms -> trả về Optional.empty()")
    void testTimeoutReturnsEmpty() {
        // Client cấu hình timeout 200 ms, trong khi endpoint giả lập delay 700 ms
        MlServiceClient client = new MlServiceClient("http://127.0.0.1:" + mockPort + "/slow-server", Duration.ofMillis(200), true);
        long start = System.currentTimeMillis();
        Optional<SentimentPrediction> result = client.classifyReview("Test timeout");
        long elapsed = System.currentTimeMillis() - start;

        assertTrue(result.isEmpty(), "Timeout phải trả về Optional.empty()");
        assertTrue(elapsed >= 150, "Thời gian đợi phải ít nhất xấp xỉ timeout (200ms), thực tế: " + elapsed + " ms");
        assertTrue(elapsed < 600, "Thời gian chờ không được vượt quá xa timeout cấu hình, thực tế: " + elapsed + " ms");
    }

    @Test
    @DisplayName("Công tắc bật/tắt (enabled=false): trả về empty ngay lập tức, không mở kết nối mạng")
    void testDisabledSwitchReturnsEmptyWithoutNetworkCall() {
        MlServiceClient disabledClient = new MlServiceClient("http://127.0.0.1:" + mockPort, Duration.ofMillis(500), false);
        assertFalse(disabledClient.isEnabled());
        assertFalse(disabledClient.isHealthy());
        assertTrue(disabledClient.classifyReview("Khá tốt").isEmpty());
    }

    @Test
    @DisplayName("Circuit Breaker: Tự động ngắt tạm (OPEN) sau 3 lần lỗi liên tiếp để bảo vệ web")
    void testCircuitBreakerOpensAfterFailures() {
        // Client trỏ vào cổng rác
        MlServiceClient deadClient = new MlServiceClient("http://127.0.0.1:59999", Duration.ofMillis(100), true);
        deadClient.resetCircuitBreaker();
        assertFalse(deadClient.isCircuitOpen());

        // Gây 3 lần lỗi liên tiếp
        deadClient.classifyReview("Fail 1");
        deadClient.classifyReview("Fail 2");
        deadClient.classifyReview("Fail 3");

        assertTrue(deadClient.isCircuitOpen(), "Circuit breaker phải chuyển sang OPEN sau 3 lần lỗi liên tiếp");

        // Khi circuit open: lệnh gọi trả về empty ngay mà không tốn thời gian kết nối
        long start = System.currentTimeMillis();
        Optional<SentimentPrediction> fastFail = deadClient.classifyReview("Fast fail");
        long duration = System.currentTimeMillis() - start;

        assertTrue(fastFail.isEmpty());
        assertTrue(duration < 20, "Khi Circuit Breaker OPEN, response phải trả về ngay lập tức (<20ms)");
    }
}
