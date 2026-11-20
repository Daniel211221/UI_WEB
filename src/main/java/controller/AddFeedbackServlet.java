package controller;

import dal.FeedbackDAO;
import java.io.File;
import java.io.IOException;
import java.util.Collection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import model.Feedback;
import model.FeedbackMedia;
import model.User;
import service.FeedbackSentimentCoordinator;

@WebServlet(name = "AddFeedbackServlet", urlPatterns = {"/add-feedback"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
        maxFileSize = 1024 * 1024 * 50,       // 50MB
        maxRequestSize = 1024 * 1024 * 100    // 100MB
)
public class AddFeedbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("acc");

        if (loginUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = loginUser.getUser_id(); // Đồng bộ thuộc tính user_id
        int productId = Integer.parseInt(request.getParameter("productId"));
        int rating = Integer.parseInt(request.getParameter("rating"));
        String comment = request.getParameter("comment");

        FeedbackDAO fbDAO = new FeedbackDAO();

        if (fbDAO.hasUserReviewedProduct(userId, productId)) {
            session.setAttribute("errorFb", "Bạn đã đánh giá sản phẩm này rồi, chỉ được chỉnh sửa!");
            response.sendRedirect("detail?pid=" + productId);
            return;
        }

        boolean isPurchased = fbDAO.checkUserPurchased(userId, productId);

        Feedback fb = new Feedback();
        fb.setProduct_id(productId);
        fb.setUser_id(userId);
        fb.setRating(rating);
        fb.setComment(comment);
        fb.setPurchased(isPurchased);

        int generatedFeedbackId = fbDAO.insertFeedback(fb);

        if (generatedFeedbackId > 0) {
            // Phân loại cảm xúc đồng bộ qua mô hình SVM; nếu dịch vụ phân tích gặp sự cố thì đánh giá gốc vẫn được bảo toàn.
            FeedbackSentimentCoordinator.analyzeAndStore(generatedFeedbackId, comment);

            String uploadPath = request.getServletContext().getRealPath("") + File.separator + "images" + File.separator + "feedbacks";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            Collection<Part> parts = request.getParts();
            int imgCount = 0;

            for (Part part : parts) {
                String partName = part.getName();
                String fileName = getFileName(part);

                // Kiểm tra xem part có chứa file dữ liệu thực tế không
                if (fileName != null && !fileName.isEmpty() && part.getSize() > 0) {

                    // 1. Xử lý ô TẢI ẢNH RIÊNG (Tên input là imageFiles - cho phép multiple)
                    if ("imageFiles".equals(partName) && imgCount < 3) {
                        String contentType = part.getContentType();
                        if (contentType != null && contentType.startsWith("image/")) {

                            String newFileName = System.currentTimeMillis() + "_img_" + fileName;
                            String filePath = uploadPath + File.separator + newFileName;
                            part.write(filePath);

                            String dbPath = "images/feedbacks/" + newFileName;
                            FeedbackMedia media = new FeedbackMedia();
                            media.setFeedback_id(generatedFeedbackId);
                            media.setMedia_url(dbPath);
                            media.setMedia_type("image");

                            fbDAO.insertFeedbackMedia(media);
                            imgCount++;
                        }
                    }

                    // 2. Xử lý ô TẢI VIDEO RIÊNG (Tên input là videoFile)
                    else if ("videoFile".equals(partName)) {
                        String contentType = part.getContentType();
                        if (contentType != null && contentType.startsWith("video/")) {

                            String newFileName = System.currentTimeMillis() + "_vid_" + fileName;
                            String filePath = uploadPath + File.separator + newFileName;
                            part.write(filePath);

                            String dbPath = "images/feedbacks/" + newFileName;
                            FeedbackMedia media = new FeedbackMedia();
                            media.setFeedback_id(generatedFeedbackId);
                            media.setMedia_url(dbPath);
                            media.setMedia_type("video");

                            fbDAO.insertFeedbackMedia(media);
                        }
                    }
                }
            }
            session.setAttribute("successFb", "Gửi đánh giá thành công!");
        } else {
            session.setAttribute("errorFb", "Có lỗi xảy ra trong quá trình gửi đánh giá!");
        }

        response.sendRedirect("detail?pid=" + productId);
    }

    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp == null) return null;
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return null;
    }
}
