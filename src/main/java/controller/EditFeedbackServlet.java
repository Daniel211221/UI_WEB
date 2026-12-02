package controller;

import dal.FeedbackDAO;
import dal.FeedbackAnalysisDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Feedback;
import model.User;
import service.FeedbackSentimentCoordinator;

@WebServlet(name = "EditFeedbackServlet", urlPatterns = {"/edit-feedback"})
public class EditFeedbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        // Authentication is enforced on the server; never trust an owner ID from the form.
        HttpSession session = request.getSession(false);
        User loginUser = (session == null) ? null : (User) session.getAttribute("acc");
        if (loginUser == null || loginUser.getUser_id() <= 0) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int feedbackId;
        int productId;
        int rating;
        try {
            feedbackId = Integer.parseInt(request.getParameter("feedbackId"));
            productId = Integer.parseInt(request.getParameter("productId"));
            rating = Integer.parseInt(request.getParameter("rating"));
        } catch (NumberFormatException ex) {
            session.setAttribute("errorFb", "Thông tin đánh giá không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        if (feedbackId <= 0 || productId <= 0 || rating < 1 || rating > 5) {
            session.setAttribute("errorFb", "Thông tin đánh giá không hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/detail?pid=" + Math.max(productId, 1));
            return;
        }

        String comment = request.getParameter("comment");

        FeedbackDAO fbDAO = new FeedbackDAO();
        Feedback fb = new Feedback();
        fb.setFeedback_id(feedbackId);
        fb.setRating(rating);
        fb.setComment(comment);

        // The DAO enforces feedback_id + authenticated owner user_id + edit_count = 0 atomically.
        boolean isUpdated = fbDAO.updateFeedback(fb, loginUser.getUser_id());

        if (!isUpdated) {
            // Keep the response generic so the endpoint does not reveal whether another
            // user's feedback exists or whether the one-time edit has already been used.
            session.setAttribute("errorFb",
                    "Không thể cập nhật đánh giá này. Đánh giá không tồn tại, không thuộc tài khoản của bạn hoặc đã được chỉnh sửa.");
        } else {
            // Nội dung đã đổi nên nhãn AI/admin cũ không còn giá trị.
            new FeedbackAnalysisDAO().deleteAnalysis(feedbackId);
            FeedbackSentimentCoordinator.analyzeAndStore(feedbackId, comment);
            session.setAttribute("successFb", "Cập nhật đánh giá thành công!");
        }

        response.sendRedirect(request.getContextPath() + "/detail?pid=" + productId);
    }
}
