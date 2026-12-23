
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/OrderDetailsServlet")
public class OrderDetailsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");
            return;
        }

        String id = request.getParameter("orderId");

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                request.getContextPath() + "/OrderDashboardServlet");
            return;
        }

        int orderId;

        try {
            orderId = Integer.parseInt(id);
        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid Order ID");
            return;
        }

        Map<String,Object> order = new HashMap<>();
        List<Map<String,Object>> items = new ArrayList<>();

        try (Connection con = DBConnection.getConnection()) {

            String sql =
                "SELECT o.order_id, u.name, u.email, u.mobile, " +
                "o.address, o.Total_amount, o.status, o.Order_date " +
                "FROM orders o " +
                "LEFT JOIN users u ON o.user_id=u.user_id " +
                "WHERE o.order_id=?";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendError(404, "Order Not Found");
                        return;
                    }

                    order.put("orderId", rs.getInt("order_id"));
                    order.put("name", rs.getString("name"));
                    order.put("email", rs.getString("email"));
                    order.put("mobile", rs.getString("mobile"));
                    order.put("address", rs.getString("address"));
                    order.put("totalAmount", rs.getBigDecimal("Total_amount"));
                    order.put("status", rs.getString("status"));
                    order.put("date", rs.getDate("Order_date"));
                }
            }

            String itemSQL =
                "SELECT p.Product_name, oi.Price, " +
                "oi.quantity, oi.subtotal " +
                "FROM orders_items oi " +
                "LEFT JOIN products p ON oi.Product_id=p.Product_id " +
                "WHERE oi.Order_id=?";

            try (PreparedStatement ps = con.prepareStatement(itemSQL)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String,Object> item = new HashMap<>();

                        item.put("productName", rs.getString("Product_name"));
                        item.put("price", rs.getBigDecimal("Price"));
                        item.put("quantity", rs.getInt("quantity"));
                        item.put("subtotal", rs.getBigDecimal("subtotal"));

                        items.add(item);
                    }
                }
            }

        } catch (Exception e) {
            throw new ServletException("Order Details Error", e);
        }

        request.setAttribute("order", order);
        request.setAttribute("items", items);

        request.getRequestDispatcher("/OrderDetails.jsp")
               .forward(request, response);
    }
}
