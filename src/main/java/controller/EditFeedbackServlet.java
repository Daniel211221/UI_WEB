package controller;

import dal.FeedbackDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Feedback;

@WebServlet(name = "EditFeedbackServlet", urlPatterns = {"/edit-feedback"})
public class EditFeedbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        int feedbackId = Integer.parseInt(request.getParameter("feedbackId"));
        int productId = Integer.parseInt(request.getParameter("productId"));
        int rating = Integer.parseInt(request.getParameter("rating"));
        String comment = request.getParameter("comment");

        FeedbackDAO fbDAO = new FeedbackDAO();
        Feedback fb = new Feedback();
        fb.setFeedback_id(feedbackId);
        fb.setRating(rating);
        fb.setComment(comment);

        boolean isUpdated = fbDAO.updateFeedback(fb);

        HttpSession session = request.getSession();
        if (!isUpdated) {
            session.setAttribute("errorFb", "Bạn chỉ được chỉnh sửa đánh giá tối đa 1 lần!");
        } else {
            session.setAttribute("successFb", "Cập nhật đánh giá thành công!");
        }

        response.sendRedirect("detail?pid=" + productId);
    }
}