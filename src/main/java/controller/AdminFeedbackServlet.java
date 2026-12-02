package controller;

import dal.FeedbackDAO;
import dal.FeedbackAnalysisDAO;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Feedback;
import model.FeedbackAnalysis;
import model.User;
import service.SentimentService;
import utils.CsrfTokenUtil;

@WebServlet(name = "AdminFeedbackServlet", urlPatterns = {"/admin/feedback"})
public class AdminFeedbackServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("acc");

        if (loginUser == null || (loginUser.getRole_id() != 1 && loginUser.getRole_id() != 2)) {
            response.sendRedirect("../login.jsp");
            return;
        }

        CsrfTokenUtil.ensureToken(session);

        FeedbackDAO fbDAO = new FeedbackDAO();
        List<Feedback> allFeedbacks = fbDAO.getAllFeedbacks();

        FeedbackAnalysisDAO analysisDAO = new FeedbackAnalysisDAO();
        Map<Integer, FeedbackAnalysis> analysisMap = analysisDAO.getAllAsMap();
        for (Feedback feedback : allFeedbacks) {
            feedback.setAnalysis(analysisMap.get(feedback.getFeedback_id()));
        }

        request.setAttribute("allFeedbacks", allFeedbacks);
        request.setAttribute("analysisTableReady", analysisDAO.isTableAvailable());
        request.setAttribute("sentimentModelReady", SentimentService.getInstance().isAvailable());
        request.setAttribute("sentimentModelVersion", SentimentService.getInstance().getModelVersion());
        request.getRequestDispatcher("/admin_feedback.jsp").forward(request, response);
    }
}
