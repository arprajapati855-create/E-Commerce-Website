
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AddToCartServlet")
public class AddToCartServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        // Check Customer Login
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        int userId;
        int productId;
        int qty;

        try {
            userId = Integer.parseInt(
                session.getAttribute("userId").toString()
            );

            productId = Integer.parseInt(request.getParameter("pid"));

            String quantity = request.getParameter("quantity");

            qty = (quantity == null || quantity.trim().isEmpty())
                    ? 1 : Integer.parseInt(quantity);

            if (productId <= 0 || qty < 1) {
                response.sendRedirect(ctx + "/UserDashboardServlet");
                return;
            }

        } catch (Exception e) {
            response.sendRedirect(ctx + "/UserDashboardServlet");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            // Check if product already exists in cart
            String checkSql =
                "SELECT quantity FROM cart WHERE user_id = ? AND product_id = ?";

            boolean exists = false;

            try (PreparedStatement ps = con.prepareStatement(checkSql)) {

                ps.setInt(1, userId);
                ps.setInt(2, productId);

                try (ResultSet rs = ps.executeQuery()) {
                    exists = rs.next();
                }
            }

            if (exists) {

                // Increase existing quantity
                String updateSql =
                    "UPDATE cart SET quantity = quantity + ? " +
                    "WHERE user_id = ? AND product_id = ?";

                try (PreparedStatement ps = con.prepareStatement(updateSql)) {

                    ps.setInt(1, qty);
                    ps.setInt(2, userId);
                    ps.setInt(3, productId);

                    ps.executeUpdate();
                }

            } else {

                // Insert new product into cart
                String insertSql =
                    "INSERT INTO cart (user_id, product_id, quantity) " +
                    "VALUES (?, ?, ?)";

                try (PreparedStatement ps = con.prepareStatement(insertSql)) {

                    ps.setInt(1, userId);
                    ps.setInt(2, productId);
                    ps.setInt(3, qty);

                    ps.executeUpdate();
                }
            }

            // Redirect to My Cart
            response.sendRedirect(ctx + "/MyCartServlet");

        } catch (Exception e) {
            throw new ServletException("Unable to add product to cart", e);
        }
    }
}
