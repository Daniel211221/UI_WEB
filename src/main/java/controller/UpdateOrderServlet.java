package controller;

import dal.OrderDAO;
import model.User;
import utils.CsrfTokenUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "UpdateOrderServlet", urlPatterns = {"/update-order"})
public class UpdateOrderServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || (admin.getRole_id() != 1 && admin.getRole_id() != 2)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        if (CsrfTokenUtil.rejectIfInvalid(request, response)) return;
        request.setCharacterEncoding("UTF-8");
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String trackingNum = request.getParameter("trackingNum");
            if (trackingNum == null || trackingNum.trim().isEmpty()) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            new OrderDAO().updateStatusAndTracking(orderId, "Đang giao hàng", trackingNum.trim());
            response.sendRedirect(request.getContextPath() + "/admin-orders");
        } catch (NumberFormatException ex) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
