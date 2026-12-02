package controller.api;

import com.google.gson.Gson;
import dal.BehaviorAnalyticsDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.BehaviorAnalyticsSummary;
import model.User;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Live distribution chart based on the current K5/sessionization-v2 analytics. */
@WebServlet(name = "AdminBehaviorChartServlet", urlPatterns = {"/api/admin/behavior-chart"})
public class AdminBehaviorChartServlet extends HttpServlet {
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

        try (BehaviorAnalyticsDAO dao = new BehaviorAnalyticsDAO()) {
            if (!dao.isSchemaAvailable()) {
                writeError(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                        "Behavior K5 schema is not ready");
                return;
            }

            BehaviorAnalyticsSummary summary = dao.getSummary();
            long predicted = summary.getBrowsingPredictions()
                    + summary.getCartNoPurchasePredictions()
                    + summary.getPurchasePredictions();
            long unpredicted = Math.max(0L, summary.getTotalSessions() - predicted);

            Map<String, Object> body = new LinkedHashMap<>();
            body.put("status", "ok");
            body.put("dataBasis", "Latest eligible K5 prediction for sessionization_version=2; stale revisions and post-purchase predictions are excluded.");
            body.put("totalSessions", summary.getTotalSessions());
            body.put("browsing", summary.getBrowsingPredictions());
            body.put("cartNoPurchase", summary.getCartNoPurchasePredictions());
            body.put("purchase", summary.getPurchasePredictions());
            body.put("unpredicted", unpredicted);
            body.put("actualPurchases", summary.getActualPurchases());
            body.put("finalizedSessions", summary.getFinalizedSessions());
            body.put("finalizedWithPrediction", summary.getFinalizedWithPrediction());
            body.put("matchedFinalizedPredictions", summary.getMatchedFinalizedPredictions());
            body.put("liveMatchRate", summary.getLiveMatchRate());
            body.put("labels", List.of(
                    "Lướt xem (BROWSING)",
                    "Thêm giỏ chưa mua (CART_NO_PURCHASE)",
                    "Xu hướng mua (PURCHASE)",
                    "Chưa có dự đoán"
            ));
            body.put("data", List.of(
                    summary.getBrowsingPredictions(),
                    summary.getCartNoPurchasePredictions(),
                    summary.getPurchasePredictions(),
                    unpredicted
            ));
            response.getWriter().write(GSON.toJson(body));
        }
    }

    private void writeError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.getWriter().write(GSON.toJson(Map.of("status", "error", "error", message)));
    }
}
