
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/BuyNowServlet")
public class BuyNowServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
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
        int productId;
        int qty;

        try {
            userId = Integer.parseInt(
                session.getAttribute("userId").toString()
            );

            if (request.getParameter("pid") != null) {

                productId = Integer.parseInt(request.getParameter("pid"));

                String quantity = request.getParameter("quantity");

                qty = (quantity == null || quantity.trim().isEmpty())
                        ? 1 : Integer.parseInt(quantity);

            } else if (request.getParameter("cart_id") != null) {

                int cartId = Integer.parseInt(
                    request.getParameter("cart_id")
                );

                String cartSql =
                    "SELECT product_id, quantity FROM cart " +
                    "WHERE cart_id = ? AND user_id = ?";

                try (Connection con = DBConnection.getConnection()) {

                    if (con == null) {
                        throw new Exception("Database connection failed");
                    }

                    try (PreparedStatement ps =
                            con.prepareStatement(cartSql)) {

                        ps.setInt(1, cartId);
                        ps.setInt(2, userId);

                        try (ResultSet rs = ps.executeQuery()) {

                            if (!rs.next()) {
                                response.sendRedirect(ctx + "/MyCartServlet");
                                return;
                            }

                            productId = rs.getInt("product_id");
                            qty = rs.getInt("quantity");
                        }
                    }
                }

            } else {
                response.sendRedirect(ctx + "/UserDashboardServlet");
                return;
            }

            if (productId <= 0 || qty < 1) {
                response.sendRedirect(ctx + "/UserDashboardServlet");
                return;
            }

        } catch (Exception e) {
            response.sendRedirect(ctx + "/UserDashboardServlet");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            // USER DATA
            String userSql =
                "SELECT name, email, mobile, address " +
                "FROM users WHERE user_id = ?";

            Map<String, Object> user = new HashMap<>();

            try (PreparedStatement ps = con.prepareStatement(userSql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendRedirect(ctx + "/login.jsp");
                        return;
                    }

                    user.put("name", rs.getString("name"));
                    user.put("email", rs.getString("email"));
                    user.put("mobile", rs.getString("mobile"));
                    user.put("address", rs.getString("address"));
                }
            }

            // PRODUCT DATA
            String productSql =
                "SELECT Product_name, Price, image, quantity " +
                "FROM products WHERE Product_id = ?";

            Map<String, Object> product = new HashMap<>();

            try (PreparedStatement ps = con.prepareStatement(productSql)) {

                ps.setInt(1, productId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendRedirect(ctx + "/UserDashboardServlet");
                        return;
                    }

                    int stock = rs.getInt("quantity");

                    if (qty > stock) {
                        response.sendRedirect(
                            ctx + "/UserDashboardServlet?msg=limit&stock=" + stock
                        );
                        return;
                    }

                    product.put("productName",
                                rs.getString("Product_name"));

                    product.put("price",
                                rs.getDouble("Price"));

                    product.put("image",
                                rs.getString("image"));

                    product.put("stock", stock);
                }
            }

            request.setAttribute("user", user);
            request.setAttribute("product", product);
            request.setAttribute("productId", productId);
            request.setAttribute("qty", qty);

            request.getRequestDispatcher("/checkout.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Unable to open checkout", e);
        }
    }
}
