
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/UserDashboardServlet")
public class UserDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String search = request.getParameter("search");

        if (search == null) {
            search = "";
        }

        List<Map<String, Object>> products = new ArrayList<>();

        String sql = "SELECT Product_id, Product_name, category, Price, " +
                     "quantity, image, description " +
                     "FROM products WHERE status = 'Active' ";

        if (!search.trim().isEmpty()) {
            sql += "AND Product_name LIKE ? ";
        }

        sql += "ORDER BY Product_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                if (!search.trim().isEmpty()) {
                    ps.setString(1, "%" + search.trim() + "%");
                }

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> product = new HashMap<>();

                        product.put("productId", rs.getInt("Product_id"));
                        product.put("productName", rs.getString("Product_name"));
                        product.put("category", rs.getString("category"));
                        product.put("price", rs.getDouble("Price"));
                        product.put("quantity", rs.getInt("quantity"));
                        product.put("image", rs.getString("image"));
                        product.put("description", rs.getString("description"));

                        products.add(product);
                    }
                }
            }

            request.setAttribute("products", products);
            request.setAttribute("search", search);

            request.getRequestDispatcher("/userDashboard.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Unable to load products", e);
        }
    }
}
