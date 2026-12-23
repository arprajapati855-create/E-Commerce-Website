
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ViewOrderServlet")
public class ViewOrderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String ctx = request.getContextPath();

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String orderIdParam = request.getParameter("order_id");

        if (orderIdParam == null || !orderIdParam.matches("\\d+")) {
            response.sendRedirect(ctx + "/MyOrdersServlet");
            return;
        }

        int orderId = Integer.parseInt(orderIdParam);

        String orderSql =
            "SELECT order_id, Total_amount, status, Order_date, address " +
            "FROM orders WHERE order_id=? AND user_id=?";

        String itemSql =
            "SELECT oi.Product_id, p.Product_name, oi.Price, " +
            "oi.quantity, oi.subtotal " +
            "FROM orders_items oi " +
            "JOIN products p ON oi.Product_id = p.Product_id " +
            "WHERE oi.Order_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new SQLException("Database connection failed");
            }

            HashMap<String, Object> order = new HashMap<>();

            try (PreparedStatement ps = con.prepareStatement(orderSql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendRedirect(ctx + "/MyOrdersServlet");
                        return;
                    }

                    order.put("orderId", rs.getInt("order_id"));
                    order.put("totalAmount", rs.getBigDecimal("Total_amount"));
                    order.put("status", rs.getString("status"));
                    order.put("orderDate", rs.getObject("Order_date"));
                    order.put("address", rs.getString("address"));
                }
            }

            ArrayList<HashMap<String, Object>> items = new ArrayList<>();

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        HashMap<String, Object> item = new HashMap<>();

                        item.put("productId", rs.getInt("Product_id"));
                        item.put("productName", rs.getString("Product_name"));
                        item.put("price", rs.getBigDecimal("Price"));
                        item.put("quantity", rs.getInt("quantity"));
                        item.put("subtotal", rs.getBigDecimal("subtotal"));

                        items.add(item);
                    }
                }
            }

            request.setAttribute("order", order);
            request.setAttribute("items", items);

            request.getRequestDispatcher("/viewOrder.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load order details", e);
        }
    }
}
