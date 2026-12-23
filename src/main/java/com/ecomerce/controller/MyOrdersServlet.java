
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

@WebServlet("/MyOrdersServlet")
public class MyOrdersServlet extends HttpServlet {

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

        int userId = ((Number) session.getAttribute("userId")).intValue();

        ArrayList<HashMap<String, Object>> orders = new ArrayList<>();

        String sql = "SELECT order_id, Order_date, Total_amount, status " +
                     "FROM orders WHERE user_id=? ORDER BY order_id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    HashMap<String, Object> order = new HashMap<>();

                    order.put("orderId", rs.getInt("order_id"));
                    order.put("orderDate", rs.getObject("Order_date"));
                    order.put("totalAmount", rs.getBigDecimal("Total_amount"));
                    order.put("status", rs.getString("status"));

                    orders.add(order);
                }
            }

            request.setAttribute("orders", orders);

            request.getRequestDispatcher("/myOrders.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load orders", e);
        }
    }
}
