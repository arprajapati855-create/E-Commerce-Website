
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

@WebServlet("/ManageOrdersServlet")
public class ManageOrdersServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect("login.jsp");
            return;
        }

        List<Map<String, Object>> orders = new ArrayList<>();

        String sql =
            "SELECT o.order_id, o.Total_amount, o.status, " +
            "o.Order_date, u.name " +
            "FROM orders o " +
            "LEFT JOIN users u ON o.user_id = u.user_id " +
            "ORDER BY o.order_id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> o = new HashMap<>();

                o.put("orderId", rs.getInt("order_id"));
                o.put("customer", rs.getString("name"));
                o.put("amount", rs.getBigDecimal("Total_amount"));
                o.put("status", rs.getString("status"));
                o.put("date", rs.getDate("Order_date"));

                orders.add(o);
            }

            request.setAttribute("orders", orders);

            request.getRequestDispatcher("/manageOrders.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "Unable to load orders");
        }
    }
}
