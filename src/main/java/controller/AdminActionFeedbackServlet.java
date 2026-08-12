package controller;

import dal.FeedbackDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.FeedbackReply;
import model.User;

@WebServlet(name = "AdminActionFeedbackServlet", urlPatterns = {"/admin/feedback-action"})
public class AdminActionFeedbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("acc");

        if (loginUser == null || loginUser.getRole_id() != 1 && loginUser.getRole_id() != 2) {
            response.sendRedirect("../login.jsp");
            return;
        }

        String action = request.getParameter("action");
        int feedbackId = Integer.parseInt(request.getParameter("feedbackId"));
        FeedbackDAO fbDAO = new FeedbackDAO();

        if ("hide".equals(action)) {
            fbDAO.updateFeedbackStatus(feedbackId, FeedbackDAO.STATUS_HIDE);
        }
        else if ("show".equals(action)) {
            fbDAO.updateFeedbackStatus(feedbackId, FeedbackDAO.STATUS_SHOW);
        }
        else if ("delete".equals(action)) {
            fbDAO.deleteFeedback(feedbackId);
        }
        else if ("reply".equals(action)) {
            String replyText = request.getParameter("replyText");
            FeedbackReply reply = new FeedbackReply();
            reply.setFeedback_id(feedbackId);
            reply.setAdmin_id(loginUser.getUser_id());
            reply.setReply_text(replyText);

            fbDAO.insertOrUpdateReply(reply);
        }

        response.sendRedirect(request.getContextPath() + "/admin/feedback");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        int feedbackId = Integer.parseInt(request.getParameter("fid"));
        FeedbackDAO fbDAO = new FeedbackDAO();

        if ("hide".equals(action)) {
            fbDAO.updateFeedbackStatus(feedbackId, FeedbackDAO.STATUS_HIDE);
        } else if ("delete".equals(action)) {
            fbDAO.deleteFeedback(feedbackId);
        }

        response.sendRedirect(request.getContextPath() + "/admin/feedback");
    }
}