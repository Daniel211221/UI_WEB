package service;

import model.SentimentPrediction;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class SentimentServiceTest {
    private final SentimentService service = SentimentService.getInstance();

    @Test
    void modelResourceCanBeLoadedInConfiguredMode() {
        assertTrue(service.isAvailable(), service.getLoadError());
        assertNotNull(service.getModelVersion());
        assertNotNull(service.getLoadedResource());

        if (isV2Enabled()) {
            assertEquals("svm-vietnamese-binary-word-tfidf-exp1-20261119", service.getModelVersion());
            assertEquals("JAVA_V2_BINARY_TFIDF", service.getInferenceMode());
        } else {
            assertEquals("svm-uit-visfd-1.0.0", service.getModelVersion());
            assertEquals("JAVA_V1", service.getInferenceMode());
        }
    }

    @Test
    void predictsThreeSentimentClasses() {
        assertLabel("POSITIVE", "Sản phẩm rất tốt, pin trâu, giao hàng nhanh");
        assertLabel("NEGATIVE", "Máy lỗi liên tục, nhân viên không hỗ trợ, quá thất vọng");
        assertLabel("NEUTRAL", "Sản phẩm dùng tạm được, không có gì đặc biệt");
    }

    @Test
    void blankCommentIsNotClassified() {
        assertFalse(service.predict("   ").isPresent());
    }

    private void assertLabel(String expected, String text) {
        SentimentPrediction prediction = service.predict(text).orElseThrow();
        assertEquals(expected, prediction.getLabel());
        assertTrue(Double.isFinite(prediction.getDecisionMargin()));
        assertTrue(prediction.getDecisionMargin() >= 0.0);
        assertNotNull(prediction.getModelVersion());
    }

    private static boolean isV2Enabled() {
        String value = System.getProperty("sentiment.model.v2.enabled");
        if (value == null || value.isBlank()) {
            value = System.getenv("SENTIMENT_MODEL_V2_ENABLED");
        }
        return value == null || value.isBlank() || Boolean.parseBoolean(value.trim());
    }
}
