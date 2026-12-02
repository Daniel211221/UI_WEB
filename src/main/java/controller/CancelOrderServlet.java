package controller;

import dal.OrderDAO;
import model.User;
import utils.CsrfTokenUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "CancelOrderServlet", urlPatterns = {"/cancel-order"})
public class CancelOrderServlet extends HttpServlet {

    /**
     * Cancellation changes order state and must never be triggered by a GET.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User acc = session == null ? null : (User) session.getAttribute("acc");

        if (acc == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if (CsrfTokenUtil.rejectIfInvalid(request, response)) {
            return;
        }

        String orderIdStr = request.getParameter("id");
        String reason = request.getParameter("reason");

        // Preserve the existing default cancellation reason.
        if (reason == null || reason.trim().isEmpty()) {
            reason = "Không còn nhu cầu";
        }

        try {
            int orderId = Integer.parseInt(orderIdStr);
            int currentUserId = acc.getUser_id();
            OrderDAO dao = new OrderDAO();

            // Ownership is always determined server-side from the authenticated session.
            if (dao.isOrderBelongToUser(orderId, currentUserId)) {
                dao.updateOrderStatusWithReason(orderId, "Đã hủy", reason);
                response.sendRedirect(request.getContextPath() + "/account?msg=success");
            } else {
                response.sendRedirect(request.getContextPath() + "/account?msg=error");
            }
        } catch (NumberFormatException ex) {
            response.sendRedirect(request.getContextPath() + "/account?msg=error");
        } catch (Exception ex) {
            getServletContext().log("Failed to cancel customer order.", ex);
            response.sendRedirect(request.getContextPath() + "/account?msg=error");
        }
    }
}
