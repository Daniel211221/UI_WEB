package controller;

import dal.FeedbackAnalysisDAO;
import dal.FeedbackDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.Feedback;
import model.FeedbackReply;
import model.User;
import service.FeedbackSentimentCoordinator;
import service.SentimentService;

@WebServlet(name = "AdminActionFeedbackServlet", urlPatterns = {"/admin/feedback-action"})
public class AdminActionFeedbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User loginUser = requireAdmin(session, response);
        if (loginUser == null) {
            return;
        }

        String action = request.getParameter("action");
        FeedbackDAO fbDAO = new FeedbackDAO();
        FeedbackAnalysisDAO analysisDAO = new FeedbackAnalysisDAO();

        if ("reanalyzeAll".equals(action)) {
            if (!SentimentService.getInstance().isAvailable() || !analysisDAO.isTableAvailable()) {
                session.setAttribute("errorSvm", "Chưa thể phân tích: hãy kiểm tra model và chạy file migration SQL.");
            } else {
                List<Feedback> feedbacks = fbDAO.getAllFeedbacks();
                int successCount = FeedbackSentimentCoordinator.reanalyzeAll(feedbacks);
                session.setAttribute("successSvm",
                        "Đã phân tích " + successCount + "/" + feedbacks.size() + " đánh giá bằng SVM.");
            }
            redirectToFeedback(request, response);
            return;
        }

        int feedbackId;
        try {
            feedbackId = Integer.parseInt(request.getParameter("feedbackId"));
        } catch (NumberFormatException ex) {
            session.setAttribute("errorSvm", "Mã feedback không hợp lệ.");
            redirectToFeedback(request, response);
            return;
        }

        if ("hide".equals(action)) {
            fbDAO.updateFeedbackStatus(feedbackId, FeedbackDAO.STATUS_HIDE);
        } else if ("show".equals(action)) {
            fbDAO.updateFeedbackStatus(feedbackId, FeedbackDAO.STATUS_SHOW);
        } else if ("delete".equals(action)) {
            fbDAO.deleteFeedback(feedbackId);
        } else if ("reply".equals(action)) {
            String replyText = request.getParameter("replyText");
            FeedbackReply reply = new FeedbackReply();
            reply.setFeedback_id(feedbackId);
            reply.setAdmin_id(loginUser.getUser_id());
            reply.setReply_text(replyText);
            fbDAO.insertOrUpdateReply(reply);
            analysisDAO.markHandled(feedbackId);
        } else if ("overrideSentiment".equals(action)) {
            String finalLabel = request.getParameter("finalLabel");
            if (analysisDAO.setFinalLabel(feedbackId, finalLabel)) {
                session.setAttribute("successSvm", "Đã lưu nhãn cảm xúc do quản trị viên xác nhận.");
            } else {
                session.setAttribute("errorSvm", "Không thể sửa nhãn. Feedback có thể chưa được SVM phân tích.");
            }
        } else if ("clearSentimentOverride".equals(action)) {
            if (analysisDAO.clearFinalLabel(feedbackId)) {
                session.setAttribute("successSvm", "Đã khôi phục nhãn do SVM dự đoán.");
            } else {
                session.setAttribute("errorSvm", "Không thể khôi phục nhãn SVM.");
            }
        } else if ("reanalyzeOne".equals(action)) {
            Feedback feedback = findFeedback(fbDAO.getAllFeedbacks(), feedbackId);
            if (feedback != null && FeedbackSentimentCoordinator.analyzeAndStore(feedbackId, feedback.getComment())) {
                session.setAttribute("successSvm", "Đã phân tích lại feedback #" + feedbackId + ".");
            } else {
                session.setAttribute("errorSvm", "Không thể phân tích lại feedback #" + feedbackId + ".");
            }
        }

        redirectToFeedback(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        if (requireAdmin(session, response) == null) {
            return;
        }

        String action = request.getParameter("action");
        int feedbackId;
        try {
            feedbackId = Integer.parseInt(request.getParameter("fid"));
        } catch (NumberFormatException ex) {
            redirectToFeedback(request, response);
            return;
        }

        FeedbackDAO fbDAO = new FeedbackDAO();
        if ("hide".equals(action)) {
            fbDAO.updateFeedbackStatus(feedbackId, FeedbackDAO.STATUS_HIDE);
        } else if ("delete".equals(action)) {
            fbDAO.deleteFeedback(feedbackId);
        }

        redirectToFeedback(request, response);
    }

    private User requireAdmin(HttpSession session, HttpServletResponse response) throws IOException {
        User loginUser = (User) session.getAttribute("acc");
        if (loginUser == null || (loginUser.getRole_id() != 1 && loginUser.getRole_id() != 2)) {
            response.sendRedirect("../login.jsp");
            return null;
        }
        return loginUser;
    }

    private Feedback findFeedback(List<Feedback> feedbacks, int feedbackId) {
        for (Feedback feedback : feedbacks) {
            if (feedback.getFeedback_id() == feedbackId) {
                return feedback;
            }
        }
        return null;
    }

    private void redirectToFeedback(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/admin/feedback");
    }
}
