
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ProductDetailsServlet")
public class ProductDetailsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        // Login check removed.
        // Guest user can also view product details.

        String id = request.getParameter("id");

        if (id == null || !id.matches("\\d+")) {
            response.sendRedirect(ctx + "/index.jsp");
            return;
        }

        int productId = Integer.parseInt(id);

        HashMap<String, Object> product = new HashMap<>();
        ArrayList<String> images = new ArrayList<>();

        String sql =
            "SELECT Product_id, Product_name, Price, quantity, image, description " +
            "FROM products WHERE Product_id=? AND status='Active'";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, productId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendRedirect(ctx + "/index.jsp");
                        return;
                    }

                    product.put("productId", rs.getInt("Product_id"));
                    product.put("productName", rs.getString("Product_name"));
                    product.put("price", rs.getBigDecimal("Price"));
                    product.put("quantity", rs.getInt("quantity"));
                    product.put("image", rs.getString("image"));
                    product.put("description", rs.getString("description"));

                    String mainImage = rs.getString("image");

                    if (mainImage != null && !mainImage.trim().isEmpty()) {
                        images.add(mainImage);
                    }
                }
            }

            String imageSql =
                "SELECT Image_name FROM products_images WHERE product_id=?";

            try (PreparedStatement ps = con.prepareStatement(imageSql)) {

                ps.setInt(1, productId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        String imageName = rs.getString("Image_name");

                        if (imageName != null && !imageName.trim().isEmpty()) {
                            images.add(imageName);
                        }
                    }
                }
            }

            if (images.isEmpty()) {
                images.add("default.jpg");
            }

            request.setAttribute("product", product);
            request.setAttribute("images", images);

            request.getRequestDispatcher("/productDetails.jsp")
                   .forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                "Unable to load product details", e
            );
        }
    }
}
