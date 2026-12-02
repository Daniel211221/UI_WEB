package controller;

import dal.SliderDAO;
import model.User;
import utils.CsrfTokenUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "ToggleSliderServlet", urlPatterns = {"/toggle-slider"})
public class ToggleSliderServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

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
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            int newStatus = Integer.parseInt(request.getParameter("status"));
            if (newStatus != 0 && newStatus != 1) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            new SliderDAO().updateSliderStatus(id, newStatus);
            response.sendRedirect(request.getContextPath() + "/admin-slider");
        } catch (NumberFormatException ex) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
