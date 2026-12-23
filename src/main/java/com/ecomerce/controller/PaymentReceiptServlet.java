
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/PaymentReceiptServlet")
public class PaymentReceiptServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Customer Login Check
        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String orderIdParam = request.getParameter("order_id");

        if (orderIdParam == null || orderIdParam.trim().isEmpty()) {
            response.sendError(400, "Invalid Order ID");
            return;
        }

        int orderId;

        try {
            orderId = Integer.parseInt(orderIdParam);

            if (orderId <= 0) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid Order ID");
            return;
        }

        String orderSQL =
            "SELECT o.order_id, o.address, o.Total_amount, " +
            "o.status, o.Order_date, u.name, u.email " +
            "FROM orders o " +
            "JOIN users u ON o.user_id = u.user_id " +
            "WHERE o.order_id = ? AND o.user_id = ?";

        String paymentSQL =
            "SELECT Payment_id, amount, upi_id, Payment_status, " +
            "Payment_Date, Order_status " +
            "FROM payment " +
            "WHERE order_id = ? " +
            "ORDER BY Payment_id DESC LIMIT 1";

        try (Connection con = DBConnection.getConnection()) {

            // 1. Fetch Order and Customer Details
            try (PreparedStatement ps = con.prepareStatement(orderSQL)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendError(404, "Receipt Not Found");
                        return;
                    }

                    request.setAttribute("orderId",
                            rs.getInt("order_id"));

                    request.setAttribute("customerName",
                            rs.getString("name"));

                    request.setAttribute("email",
                            rs.getString("email"));

                    request.setAttribute("address",
                            rs.getString("address"));

                    request.setAttribute("totalAmount",
                            rs.getBigDecimal("Total_amount"));

                    request.setAttribute("orderStatus",
                            rs.getString("status"));
                }
            }

            // 2. Fetch Latest Payment Details
            try (PreparedStatement ps = con.prepareStatement(paymentSQL)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendError(404,
                                "Payment Record Not Found");
                        return;
                    }

                    request.setAttribute("paymentId",
                            rs.getInt("Payment_id"));

                    request.setAttribute("paymentDate",
                            rs.getDate("Payment_Date"));

                    request.setAttribute("amount",
                            rs.getBigDecimal("amount"));

                    String upiId = rs.getString("upi_id");

                    request.setAttribute("paymentMethod",
                            upiId == null || upiId.trim().isEmpty()
                            ? "COD" : "UPI");

                    request.setAttribute("upiId", upiId);

                    request.setAttribute("paymentStatus",
                            rs.getString("Payment_status"));

                    request.setAttribute("paymentOrderStatus",
                            rs.getString("Order_status"));
                }
            }

            // 3. Forward to Receipt JSP
            request.getRequestDispatcher("/payment-receipt.jsp")
                   .forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                "Unable to generate payment receipt", e
            );
        }
    }
}
