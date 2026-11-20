package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import dal.FeedbackDAO;
import model.AspectHighlight;
import model.Category;
import model.Product;
import model.Feedback;
import model.FeedbackMedia;
import model.FeedbackReply;
import model.User; // ĐÃ THÊM: Import lớp User để check login
import service.BehaviorTrackingService;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession; // ĐÃ THÊM: Import HttpSession

@WebServlet(name = "DetailServlet", urlPatterns = {"/detail"})
public class DetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pidRaw = request.getParameter("pid");
        String starParam = request.getParameter("star");

        ProductDAO pdao = new ProductDAO();
        CategoryDAO cdao = new CategoryDAO();
        FeedbackDAO fbdao = new FeedbackDAO();

        try {
            int id = Integer.parseInt(pidRaw);

            Product p = pdao.getProductById(id);

            if (p != null) {
                // Track a valid product-detail view; tracking failures must not break the page.
                BehaviorTrackingService.trackProductView(request, id);
                List<String> productImages = pdao.getProductImages(id);
                request.setAttribute("productImages", productImages);

                Category currCate = cdao.getCategoryById(p.getCategory_id());
                request.setAttribute("currCate", currCate);

                dal.BrandDAO bdao = new dal.BrandDAO();
                String brandName = bdao.getBrandNameById(p.getBrand_id());
                request.setAttribute("detailBrandName", brandName);

                List<Product> listRelated = pdao.getRelatedProducts(p.getCategory_id(), p.getBrand_id(), p.getAttribute_id(), id);
                request.setAttribute("listRelated", listRelated);

                request.setAttribute("detail", p);

                // =========================================================================
                // TÍCH HỢP DỮ LIỆU ĐÁNH GIÁ (FEEDBACK SYSTEM)
                // =========================================================================

                int totalFb = fbdao.getTotalFeedbackCount(id);
                double avgRating = fbdao.getAverageRating(id);
                request.setAttribute("totalFb", totalFb);
                request.setAttribute("avgRating", avgRating);

                Map<Integer, Integer> starStats = fbdao.getStarStatistics(id);
                request.setAttribute("starStats", starStats);

                Map<String, Integer> sentimentStats = fbdao.getSentimentStatistics(id);
                request.setAttribute("sentimentStats", sentimentStats);
                int posCount = sentimentStats.getOrDefault("POSITIVE", 0);
                int negCount = sentimentStats.getOrDefault("NEGATIVE", 0);
                int neuCount = sentimentStats.getOrDefault("NEUTRAL", 0);
                int totalAnalyzed = posCount + negCount + neuCount;
                int positiveRate = totalAnalyzed > 0 ? (int) Math.round((posCount * 100.0) / totalAnalyzed) : 0;
                request.setAttribute("sentimentAnalyzedTotal", totalAnalyzed);
                request.setAttribute("sentimentPositiveRate", positiveRate);

                request.setAttribute("star5", starStats.getOrDefault(5, 0));
                request.setAttribute("star4", starStats.getOrDefault(4, 0));
                request.setAttribute("star3", starStats.getOrDefault(3, 0));
                request.setAttribute("star2", starStats.getOrDefault(2, 0));
                request.setAttribute("star1", starStats.getOrDefault(1, 0));

                HttpSession session = request.getSession();
                User loginUser = (User) session.getAttribute("acc");
                int currentUserId = (loginUser != null) ? loginUser.getUser_id() : 0;

                List<Feedback> feedbackList;
                if (starParam != null && !starParam.isEmpty()) {
                    int starFilter = Integer.parseInt(starParam);
                    feedbackList = fbdao.getFeedbacksByProductIdAndStar(id, starFilter, currentUserId);
                } else {
                    feedbackList = fbdao.getFeedbacksByProductId(id, currentUserId);
                }
                request.setAttribute("feedbackList", feedbackList);

                Map<Integer, List<FeedbackMedia>> mediaMap = new HashMap<>();
                Map<Integer, FeedbackReply> replyMap = new HashMap<>();

                for (Feedback fb : feedbackList) {
                    mediaMap.put(fb.getFeedback_id(), fbdao.getMediaByFeedbackId(fb.getFeedback_id()));
                    replyMap.put(fb.getFeedback_id(), fbdao.getReplyByFeedbackId(fb.getFeedback_id()));
                }
                request.setAttribute("mediaMap", mediaMap);
                request.setAttribute("replyMap", replyMap);

                // Trích xuất Aspect Highlights từ feedbackList (Kế hoạch v2.0 - NV3.9 theo Q2)
                List<AspectHighlight> aspectHighlights = extractAspectHighlights(feedbackList);
                request.setAttribute("aspectHighlights", aspectHighlights);
                // =========================================================================

            }

        } catch (NumberFormatException e) {
            System.err.println("Lỗi định dạng ID: " + e.getMessage());
        }

        List<Category> listC = cdao.getAllCategory();
        request.setAttribute("listC", listC);

        request.getRequestDispatcher("detail.jsp").forward(request, response);
    }

    private List<AspectHighlight> extractAspectHighlights(List<Feedback> feedbackList) {
        if (feedbackList == null || feedbackList.isEmpty()) {
            return List.of();
        }

        Map<String, int[]> aspectCounts = new java.util.LinkedHashMap<>();
        aspectCounts.put("Hiệu năng & Tốc độ", new int[]{0, 0});
        aspectCounts.put("Màn hình & Hiển thị", new int[]{0, 0});
        aspectCounts.put("Thời lượng Pin & Sạc", new int[]{0, 0});
        aspectCounts.put("Bàn phím & Touchpad", new int[]{0, 0});
        aspectCounts.put("Tản nhiệt & Thiết kế", new int[]{0, 0});

        String[] perfKws = {"mượt", "nhanh", "lag", "giật", "fps", "hiệu năng", "cấu hình", "chip", "ram", "cpu", "gpu", "vga", "game", "tốc độ"};
        String[] screenKws = {"màn hình", "màn", "hiển thị", "oled", "ips", "độ sáng", "tần số quét", "sắc nét", "màu sắc"};
        String[] batteryKws = {"pin", "sạc", "battery", "dung lượng", "thời lượng pin"};
        String[] keyboardKws = {"bàn phím", "phím", "gõ", "touchpad", "chuột cảm ứng", "hành trình phím", "led phím"};
        String[] thermalKws = {"nóng", "mát", "quạt", "tản nhiệt", "ấm", "ồn", "thiết kế", "vỏ máy", "trọng lượng", "nhẹ"};

        for (Feedback fb : feedbackList) {
            String comment = fb.getComment();
            if (comment == null || comment.isBlank()) {
                continue;
            }
            String lower = comment.toLowerCase();

            // Xác định nhãn cảm xúc của review (ưu tiên nhãn SVM)
            String label = null;
            if (fb.getAnalysis() != null) {
                label = fb.getAnalysis().getFinalLabel() != null ? fb.getAnalysis().getFinalLabel() : fb.getAnalysis().getPredictedLabel();
            }
            if (label == null) {
                if (fb.getRating() >= 4) label = "POSITIVE";
                else if (fb.getRating() <= 2) label = "NEGATIVE";
                else label = "NEUTRAL";
            }

            int sentimentIndex = -1;
            if ("POSITIVE".equals(label)) sentimentIndex = 0;
            else if ("NEGATIVE".equals(label)) sentimentIndex = 1;

            if (sentimentIndex != -1) {
                checkAndCountAspect(lower, perfKws, aspectCounts.get("Hiệu năng & Tốc độ"), sentimentIndex);
                checkAndCountAspect(lower, screenKws, aspectCounts.get("Màn hình & Hiển thị"), sentimentIndex);
                checkAndCountAspect(lower, batteryKws, aspectCounts.get("Thời lượng Pin & Sạc"), sentimentIndex);
                checkAndCountAspect(lower, keyboardKws, aspectCounts.get("Bàn phím & Touchpad"), sentimentIndex);
                checkAndCountAspect(lower, thermalKws, aspectCounts.get("Tản nhiệt & Thiết kế"), sentimentIndex);
            }
        }

        List<AspectHighlight> result = new ArrayList<>();
        for (Map.Entry<String, int[]> entry : aspectCounts.entrySet()) {
            int pos = entry.getValue()[0];
            int neg = entry.getValue()[1];
            if (pos > 0 || neg > 0) {
                result.add(new AspectHighlight(entry.getKey(), pos, neg));
            }
        }
        return result;
    }

    private void checkAndCountAspect(String text, String[] keywords, int[] counts, int sentimentIndex) {
        for (String kw : keywords) {
            if (text.contains(kw)) {
                counts[sentimentIndex]++;
                break;
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}