package service;

import model.Feedback;
import model.FeedbackAnalysis;
import model.AspectHighlight;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.*;

class AspectHighlightServiceTest {

    @Test
    void usesEffectiveSentimentAndCountsAtMostOncePerAspectPerReview() {
        Feedback positive = feedback("Máy chạy mượt, nhanh, hiệu năng tốt; pin dùng lâu.", 1,
                "POSITIVE", null);
        Feedback negative = feedback("Máy bị lag, giật và nóng, quạt ồn.", 5,
                "NEGATIVE", null);

        List<AspectHighlight> result = AspectHighlightService.extract(List.of(positive, negative));
        Map<String, AspectHighlight> byName = result.stream().collect(Collectors.toMap(
                AspectHighlight::getAspectName, Function.identity()));

        assertEquals(1, byName.get("Hiệu năng & Tốc độ").getPositiveCount());
        assertEquals(1, byName.get("Hiệu năng & Tốc độ").getNegativeCount());
        assertEquals(1, byName.get("Thời lượng Pin & Sạc").getPositiveCount());
        assertEquals(1, byName.get("Tản nhiệt & Thiết kế").getNegativeCount());
    }

    @Test
    void fallsBackToRatingOnlyWhenNoEffectiveSvmOrAdminLabelExists() {
        Feedback highRating = feedback("Pin tốt và bền.", 5, null, null);
        Feedback lowRating = feedback("Pin yếu, nhanh hết.", 1, null, null);
        Feedback neutralRating = feedback("Pin bình thường.", 3, null, null);

        List<AspectHighlight> result = AspectHighlightService.extract(
                List.of(highRating, lowRating, neutralRating));
        AspectHighlight battery = result.stream()
                .filter(item -> item.getAspectName().equals("Thời lượng Pin & Sạc"))
                .findFirst().orElseThrow();

        assertEquals(1, battery.getPositiveCount());
        assertEquals(1, battery.getNegativeCount());
    }

    @Test
    void adminFinalLabelOverridesPredictedSentimentAndNeutralIsNotCounted() {
        FeedbackAnalysis analysis = new FeedbackAnalysis();
        analysis.setPredictedLabel("NEGATIVE");
        analysis.setFinalLabel("POSITIVE");
        Feedback adminOverride = feedback("Màn hình sắc nét.", 1, null, analysis);

        FeedbackAnalysis neutralAnalysis = new FeedbackAnalysis();
        neutralAnalysis.setPredictedLabel("NEUTRAL");
        Feedback neutral = feedback("Màn hình bình thường.", 5, null, neutralAnalysis);

        List<AspectHighlight> result = AspectHighlightService.extract(List.of(adminOverride, neutral));
        AspectHighlight display = result.stream()
                .filter(item -> item.getAspectName().equals("Màn hình & Hiển thị"))
                .findFirst().orElseThrow();

        assertEquals(1, display.getPositiveCount());
        assertEquals(0, display.getNegativeCount());
    }

    @Test
    void emptyOrMissingFeedbackProducesNoHighlights() {
        assertTrue(AspectHighlightService.extract(null).isEmpty());
        assertTrue(AspectHighlightService.extract(List.of()).isEmpty());
    }

    private static Feedback feedback(String comment, int rating, String predicted, FeedbackAnalysis existing) {
        Feedback feedback = new Feedback();
        feedback.setComment(comment);
        feedback.setRating(rating);
        if (existing != null) {
            feedback.setAnalysis(existing);
        } else if (predicted != null) {
            FeedbackAnalysis analysis = new FeedbackAnalysis();
            analysis.setPredictedLabel(predicted);
            feedback.setAnalysis(analysis);
        }
        return feedback;
    }
}
