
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

@WebServlet("/MyCartServlet")
public class MyCartServlet extends HttpServlet {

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

        int userId = (Integer) session.getAttribute("userId");

        List<Map<String, Object>> cartItems = new ArrayList<>();
        double totalAmount = 0;

        String sql =
            "SELECT c.cart_id, c.product_id, c.quantity, " +
            "p.Product_name, p.Price, p.image, p.quantity AS stock " +
            "FROM cart c " +
            "JOIN products p ON c.product_id = p.Product_id " +
            "WHERE c.user_id = ? " +
            "ORDER BY c.cart_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> item = new HashMap<>();

                        int quantity = rs.getInt("quantity");
                        double price = rs.getDouble("Price");
                        double subtotal = price * quantity;

                        item.put("cartId", rs.getInt("cart_id"));
                        item.put("productId", rs.getInt("product_id"));
                        item.put("productName", rs.getString("Product_name"));
                        item.put("price", price);
                        item.put("quantity", quantity);
                        item.put("image", rs.getString("image"));
                        item.put("stock", rs.getInt("stock"));
                        item.put("subtotal", subtotal);

                        cartItems.add(item);

                        totalAmount += subtotal;
                    }
                }
            }

            request.setAttribute("cartItems", cartItems);
            request.setAttribute("totalAmount", totalAmount);

            request.getRequestDispatcher("/myCart.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Unable to load cart", e);
        }
    }
}
