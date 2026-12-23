
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/OrderDashboardServlet")
public class OrderDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int totalOrders = 0;
        int deliveredOrders = 0;
        int pendingOrders = 0;
        int cancelledOrders = 0;

        List<Map<String, Object>> orders = new ArrayList<>();

        String countSQL =
            "SELECT COUNT(*) AS total, " +
            "COALESCE(SUM(CASE WHEN LOWER(status)='delivered' THEN 1 ELSE 0 END),0) AS delivered, " +
            "COALESCE(SUM(CASE WHEN LOWER(status) IN ('placed','pending','shipped') THEN 1 ELSE 0 END),0) AS pending, " +
            "COALESCE(SUM(CASE WHEN LOWER(status)='cancelled' THEN 1 ELSE 0 END),0) AS cancelled " +
            "FROM orders";

        String sql =
            "SELECT o.order_id, u.name AS customer, " +
            "o.Total_amount, o.status, o.Order_date " +
            "FROM orders o " +
            "LEFT JOIN users u ON o.user_id = u.user_id " +
            "ORDER BY o.order_id DESC LIMIT 10";

        try (Connection con = DBConnection.getConnection()) {

            try (PreparedStatement ps = con.prepareStatement(countSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalOrders = rs.getInt("total");
                    deliveredOrders = rs.getInt("delivered");
                    pendingOrders = rs.getInt("pending");
                    cancelledOrders = rs.getInt("cancelled");
                }
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> order = new HashMap<>();

                    order.put("orderId", rs.getInt("order_id"));
                    order.put("customer", rs.getString("customer"));
                    order.put("amount", rs.getBigDecimal("Total_amount"));
                    order.put("status", rs.getString("status"));
                    order.put("date", rs.getDate("Order_date"));

                    orders.add(order);
                }
            }

        } catch (Exception e) {
            throw new ServletException("Order Dashboard Error: " + e.getMessage(), e);
        }

        request.setAttribute("totalOrders", totalOrders);
        request.setAttribute("deliveredOrders", deliveredOrders);
        request.setAttribute("pendingOrders", pendingOrders);
        request.setAttribute("cancelledOrders", cancelledOrders);
        request.setAttribute("orders", orders);

        request.getRequestDispatcher("/OrderDashboard.jsp")
               .forward(request, response);
    }
}
