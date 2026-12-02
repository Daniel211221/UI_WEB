package controller;

import dal.SliderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import model.User;
import utils.CsrfTokenUtil;

@WebServlet(name = "AddSliderServlet", urlPatterns = {"/add-slider"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class AddSliderServlet extends HttpServlet {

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
        request.getRequestDispatcher("admin_add_slider.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || (admin.getRole_id() != 1 && admin.getRole_id() != 2)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        if (CsrfTokenUtil.rejectIfInvalid(request, response)) {
            return;
        }

        // Lấy thông tin text từ Form
        String title = request.getParameter("title");
        String statusStr = request.getParameter("status");
        int status = (statusStr != null) ? Integer.parseInt(statusStr) : 1;

        // Xử lý lấy file ảnh
        Part filePart = request.getPart("imageFile");
        String fileName = filePart.getSubmittedFileName();

        if (fileName != null && !fileName.isEmpty()) {
            // 1. Xác định đường dẫn thư mục images/sliders trong dự án
            String uploadPath = getServletContext().getRealPath("/") + "images" + File.separator + "sliders";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs(); // Tạo thư mục nếu chưa có
            }

            // 2. Lưu file vật lý vào ổ đĩa
            String filePath = uploadPath + File.separator + fileName;
            filePart.write(filePath);

            // 3. Đường dẫn lưu vào Database
            String imageUrlForDB = "images/sliders/" + fileName;

            // 4. Lưu thông tin xuống Database
            SliderDAO dao = new SliderDAO();
            dao.addSlider(title, imageUrlForDB, status);

            // Gửi thông báo thành công vào Session
            request.getSession().setAttribute("message", "Thêm banner thành công!");
        }

        // Chuyển hướng về trang danh sách
        response.sendRedirect("admin-slider");
    }
}