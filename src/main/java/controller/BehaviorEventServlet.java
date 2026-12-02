package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import service.BehaviorTrackingService;

import java.io.IOException;
import java.util.UUID;

/** Receives browser-generated, idempotent page-view telemetry. No business mutation occurs here. */
@WebServlet(name = "BehaviorEventServlet", urlPatterns = {"/behavior-event"})
public final class BehaviorEventServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");

        String eventType = request.getParameter("event_type");
        String productRaw = request.getParameter("product_id");
        String actionId = request.getHeader("X-Behavior-Event-Id");
        if (actionId == null || actionId.isBlank()) {
            actionId = request.getParameter("behavior_event_id");
        }

        // This endpoint is intentionally narrow. Do not expose purchase/cart mutation
        // event ingestion through a public telemetry endpoint.
        if (!"PRODUCT_VIEW".equals(eventType) || productRaw == null || actionId == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid behavior telemetry payload");
            return;
        }

        final int productId;
        try {
            productId = Integer.parseInt(productRaw);
            if (productId <= 0) throw new NumberFormatException("product_id must be positive");
            actionId = UUID.fromString(actionId.trim()).toString();
        } catch (IllegalArgumentException invalid) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid product_id or behavior_event_id");
            return;
        }

        // The validated UUID is present in the request header or POST body; the
        // tracking service derives the same idempotency key on every retry.
        if (BehaviorTrackingService.trackProductView(request, productId)) {
            response.setStatus(HttpServletResponse.SC_ACCEPTED);
            response.getWriter().write("accepted");
        } else {
            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "Behavior event/prediction pending; retry with the same event ID");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
