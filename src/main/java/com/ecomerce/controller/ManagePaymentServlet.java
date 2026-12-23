
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ManagePaymentServlet")
public class ManagePaymentServlet extends HttpServlet {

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

        List<Map<String, Object>> payments = new ArrayList<>();

        String sql =
            "SELECT Payment_id, order_id, upi_id, amount, " +
            "Payment_status, Payment_Date, Order_status " +
            "FROM payment ORDER BY Payment_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new SQLException("Database connection failed");
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    Map<String, Object> p = new HashMap<>();

                    p.put("paymentId", rs.getInt("Payment_id"));
                    p.put("orderId", rs.getInt("order_id"));
                    p.put("upiId", rs.getString("upi_id"));
                    p.put("amount", rs.getDouble("amount"));
                    p.put("paymentStatus", rs.getString("Payment_status"));
                    p.put("orderStatus", rs.getString("Order_status"));
                    p.put("paymentDate", rs.getDate("Payment_Date"));

                    payments.add(p);
                }
            }

            request.setAttribute("payments", payments);
            request.getRequestDispatcher("/managePayment.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load payments", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String paymentIdText = request.getParameter("payment_id");
        String paymentStatus = request.getParameter("p_status");
        String orderStatus = request.getParameter("o_status");

        String ctx = request.getContextPath();

        try {
            int paymentId = Integer.parseInt(paymentIdText);

            if (!Arrays.asList("Pending", "Paid").contains(paymentStatus) ||
                !Arrays.asList("Pending", "Confirmed", "Shipped", "Delivered")
                    .contains(orderStatus)) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                                   "Invalid status");
                return;
            }

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    throw new SQLException("Database connection failed");
                }

                con.setAutoCommit(false);

                try {
                    int orderId;

                    // Find the order linked to this payment
                    String findSql =
                        "SELECT order_id FROM payment WHERE Payment_id = ?";

                    try (PreparedStatement ps = con.prepareStatement(findSql)) {
                        ps.setInt(1, paymentId);

                        try (ResultSet rs = ps.executeQuery()) {
                            if (!rs.next()) {
                                throw new SQLException("Payment record not found");
                            }
                            orderId = rs.getInt("order_id");
                        }
                    }

                    // Update payment status and order status in payment table
                    String paymentSql =
                        "UPDATE payment SET Payment_status = ?, " +
                        "Order_status = ? WHERE Payment_id = ?";

                    try (PreparedStatement ps = con.prepareStatement(paymentSql)) {
                        ps.setString(1, paymentStatus);
                        ps.setString(2, orderStatus);
                        ps.setInt(3, paymentId);

                        if (ps.executeUpdate() == 0) {
                            throw new SQLException("Payment update failed");
                        }
                    }

                    // Update corresponding order status
                    String orderSql =
                        "UPDATE orders SET status = ? WHERE order_id = ?";

                    try (PreparedStatement ps = con.prepareStatement(orderSql)) {
                        ps.setString(1, orderStatus);
                        ps.setInt(2, orderId);
                        ps.executeUpdate();
                    }

                    con.commit();

                } catch (Exception e) {
                    con.rollback();
                    throw e;
                } finally {
                    con.setAutoCommit(true);
                }
            }

            response.sendRedirect(ctx +
                "/ManagePaymentServlet?msg=success");

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                               "Invalid Payment ID");
        } catch (Exception e) {
            throw new ServletException("Unable to update payment status", e);
        }
    }
}
