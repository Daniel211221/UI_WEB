package controller;

import dal.CategoryDAO;
import dal.BrandDAO;
import dal.AttributeDAO;

import model.Category;
import model.Brand;
import model.Attribute;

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

        CategoryDAO catDAO = new CategoryDAO();
        BrandDAO brandDAO = new BrandDAO();
        AttributeDAO attrDAO = new AttributeDAO();

        String action = request.getParameter("action");
        String type = request.getParameter("type");

        // ================= XỬ LÝ XÓA DỮ LIỆU (GET) =================
        if ("delete".equals(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));

                if ("category".equals(type) || type == null) {
                    catDAO.delete(id);
                } else if ("brand".equals(type)) {
                    brandDAO.delete(id);
                } else if ("attribute".equals(type)) {
                    attrDAO.delete(id);
                }

                request.getSession().removeAttribute("listC");
                response.sendRedirect("category?msg=success");
            } catch (Exception e) {
                response.sendRedirect("category?msg=error");
            }
            return;
        }

        List<Category> list = catDAO.getAllCategory();
        request.setAttribute("listC", list);
        request.getRequestDispatcher("/admin_category.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        CategoryDAO catDAO = new CategoryDAO();
        BrandDAO brandDAO = new BrandDAO();
        AttributeDAO attrDAO = new AttributeDAO();

        try {
            String mode = request.getParameter("mode");
            String type = request.getParameter("type");
            String name = request.getParameter("name");

            // ================= 1. XỬ LÝ CHO CATEGORY GỐC =================
            if ("category".equals(type) || type == null) {
                Category c = new Category();
                c.setCategory_name(name);

                if ("edit".equals(mode)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    c.setCategory_id(id);
                    catDAO.update(c);
                } else {
                    catDAO.insert(c);
                }
            }

            // ================= 2. XỬ LÝ CHO BRAND =================
            else if ("brand".equals(type)) {
                if ("edit".equals(mode)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    brandDAO.updateBrandName(id, name);
                } else {
                    int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                    brandDAO.insertBrand(name, categoryId);
                }
            }

            // ================= 3. XỬ LÝ CHO ATTRIBUTE =================
            else if ("attribute".equals(type)) {
                if ("edit".equals(mode)) {
                    int id = Integer.parseInt(request.getParameter("id"));
                    attrDAO.updateAttributeName(id, name);
                } else {
                    int categoryId = Integer.parseInt(request.getParameter("categoryId"));
                    attrDAO.insertAttribute(name, categoryId);
                }
            }

            request.getSession().removeAttribute("listC");
            response.sendRedirect("category?msg=done");

        } catch (Exception e) {
            System.out.println("Lỗi doPost CategoryAdmin: " + e.getMessage());
            response.sendRedirect("category?msg=fail");
        }
    }
}