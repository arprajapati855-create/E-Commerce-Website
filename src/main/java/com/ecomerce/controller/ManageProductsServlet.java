
package com.ecomerce.controller;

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
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/ManageProductsServlet")
public class ManageProductsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // Admin Login Check
        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("userId") == null
                || !Integer.valueOf(0).equals(
                        session.getAttribute("userType"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        List<Map<String, Object>> products = new ArrayList<>();

        int totalProducts = 0;
        int inStockProducts = 0;
        int outOfStockProducts = 0;

        String sql =
                "SELECT Product_id, Product_name, category, "
                + "Price, quantity, image, description "
                + "FROM products ORDER BY Product_id DESC";

        String countSQL =
                "SELECT COUNT(*) AS total, "
                + "COALESCE(SUM(CASE WHEN quantity > 0 "
                + "THEN 1 ELSE 0 END),0) AS inStock, "
                + "COALESCE(SUM(CASE WHEN quantity <= 0 "
                + "THEN 1 ELSE 0 END),0) AS outStock "
                + "FROM products";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new ServletException(
                        "Database connection not available");
            }

            // Product Statistics
            try (PreparedStatement ps =
                    con.prepareStatement(countSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalProducts = rs.getInt("total");
                    inStockProducts = rs.getInt("inStock");
                    outOfStockProducts = rs.getInt("outStock");
                }
            }

            // Product List
            try (PreparedStatement ps =
                    con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> product = new HashMap<>();

                    int quantity = rs.getInt("quantity");

                    product.put("productId",
                            rs.getInt("Product_id"));

                    product.put("productName",
                            rs.getString("Product_name"));

                    product.put("category",
                            rs.getString("category"));

                    product.put("price",
                            rs.getBigDecimal("Price"));

                    product.put("quantity", quantity);

                    product.put("stockStatus",
                            quantity > 0 ? "In Stock" : "Out of Stock");

                    product.put("image",
                            rs.getString("image"));

                    product.put("description",
                            rs.getString("description"));

                    products.add(product);
                }
            }

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Unable to load products: " + e.getMessage(), e);
        }

        request.setAttribute("products", products);
        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("inStockProducts", inStockProducts);
        request.setAttribute("outOfStockProducts", outOfStockProducts);

        request.getRequestDispatcher("/manageProducts.jsp")
                .forward(request, response);
    }
}
