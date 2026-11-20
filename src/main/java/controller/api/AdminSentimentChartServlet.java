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
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * API trả về dữ liệu phân bố cảm xúc theo thương hiệu phục vụ Biểu đồ Chart.js (NV3.6, NV3.8).
 */
@WebServlet(name = "AdminSentimentChartServlet", urlPatterns = {"/api/admin/sentiment-chart"})
public class AdminSentimentChartServlet extends HttpServlet {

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

        FeedbackAnalysisDAO dao = new FeedbackAnalysisDAO();
        List<Map<String, Object>> stats = dao.getBrandSentimentStats();

        List<String> labels = new ArrayList<>();
        List<Integer> positive = new ArrayList<>();
        List<Integer> neutral = new ArrayList<>();
        List<Integer> negative = new ArrayList<>();

        for (Map<String, Object> row : stats) {
            String bName = (String) row.get("brandName");
            int total = (Integer) row.getOrDefault("total", 0);
            labels.add(bName + " (n=" + total + ")");
            positive.add((Integer) row.get("positive"));
            neutral.add((Integer) row.get("neutral"));
            negative.add((Integer) row.get("negative"));
        }

        Map<String, Object> respMap = new HashMap<>();
        respMap.put("status", "ok");
        respMap.put("labels", labels);
        respMap.put("positive", positive);
        respMap.put("neutral", neutral);
        respMap.put("negative", negative);
        respMap.put("totalBrands", labels.size());

        response.getWriter().write(new Gson().toJson(respMap));
    }
}
