
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/PaymentSuccessServlet")
public class PaymentSuccessServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        // 1. Customer Login Check
        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        int userId = ((Number) session.getAttribute("userId")).intValue();

        // 2. Get Order ID
        int orderId;

        try {
            orderId = Integer.parseInt(request.getParameter("order_id"));

            if (orderId <= 0) {
                throw new NumberFormatException();
            }

        } catch (Exception e) {
            response.sendRedirect(ctx + "/MyOrdersServlet");
            return;
        }

        // 3. Fetch Order and Payment Details
        String sql =
            "SELECT o.order_id, o.Total_amount, o.status, " +
            "p.Payment_id, p.Payment_status " +
            "FROM orders o " +
            "INNER JOIN payment p ON o.order_id = p.order_id " +
            "WHERE o.order_id = ? AND o.user_id = ? " +
            "ORDER BY p.Payment_id DESC LIMIT 1";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new SQLException("Database connection failed");
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        BigDecimal amount =
                            rs.getBigDecimal("Total_amount");

                        String paymentStatus =
                            rs.getString("Payment_status");

                        // 4. Check Payment Status
                        if (paymentStatus == null ||
                            (!"Pending Verification".equalsIgnoreCase(paymentStatus) &&
                             !"Paid".equalsIgnoreCase(paymentStatus) &&
                             !"Completed".equalsIgnoreCase(paymentStatus))) {

                            response.sendRedirect(
                                ctx + "/UPI.jsp?order_id=" + orderId
                            );
                            return;
                        }

                        // 5. Send Data to JSP
                        request.setAttribute("orderId", orderId);
                        request.setAttribute("amount", amount);
                        request.setAttribute("paymentStatus", paymentStatus);

                        // 6. Open PaymentSuccess.jsp
                        request.getRequestDispatcher(
                            "/PaymentSuccess.jsp"
                        ).forward(request, response);

                    } else {

                        response.sendError(
                            HttpServletResponse.SC_NOT_FOUND,
                            "Order or Payment Record Not Found"
                        );
                    }
                }
            }

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                "Unable to load payment details", e
            );
        }
    }
}
