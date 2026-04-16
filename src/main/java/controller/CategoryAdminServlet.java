package controller;

import dal.CategoryDAO;
import model.Category;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "CategoryAdminServlet", urlPatterns = {"/admin/category"})
public class CategoryAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        CategoryDAO dao = new CategoryDAO();
        String action = request.getParameter("action");

        // Trường hợp XÓA
        if ("delete".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                dao.delete(id);

                // 🔥 thêm dòng này
                request.getSession().removeAttribute("listC");

                response.sendRedirect("category?msg=success");
            } catch (Exception e) {
                response.sendRedirect("category?msg=error");
            }
            return;
        }

        // Mặc định: Hiển thị danh sách
        List<Category> list = dao.getAll();
        request.setAttribute("listC", list);
        request.getRequestDispatcher("/admin_category.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        CategoryDAO dao = new CategoryDAO();

        try {
            String mode = request.getParameter("mode");

            String name = request.getParameter("name");
            String desc = request.getParameter("description");
            int parentId = Integer.parseInt(request.getParameter("parentId"));
            String group = request.getParameter("groupName");

            Category c = new Category();

            // ✅ Chỉ set ID khi EDIT
            if ("edit".equals(mode)) {
                int id = Integer.parseInt(request.getParameter("id"));
                c.setCategory_id(id);
            }

            c.setCategory_name(name);
            c.setDescription(desc);
            c.setParent_id(parentId);
            c.setGroup_name(group);

            // ✅ insert / update
            if ("edit".equals(mode)) {
                dao.update(c);
            } else {
                dao.insert(c);
            }

            // 🔥 QUAN TRỌNG: refresh menu
            request.getSession().removeAttribute("listC");

            response.sendRedirect("category?msg=done");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("category?msg=fail");
        }
    }
}