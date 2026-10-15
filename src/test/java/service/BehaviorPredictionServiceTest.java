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

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** Regression and Python/Java parity checks for the exported prefix-v4d model. */
class BehaviorPredictionServiceTest {
    private final BehaviorPredictionService service = BehaviorPredictionService.getInstance();

    @Test
    void modelResourceCanBeLoaded() {
        assertTrue(service.isAvailable(), service.getLoadError());
        assertEquals("behavior-svm-prefix-v4d-candidate", service.getModelVersion());
        assertEquals(27, service.getFeatureOrder().size());
        assertEquals(BehaviorFeatures.FEATURE_ORDER, service.getFeatureOrder());
    }

    @Test
    void featureExpansionKeepsExactPythonOrder() {
        BehaviorFeatures features = new BehaviorFeatures(
                10.0, 4, 3, 1, 2,
                2.0, 10.0 / 3.0, 7.0,
                0, 1, 2, 1, 1,
                1, 8.0, 0.25, 0
        );
        double[] vector = features.toArray();

        assertEquals(27, vector.length);
        assertEquals(Math.log1p(10.0), vector[17], 1e-12);
        assertEquals(Math.log1p(10.0 / 3.0), vector[18], 1e-12);
        assertEquals(Math.log1p(7.0), vector[19], 1e-12);
        assertEquals(Math.log1p(2.0), vector[20], 1e-12);
        assertEquals(Math.log1p(8.0), vector[21], 1e-12);
        assertEquals(1.0, vector[22], 1e-12);
        assertEquals(2.0, vector[23], 1e-12);
        assertEquals(0.5, vector[24], 1e-12);
        assertEquals(3.0 / 11.0, vector[25], 1e-12);
        assertEquals(0.75, vector[26], 1e-12);
    }

    @Test
    void javaInferenceMatchesPythonValidationCheckpoints() throws IOException {
        InputStream input = getClass().getResourceAsStream("/behavior_svm_v4d_parity_cases.json");
        assertNotNull(input, "Missing Python-generated V4D model parity checkpoints");
        try (InputStream stream = input;
             InputStreamReader reader = new InputStreamReader(stream, StandardCharsets.UTF_8)) {
            Type type = new TypeToken<List<ParityCase>>() { }.getType();
            List<ParityCase> cases = new Gson().fromJson(reader, type);
            assertNotNull(cases);
            assertTrue(cases.size() >= 40, "Expected a useful set of parity cases");
            for (ParityCase testCase : cases) {
                BehaviorPrediction prediction = service.predict(testCase.features).orElseThrow();
                assertEquals(testCase.expected_label, prediction.getLabel(),
                        "Python/Java prediction mismatch at validation case " + testCase.case_id);
            }
        }
    }

    private static final class ParityCase {
        private int case_id;
        private double[] features;
        private String expected_label;
    }
}
