
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CartActionServlet")
public class CartActionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        int userId;
        int cartId;

        String action = request.getParameter("action");

        try {
            userId = Integer.parseInt(
                session.getAttribute("userId").toString()
            );

            cartId = Integer.parseInt(request.getParameter("cartId"));

            if (cartId <= 0) {
                response.sendRedirect(ctx + "/MyCartServlet");
                return;
            }

        } catch (Exception e) {
            response.sendRedirect(ctx + "/MyCartServlet");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            // Check cart item and product stock
            String checkSql =
                "SELECT c.quantity AS cart_qty, " +
                "p.quantity AS stock_qty " +
                "FROM cart c " +
                "JOIN products p ON c.product_id = p.Product_id " +
                "WHERE c.cart_id = ? AND c.user_id = ?";

            int cartQty = 0;
            int stockQty = 0;
            boolean found = false;

            try (PreparedStatement ps = con.prepareStatement(checkSql)) {

                ps.setInt(1, cartId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        cartQty = rs.getInt("cart_qty");
                        stockQty = rs.getInt("stock_qty");
                        found = true;
                    }
                }
            }

            if (!found) {
                response.sendRedirect(ctx + "/MyCartServlet");
                return;
            }

            // PLUS QUANTITY
            if ("plus".equals(action)) {

                if (cartQty >= stockQty) {

                    response.sendRedirect(
                        ctx + "/MyCartServlet?msg=limit&stock=" + stockQty
                    );
                    return;
                }

                String sql =
                    "UPDATE cart SET quantity = quantity + 1 " +
                    "WHERE cart_id = ? AND user_id = ?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, cartId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }
            }

            // MINUS QUANTITY
            else if ("minus".equals(action)) {

                String sql =
                    "UPDATE cart SET quantity = " +
                    "IF(quantity > 1, quantity - 1, 1) " +
                    "WHERE cart_id = ? AND user_id = ?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, cartId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }
            }

            // DELETE PRODUCT
            else if ("remove".equals(action)) {

                String sql =
                    "DELETE FROM cart WHERE cart_id = ? AND user_id = ?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, cartId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }
            }

            response.sendRedirect(ctx + "/MyCartServlet");

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Cart operation failed", e);
        }
    }
}
