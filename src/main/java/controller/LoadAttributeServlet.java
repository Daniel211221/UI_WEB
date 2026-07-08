package controller;

import dal.AttributeDAO;
import model.Attribute;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/load-attributes")
public class LoadAttributeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int categoryId = Integer.parseInt(request.getParameter("cid"));
        AttributeDAO dao = new AttributeDAO();
        List<Attribute> list = dao.getAttributesByCategory(categoryId);

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        for (Attribute a : list) {
            out.println("<option value='" + a.getAttribute_id() + "'>" + a.getAttribute_name() + "</option>");
        }
    }
}