package controller;

import dal.SliderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "DeleteSliderServlet", urlPatterns = {"/delete-slider"})
public class DeleteSliderServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));

        SliderDAO dao = new SliderDAO();
        dao.deleteSlider(id);

        response.sendRedirect("admin-slider");
    }
}
