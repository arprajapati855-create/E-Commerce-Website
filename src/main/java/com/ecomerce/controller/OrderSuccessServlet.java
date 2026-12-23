
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.ecomerce.config.DBConnection;

@WebServlet("/OrderSuccessServlet")
public class OrderSuccessServlet extends HttpServlet {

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

        String orderIdParam = request.getParameter("order_id");

        if (orderIdParam == null || orderIdParam.trim().isEmpty()) {
            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid Order ID"
            );
            return;
        }

        try {

            int orderId = Integer.parseInt(orderIdParam);
            int userId = ((Number) session.getAttribute("userId")).intValue();

            if (orderId <= 0) {
                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid Order ID"
                );
                return;
            }

            String sql =
                "SELECT order_id, Total_amount, status, address, Order_date " +
                "FROM orders WHERE order_id = ? AND user_id = ?";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendError(
                            HttpServletResponse.SC_NOT_FOUND,
                            "Order Not Found"
                        );
                        return;
                    }

                    request.setAttribute("orderId",
                                         rs.getInt("order_id"));

                    request.setAttribute("totalAmount",
                                         rs.getBigDecimal("Total_amount"));

                    request.setAttribute("orderStatus",
                                         rs.getString("status"));

                    request.setAttribute("address",
                                         rs.getString("address"));

                    request.setAttribute("orderDate",
                                         rs.getTimestamp("Order_date"));
                }
            }

            request.getRequestDispatcher("/order-success.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid Order ID"
            );

        } catch (Exception e) {

            throw new ServletException("Unable to load order details", e);
        }
    }
}
