package controller.api;

import com.google.gson.Gson;
import dal.FeedbackAnalysisDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Live sentiment distribution by laptop brand from the current Sentiment SVM table. */
@WebServlet(name = "AdminSentimentChartServlet", urlPatterns = {"/api/admin/sentiment-chart"})
public class AdminSentimentChartServlet extends HttpServlet {
    private static final Gson GSON = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User admin = session == null ? null : (User) session.getAttribute("acc");
        if (admin == null || (admin.getRole_id() != 1 && admin.getRole_id() != 2)) {
            writeError(response, HttpServletResponse.SC_FORBIDDEN, "Forbidden");
            return;
        }

        try (FeedbackAnalysisDAO dao = new FeedbackAnalysisDAO()) {
            if (!dao.isTableAvailable()) {
                writeError(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                        "FeedbackAnalysis table is not ready");
                return;
            }

            List<Map<String, Object>> stats = dao.getBrandSentimentStats();
            List<String> labels = new ArrayList<>();
            List<Integer> positive = new ArrayList<>();
            List<Integer> neutral = new ArrayList<>();
            List<Integer> negative = new ArrayList<>();
            List<Integer> totals = new ArrayList<>();

            for (Map<String, Object> row : stats) {
                String brand = String.valueOf(row.getOrDefault("brandName", "Không rõ thương hiệu"));
                int pos = ((Number) row.getOrDefault("positive", 0)).intValue();
                int neu = ((Number) row.getOrDefault("neutral", 0)).intValue();
                int neg = ((Number) row.getOrDefault("negative", 0)).intValue();
                int total = ((Number) row.getOrDefault("total", pos + neu + neg)).intValue();
                labels.add(brand + " (n=" + total + ")");
                positive.add(pos);
                neutral.add(neu);
                negative.add(neg);
                totals.add(total);
            }

            Map<String, Object> body = new LinkedHashMap<>();
            body.put("status", "ok");
            body.put("dataBasis", "Effective sentiment label: final_label admin override first, otherwise predicted_label from the current Sentiment SVM inference.");
            body.put("labels", labels);
            body.put("positive", positive);
            body.put("neutral", neutral);
            body.put("negative", negative);
            body.put("totals", totals);
            body.put("totalBrands", labels.size());
            response.getWriter().write(GSON.toJson(body));
        }
    }

    private void writeError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.getWriter().write(GSON.toJson(Map.of("status", "error", "error", message)));
    }
}
