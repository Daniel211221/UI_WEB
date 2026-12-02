package service;

import model.AspectHighlight;
import model.Feedback;
import model.FeedbackAnalysis;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Rebuilds Phuoc's five rule-based aspect highlights on top of the current
 * Sentiment SVM labels. Aspect detection remains keyword-based; it is not an ABSA model.
 */
public final class AspectHighlightService {
    private static final String POSITIVE = "POSITIVE";
    private static final String NEGATIVE = "NEGATIVE";

    private static final List<AspectDefinition> ASPECTS = List.of(
            new AspectDefinition("Hiệu năng & Tốc độ", new String[]{
                    "mượt", "nhanh", "lag", "giật", "fps", "hiệu năng", "cấu hình",
                    "chip", "ram", "cpu", "gpu", "vga", "game", "tốc độ"
            }),
            new AspectDefinition("Màn hình & Hiển thị", new String[]{
                    "màn hình", "màn", "hiển thị", "oled", "ips", "độ sáng",
                    "tần số quét", "sắc nét", "màu sắc"
            }),
            new AspectDefinition("Thời lượng Pin & Sạc", new String[]{
                    "pin", "sạc", "battery", "dung lượng", "thời lượng pin"
            }),
            new AspectDefinition("Bàn phím & Touchpad", new String[]{
                    "bàn phím", "phím", "gõ", "touchpad", "chuột cảm ứng",
                    "hành trình phím", "led phím"
            }),
            new AspectDefinition("Tản nhiệt & Thiết kế", new String[]{
                    "nóng", "mát", "quạt", "tản nhiệt", "ấm", "ồn", "thiết kế",
                    "vỏ máy", "trọng lượng", "nhẹ"
            })
    );

    private AspectHighlightService() { }

    public static List<AspectHighlight> extract(List<Feedback> feedbackList) {
        if (feedbackList == null || feedbackList.isEmpty()) {
            return List.of();
        }

        Map<String, int[]> counts = new LinkedHashMap<>();
        for (AspectDefinition aspect : ASPECTS) {
            counts.put(aspect.name(), new int[2]); // [positive, negative]
        }

        for (Feedback feedback : feedbackList) {
            if (feedback == null || feedback.getComment() == null || feedback.getComment().isBlank()) {
                continue;
            }

            String sentiment = effectiveSentiment(feedback);
            int sentimentIndex = POSITIVE.equals(sentiment) ? 0
                    : NEGATIVE.equals(sentiment) ? 1 : -1;
            if (sentimentIndex < 0) {
                continue; // NEUTRAL is deliberately not counted as positive or negative.
            }

            String normalizedComment = feedback.getComment().toLowerCase(Locale.ROOT);
            for (AspectDefinition aspect : ASPECTS) {
                if (containsAnyKeyword(normalizedComment, aspect.keywords())) {
                    // Count at most one mention per aspect for each review, even if
                    // the review contains multiple keywords from the same aspect.
                    counts.get(aspect.name())[sentimentIndex]++;
                }
            }
        }

        List<AspectHighlight> result = new ArrayList<>();
        for (AspectDefinition aspect : ASPECTS) {
            int[] value = counts.get(aspect.name());
            if (value[0] > 0 || value[1] > 0) {
                result.add(new AspectHighlight(aspect.name(), value[0], value[1]));
            }
        }
        return result;
    }

    private static String effectiveSentiment(Feedback feedback) {
        FeedbackAnalysis analysis = feedback.getAnalysis();
        String label = analysis == null ? null : analysis.getEffectiveLabel();
        if (label != null && !label.isBlank()) {
            return label.trim().toUpperCase(Locale.ROOT);
        }
        if (feedback.getRating() >= 4) return POSITIVE;
        if (feedback.getRating() <= 2) return NEGATIVE;
        return "NEUTRAL";
    }

    private static boolean containsAnyKeyword(String text, String[] keywords) {
        for (String keyword : keywords) {
            if (text.contains(keyword)) {
                return true;
            }
        }
        return false;
    }

    private record AspectDefinition(String name, String[] keywords) { }
}
