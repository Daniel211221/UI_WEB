package controller;

import dal.CategoryDAO;
import dal.ProductDAO;
import dal.FeedbackDAO;
import model.Category;
import model.Product;
import model.Feedback;
import model.FeedbackMedia;
import model.FeedbackReply;
import model.User; // ĐÃ THÊM: Import lớp User để check login
import service.BehaviorTrackingService;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession; // ĐÃ THÊM: Import HttpSession

@WebServlet(name = "DetailServlet", urlPatterns = {"/detail"})
public class DetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pidRaw = request.getParameter("pid");
        String starParam = request.getParameter("star");

        ProductDAO pdao = new ProductDAO();
        CategoryDAO cdao = new CategoryDAO();
        FeedbackDAO fbdao = new FeedbackDAO();

        try {
            int id = Integer.parseInt(pidRaw);

            Product p = pdao.getProductById(id);

            if (p != null) {
                // Track a valid product-detail view; tracking failures must not break the page.
                BehaviorTrackingService.trackProductView(request, id);
                List<String> productImages = pdao.getProductImages(id);
                request.setAttribute("productImages", productImages);

                Category currCate = cdao.getCategoryById(p.getCategory_id());
                request.setAttribute("currCate", currCate);

                dal.BrandDAO bdao = new dal.BrandDAO();
                String brandName = bdao.getBrandNameById(p.getBrand_id());
                request.setAttribute("detailBrandName", brandName);

                List<Product> listRelated = pdao.getRelatedProducts(p.getCategory_id(), p.getBrand_id(), p.getAttribute_id(), id);
                request.setAttribute("listRelated", listRelated);

                request.setAttribute("detail", p);

                // =========================================================================
                // TÍCH HỢP DỮ LIỆU ĐÁNH GIÁ (FEEDBACK SYSTEM)
                // =========================================================================

                int totalFb = fbdao.getTotalFeedbackCount(id);
                double avgRating = fbdao.getAverageRating(id);
                request.setAttribute("totalFb", totalFb);
                request.setAttribute("avgRating", avgRating);

                Map<Integer, Integer> starStats = fbdao.getStarStatistics(id);
                request.setAttribute("starStats", starStats);

                request.setAttribute("star5", starStats.getOrDefault(5, 0));
                request.setAttribute("star4", starStats.getOrDefault(4, 0));
                request.setAttribute("star3", starStats.getOrDefault(3, 0));
                request.setAttribute("star2", starStats.getOrDefault(2, 0));
                request.setAttribute("star1", starStats.getOrDefault(1, 0));

                HttpSession session = request.getSession();
                User loginUser = (User) session.getAttribute("acc");
                int currentUserId = (loginUser != null) ? loginUser.getUser_id() : 0;

                List<Feedback> feedbackList;
                if (starParam != null && !starParam.isEmpty()) {
                    int starFilter = Integer.parseInt(starParam);
                    feedbackList = fbdao.getFeedbacksByProductIdAndStar(id, starFilter, currentUserId);
                } else {
                    feedbackList = fbdao.getFeedbacksByProductId(id, currentUserId);
                }
                request.setAttribute("feedbackList", feedbackList);

                Map<Integer, List<FeedbackMedia>> mediaMap = new HashMap<>();
                Map<Integer, FeedbackReply> replyMap = new HashMap<>();

                for (Feedback fb : feedbackList) {
                    mediaMap.put(fb.getFeedback_id(), fbdao.getMediaByFeedbackId(fb.getFeedback_id()));
                    replyMap.put(fb.getFeedback_id(), fbdao.getReplyByFeedbackId(fb.getFeedback_id()));
                }
                request.setAttribute("mediaMap", mediaMap);
                request.setAttribute("replyMap", replyMap);
                // =========================================================================

            }

        } catch (NumberFormatException e) {
            System.err.println("Lỗi định dạng ID: " + e.getMessage());
        }

        List<Category> listC = cdao.getAllCategory();
        request.setAttribute("listC", listC);

        request.getRequestDispatcher("detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}