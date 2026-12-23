
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/OrderTrackingServlet")
public class OrderTrackingServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdText = request.getParameter("order_id");

        if (orderIdText == null || orderIdText.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                               "Invalid Order");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdText);

            if (orderId <= 0) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                                   "Invalid Order");
                return;
            }

            int userId = (Integer) session.getAttribute("userId");
            int userType = (Integer) session.getAttribute("userType");

            String sql =
                "SELECT order_id, user_id, Total_amount, status, Order_date " +
                "FROM orders WHERE order_id = ?";

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    throw new ServletException("Database connection failed");
                }

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setInt(1, orderId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            response.sendError(
                                HttpServletResponse.SC_NOT_FOUND,
                                "Order Not Found");
                            return;
                        }

                        int orderUserId = rs.getInt("user_id");

                        // Normal users can only track their own orders.
                        // Admin can track any order.
                        if (userType != 0 && orderUserId != userId) {
                            response.sendError(
                                HttpServletResponse.SC_FORBIDDEN,
                                "You cannot track this order");
                            return;
                        }

                        request.setAttribute("orderId",
                                             rs.getInt("order_id"));
                        request.setAttribute("totalAmount",
                                             rs.getDouble("Total_amount"));
                        request.setAttribute("orderStatus",
                                             rs.getString("status"));
                        request.setAttribute("orderDate",
                                             rs.getDate("Order_date"));
                    }
                }
            }

            request.getRequestDispatcher("/orderTracking.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                               "Invalid Order ID");
        } catch (Exception e) {
            throw new ServletException("Unable to track order", e);
        }
    }
}
