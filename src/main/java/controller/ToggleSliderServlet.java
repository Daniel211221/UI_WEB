package controller;

import dal.SliderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "ToggleSliderServlet", urlPatterns = {"/toggle-slider"})
public class ToggleSliderServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        int newStatus = Integer.parseInt(request.getParameter("status")); // Lấy trực tiếp từ JSP

        SliderDAO dao = new SliderDAO();
        dao.updateSliderStatus(id, newStatus);

        response.sendRedirect("admin-slider");
    }
}