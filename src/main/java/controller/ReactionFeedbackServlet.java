package controller;

import dal.FeedbackDAO;
import model.User; // Bạn đang dùng model.User cho tài khoản đăng nhập
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "ReactionFeedbackServlet", urlPatterns = {"/reaction-feedback"})
public class ReactionFeedbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("acc");


        if (loginUser == null) {
            response.getWriter().write("login_required");
            return;
        }

        try {
            int feedbackId = Integer.parseInt(request.getParameter("feedbackId"));
            int type = Integer.parseInt(request.getParameter("type")); // 1: Like, -1: Dislike

            FeedbackDAO dao = new FeedbackDAO();

            String result = dao.toggleReaction(feedbackId, loginUser.getUser_id(), type);

            // Trả trực tiếp kết quả (liked / disliked / cleared) về cho AJAX xử lý đổi màu
            response.getWriter().write(result);
        } catch (Exception e) {
            response.getWriter().write("error");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}