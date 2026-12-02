package controller;

import dal.UserDAO;
import model.User;
import utils.CsrfTokenUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "BlockUserServlet", urlPatterns = {"/block-user"})
public class BlockUserServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("acc");
        if (currentUser == null || (currentUser.getRole_id() != 1 && currentUser.getRole_id() != 2)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        if (CsrfTokenUtil.rejectIfInvalid(request, response)) return;

        try {
            int targetId = Integer.parseInt(request.getParameter("id"));
            String action = request.getParameter("action");
            UserDAO dao = new UserDAO();
            User targetUser = dao.getUserById(targetId);
            if (targetUser == null || currentUser.getUser_id() == targetUser.getUser_id()) {
                response.sendRedirect(request.getContextPath() + "/admin-users?error=self_action");
                return;
            }
            // Manager (role 2) may only manage customers (role 0); admin (role 1) may manage others.
            if (currentUser.getRole_id() == 2 && targetUser.getRole_id() != 0) {
                response.sendRedirect(request.getContextPath() + "/admin-users?error=unauthorized");
                return;
            }
            if ("block".equals(action)) {
                dao.updateUserStatus(targetId, 0);
            } else if ("unblock".equals(action)) {
                dao.updateUserStatus(targetId, 1);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/admin-users");
        } catch (NumberFormatException ex) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
