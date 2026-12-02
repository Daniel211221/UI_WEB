package controller;

import dal.SliderDAO;
import model.Slider;
import model.User;
import utils.CsrfTokenUtil;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "AdminSliderServlet", urlPatterns = {"/admin-slider"})
public class AdminSliderServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || (admin.getRole_id() != 1 && admin.getRole_id() != 2)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        CsrfTokenUtil.ensureToken(session);
        SliderDAO dao = new SliderDAO();
        List<Slider> listS = dao.getAllSliders();
        request.setAttribute("listS", listS);
        request.getRequestDispatcher("admin_slider.jsp").forward(request, response);
    }
}
