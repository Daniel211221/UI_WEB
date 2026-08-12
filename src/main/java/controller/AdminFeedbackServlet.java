package controller;

import dal.FeedbackDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Feedback;
import model.User;

@WebServlet(name = "AdminFeedbackServlet", urlPatterns = {"/admin/feedback"})
public class AdminFeedbackServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("acc");

        if (loginUser == null || loginUser.getRole_id() != 1 && loginUser.getRole_id() != 2) {
            response.sendRedirect("../login.jsp");
            return;
        }

        FeedbackDAO fbDAO = new FeedbackDAO();
        List<Feedback> allFeedbacks = fbDAO.getAllFeedbacks();

        request.setAttribute("allFeedbacks", allFeedbacks);
        request.getRequestDispatcher("/admin_feedback.jsp").forward(request, response);
    }
}