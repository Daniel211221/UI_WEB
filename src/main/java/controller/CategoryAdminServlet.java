package controller;

import dal.CategoryDAO;
import dal.BrandDAO;
import dal.AttributeDAO;
import model.Category;
import model.User;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import utils.CsrfTokenUtil;

@WebServlet(name = "CategoryAdminServlet", urlPatterns = {"/admin/category"})
public class CategoryAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        if (!requireAdmin(session, response)) {
            return;
        }
        // Legacy GET delete links are deliberately disabled.
        if ("delete".equals(request.getParameter("action"))) {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        CsrfTokenUtil.ensureToken(session);

        CategoryDAO catDAO = new CategoryDAO();
        List<Category> list = catDAO.getAllCategory();
        request.setAttribute("listC", list);
        request.getRequestDispatcher("/admin_category.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        if (!requireAdmin(session, response)) {
            return;
        }
        if (CsrfTokenUtil.rejectIfInvalid(request, response)) {
            return;
        }

        CategoryDAO catDAO = new CategoryDAO();
        BrandDAO brandDAO = new BrandDAO();
        AttributeDAO attrDAO = new AttributeDAO();

        try {
            String mode = request.getParameter("mode");
            String type = request.getParameter("type");

            if ("delete".equals(mode)) {
                int id = Integer.parseInt(request.getParameter("id"));
                if ("category".equals(type)) {
                    catDAO.delete(id);
                } else if ("brand".equals(type)) {
                    brandDAO.delete(id);
                } else if ("attribute".equals(type)) {
                    attrDAO.delete(id);
                } else {
                    throw new IllegalArgumentException("Loại dữ liệu cần xóa không hợp lệ.");
                }
                session.removeAttribute("listC");
                response.sendRedirect(request.getContextPath() + "/admin/category?msg=success");
                return;
            }

            String name = request.getParameter("name");
            if (name == null || name.trim().isEmpty()) {
                throw new IllegalArgumentException("Tên dữ liệu không được để trống.");
            }

            if ("category".equals(type) || type == null) {
                Category c = new Category();
                c.setCategory_name(name.trim());
                if ("edit".equals(mode)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    c.setCategory_id(id);
                    catDAO.update(c);
                } else if ("add".equals(mode)) {
                    catDAO.insert(c);
                } else {
                    throw new IllegalArgumentException("Thao tác danh mục không hợp lệ.");
                }
            } else if ("brand".equals(type)) {
                if ("edit".equals(mode)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    brandDAO.updateBrandName(id, name.trim());
                } else if ("add".equals(mode)) {
                    int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                    brandDAO.insertBrand(name.trim(), categoryId);
                } else {
                    throw new IllegalArgumentException("Thao tác thương hiệu không hợp lệ.");
                }
            } else if ("attribute".equals(type)) {
                if ("edit".equals(mode)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    attrDAO.updateAttributeName(id, name.trim());
                } else if ("add".equals(mode)) {
                    int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                    attrDAO.insertAttribute(name.trim(), categoryId);
                } else {
                    throw new IllegalArgumentException("Thao tác thuộc tính không hợp lệ.");
                }
            } else {
                throw new IllegalArgumentException("Loại dữ liệu không hợp lệ.");
            }

            session.removeAttribute("listC");
            response.sendRedirect(request.getContextPath() + "/admin/category?msg=done");
        } catch (Exception e) {
            getServletContext().log("Lỗi doPost CategoryAdmin", e);
            response.sendRedirect(request.getContextPath() + "/admin/category?msg=fail");
        }
    }

    private boolean requireAdmin(HttpSession session, HttpServletResponse response) throws IOException {
        User current = (User) session.getAttribute("acc");
        if (current == null || (current.getRole_id() != 1 && current.getRole_id() != 2)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return false;
        }
        return true;
    }
}
