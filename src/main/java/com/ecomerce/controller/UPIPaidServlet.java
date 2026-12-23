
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

@WebServlet("/UPIPaidServlet")
public class UPIPaidServlet extends HttpServlet {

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

        int userId = ((Number) session.getAttribute("userId")).intValue();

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

        Connection con = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {
                throw new SQLException("Database connection failed");
            }

            con.setAutoCommit(false);

            BigDecimal amount;
            String orderStatus;

            // 1. Verify Customer Order
            String orderSQL =
                "SELECT Total_amount, status FROM orders " +
                "WHERE order_id=? AND user_id=? FOR UPDATE";

            try (PreparedStatement ps = con.prepareStatement(orderSQL)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        con.rollback();
                        response.sendRedirect(ctx + "/MyOrdersServlet");
                        return;
                    }

                    amount = rs.getBigDecimal("Total_amount");
                    orderStatus = rs.getString("status");
                }
            }

            // 2. Check Order Status
            if (!"PENDING_PAYMENT".equalsIgnoreCase(orderStatus)) {

                con.rollback();
                response.sendRedirect(ctx + "/MyOrdersServlet");
                return;
            }

            // 3. Check Existing Payment
            String checkSQL =
                "SELECT Payment_id, Payment_status FROM payment " +
                "WHERE order_id=? FOR UPDATE";

            boolean paymentExists = false;
            String currentStatus = null;

            try (PreparedStatement ps = con.prepareStatement(checkSQL)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        paymentExists = true;
                        currentStatus = rs.getString("Payment_status");
                    }
                }
            }

            if (paymentExists) {

                if ("Pending Verification".equalsIgnoreCase(currentStatus) ||
                    "Paid".equalsIgnoreCase(currentStatus) ||
                    "Completed".equalsIgnoreCase(currentStatus)) {

                    con.commit();

                    response.sendRedirect(
                        ctx + "/PaymentSuccessServlet?order_id=" + orderId
                    );
                    return;
                }

                // Update existing payment record
                String updateSQL =
                    "UPDATE payment SET upi_id=?, amount=?, " +
                    "Payment_status='Pending Verification', " +
                    "Payment_Date=CURDATE(), " +
                    "Order_status='PENDING_PAYMENT' " +
                    "WHERE order_id=?";

                try (PreparedStatement ps = con.prepareStatement(updateSQL)) {

                    ps.setString(1, "6352414699-2@ybl");
                    ps.setBigDecimal(2, amount);
                    ps.setInt(3, orderId);

                    ps.executeUpdate();
                }

            } else {

                // 4. Insert New Payment
                String insertSQL =
                    "INSERT INTO payment " +
                    "(order_id, upi_id, amount, Payment_status, Payment_Date, Order_status) " +
                    "VALUES (?, ?, ?, 'Pending Verification', CURDATE(), 'PENDING_PAYMENT')";

                try (PreparedStatement ps = con.prepareStatement(insertSQL)) {

                    ps.setInt(1, orderId);
                    ps.setString(2, "6352414699-2@ybl");
                    ps.setBigDecimal(3, amount);

                    ps.executeUpdate();
                }
            }

            // 5. Commit Transaction
            con.commit();

            // 6. Directly Open Payment Success Page
            response.sendRedirect(
                ctx + "/PaymentSuccessServlet?order_id=" + orderId
            );

        } catch (Exception e) {

            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            throw new ServletException(
                "Unable to submit UPI payment", e
            );

        } finally {

            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
