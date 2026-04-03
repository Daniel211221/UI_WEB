package controller;

import dal.SliderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "AddSliderServlet", urlPatterns = {"/add-slider"})
public class AddSliderServlet extends HttpServlet {

    // Mở trang nhập thông tin
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("admin_add_slider.jsp").forward(request, response);
    }

    // Xử lý khi nhấn nút "Lưu" trên form
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String title = request.getParameter("title");
        String imageUrl = request.getParameter("imageUrl");
        int status = Integer.parseInt(request.getParameter("status"));

        SliderDAO dao = new SliderDAO();
        dao.addSlider(title, imageUrl, status);

        response.sendRedirect("admin-slider");
    }
}
