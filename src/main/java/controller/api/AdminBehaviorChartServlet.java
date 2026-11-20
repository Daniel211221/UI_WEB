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
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * API trả về dữ liệu tỷ lệ 3 phân nhóm hành vi khách hàng phục vụ Biểu đồ Chart.js (NV3.7, NV3.8).
 */
@WebServlet(name = "AdminBehaviorChartServlet", urlPatterns = {"/api/admin/behavior-chart"})
public class AdminBehaviorChartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("acc");

        response.setContentType("application/json;charset=UTF-8");

        if (loginUser == null || (loginUser.getRole_id() != 1 && loginUser.getRole_id() != 2)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"error\":\"Forbidden\"}");
            return;
        }

        BehaviorAnalyticsDAO dao = new BehaviorAnalyticsDAO();
        if (!dao.isSchemaAvailable()) {
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            response.getWriter().write("{\"error\":\"Schema not ready\"}");
            return;
        }

        BehaviorAnalyticsSummary summary = dao.getSummary();

        long predictedCount = summary.getBrowsingPredictions() + summary.getCartNoPurchasePredictions() + summary.getPurchasePredictions();
        long unpredicted = Math.max(0, summary.getTotalSessions() - predictedCount);

        Map<String, Object> resp = new HashMap<>();
        resp.put("status", "ok");
        resp.put("totalSessions", summary.getTotalSessions());
        resp.put("browsing", summary.getBrowsingPredictions());
        resp.put("cartNoPurchase", summary.getCartNoPurchasePredictions());
        resp.put("purchase", summary.getPurchasePredictions());
        resp.put("unpredicted", unpredicted);
        resp.put("actualPurchases", summary.getActualPurchases());
        resp.put("liveMatchRate", summary.getLiveMatchRate());
        resp.put("labels", List.of(
                "Lướt xem (BROWSING)",
                "Thêm giỏ chưa mua (CART_NO_PURCHASE)",
                "Xu hướng mua (PURCHASE)",
                "Chưa có dự đoán"
        ));
        resp.put("data", List.of(
                summary.getBrowsingPredictions(),
                summary.getCartNoPurchasePredictions(),
                summary.getPurchasePredictions(),
                unpredicted
        ));

        response.getWriter().write(new Gson().toJson(resp));
    }
}
