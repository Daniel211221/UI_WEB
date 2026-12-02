package controller;

import dal.BehaviorAnalyticsDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.BehaviorSessionAnalytics;
import model.User;
import service.BehaviorPredictionService;

import java.io.IOException;
import java.util.List;
import java.util.Set;

@WebServlet(name = "AdminBehaviorServlet", urlPatterns = {"/admin/behavior"})
public class AdminBehaviorServlet extends HttpServlet {
    private static final Set<String> VALID_FILTERS = Set.of(
            "ALL", "BROWSING", "CART_NO_PURCHASE", "PURCHASE"
    );

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");

        if (admin == null || admin.getRole_id() != 1) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try (BehaviorAnalyticsDAO dao = new BehaviorAnalyticsDAO()) {
            boolean schemaReady = dao.isSchemaAvailable();
            request.setAttribute("behaviorSchemaReady", schemaReady);
            request.setAttribute("behaviorModelReady", BehaviorPredictionService.getInstance().isAvailable());
            request.setAttribute("behaviorModelVersion", BehaviorPredictionService.getInstance().getModelVersion());

            if (!schemaReady) {
                request.getRequestDispatcher("/admin_behavior.jsp").forward(request, response);
                return;
            }

            request.setAttribute("summary", dao.getSummary());

            String filter = request.getParameter("prediction");
            if (filter == null || !VALID_FILTERS.contains(filter)) {
                filter = "ALL";
            }
            final String selectedFilter = filter;

            List<BehaviorSessionAnalytics> sessions = dao.getRecentSessions(200);
            if (!"ALL".equals(filter)) {
                sessions = sessions.stream()
                        .filter(s -> selectedFilter.equals(s.getLatestPrediction()))
                        .toList();
            }
            request.setAttribute("sessions", sessions);
            request.setAttribute("predictionFilter", filter);

            Long selectedSessionId = parseLong(request.getParameter("sessionId"));
            if (selectedSessionId == null && !sessions.isEmpty()) {
                selectedSessionId = sessions.getFirst().getSessionId();
            }

            if (selectedSessionId != null) {
                final long id = selectedSessionId;
                BehaviorSessionAnalytics selectedSession = dao.getRecentSessions(500).stream()
                        .filter(s -> s.getSessionId() == id)
                        .findFirst()
                        .orElse(null);
                if (selectedSession != null) {
                    request.setAttribute("selectedSession", selectedSession);
                    request.setAttribute("selectedEvents", dao.getEvents(id));
                    request.setAttribute("selectedPredictions", dao.getPredictions(id));
                }
            }

            request.getRequestDispatcher("/admin_behavior.jsp").forward(request, response);
        }
    }

    private Long parseLong(String value) {
        if (value == null || value.isBlank()) return null;
        try {
            long parsed = Long.parseLong(value);
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException ex) {
            return null;
        }
    }
}
