package controller;

import dal.SliderDAO;
import model.Slider;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "AdminSliderServlet", urlPatterns = {"/admin-slider"})
public class AdminSliderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Gọi DAO lấy danh sách
        SliderDAO dao = new SliderDAO();
        List<Slider> listS = dao.getAllSliders();

        // Gửi sang JSP
        request.setAttribute("listS", listS);
        request.getRequestDispatcher("admin_slider.jsp").forward(request, response);
    }
}