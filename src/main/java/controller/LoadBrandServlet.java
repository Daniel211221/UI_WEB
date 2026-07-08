package controller;

import dal.BrandDAO;
import model.Brand;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/load-brands")
public class LoadBrandServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        int categoryId =
                Integer.parseInt(request.getParameter("cid"));

        BrandDAO dao = new BrandDAO();
        List<Brand> list = dao.getBrandsByCategory(categoryId);

        response.setContentType("text/html;charset=UTF-8");

        PrintWriter out = response.getWriter();

        out.println("<option value=''>-- Chọn thương hiệu --</option>");

        for (Brand b : list) {
            out.println(
                    "<option value='" + b.getBrand_id() + "'>"
                            + b.getBrand_name()
                            + "</option>"
            );
        }
    }
}