package service;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import model.BehaviorFeatures;
import model.BehaviorPrediction;
import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.lang.reflect.Type;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.zip.GZIPInputStream;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** Python/Java probability-parity checks for the pure-Java RBF SVM inference. */
class BehaviorPredictionServiceTest {
    private final BehaviorPredictionService service = BehaviorPredictionService.getInstance();

    @Test
    void modelResourceCanBeLoaded() {
        assertTrue(service.isAvailable(), service.getLoadError());
        assertEquals("behavior-svm-k5-rbf-59f-20261123", service.getModelVersion());
        assertEquals(59, service.getFeatureOrder().size());
        assertEquals(BehaviorFeatures.FEATURE_ORDER, service.getFeatureOrder());
    }

    @Test
    void javaInferenceMatchesPythonSvmProbabilities() throws IOException {
        InputStream input = getClass().getResourceAsStream(
                "/behavior_svm_k5_rbf_parity_cases.json.gz");
        assertNotNull(input, "Missing Python-generated SVM parity checkpoints");
        try (InputStream stream = new GZIPInputStream(input);
             InputStreamReader reader = new InputStreamReader(stream, StandardCharsets.UTF_8)) {
            Type type = new TypeToken<List<ParityCase>>() { }.getType();
            List<ParityCase> cases = new Gson().fromJson(reader, type);
            assertNotNull(cases);
            assertTrue(cases.size() >= 150, "Expected at least 150 parity cases");
            for (ParityCase testCase : cases) {
                BehaviorPrediction prediction = service.predict(testCase.features).orElseThrow();
                assertEquals(testCase.expected_label, prediction.getLabel(),
                        "Python/Java label mismatch at test row " + testCase.case_id);
                assertArrayEquals(testCase.expected_probabilities, prediction.getProbabilities(), 1e-8,
                        "Python/Java probability mismatch at test row " + testCase.case_id);
            }
        }
    }

    @Test
    void invalidInputIsRejected() {
        assertTrue(service.predict(new double[58]).isEmpty());
        double[] invalid = new double[59];
        invalid[4] = Double.NaN;
        assertTrue(service.predict(invalid).isEmpty());
    }

    private static final class ParityCase {
        private int case_id;
        private double[] features;
        private String expected_label;
        private double[] expected_probabilities;
    }
}
