
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CancelOrderServlet")
public class CancelOrderServlet extends HttpServlet {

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

            String status = null;

            // 1. Verify and lock customer's order
            String orderSQL =
                "SELECT status FROM orders " +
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

                    status = rs.getString("status");
                }
            }

            // 2. Check order status
            if ("Cancelled".equalsIgnoreCase(status) ||
                "Delivered".equalsIgnoreCase(status)) {

                con.rollback();
                response.sendRedirect(
                    ctx + "/MyOrdersServlet?msg=CannotCancel");
                return;
            }

            // 3. Get ordered product quantities
            ArrayList<HashMap<String, Integer>> productList =
                new ArrayList<>();

            String itemSQL =
                "SELECT Product_id, quantity FROM orders_items " +
                "WHERE Order_id=?";

            try (PreparedStatement ps = con.prepareStatement(itemSQL)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        HashMap<String, Integer> item = new HashMap<>();

                        item.put("productId", rs.getInt("Product_id"));
                        item.put("quantity", rs.getInt("quantity"));

                        productList.add(item);
                    }
                }
            }

            // 4. Restore product stock
            String stockSQL =
                "UPDATE products SET quantity = quantity + ? " +
                "WHERE Product_id=?";

            try (PreparedStatement ps = con.prepareStatement(stockSQL)) {

                for (HashMap<String, Integer> item : productList) {

                    ps.setInt(1, item.get("quantity"));
                    ps.setInt(2, item.get("productId"));

                    ps.addBatch();
                }

                ps.executeBatch();
            }

            // 5. Update order status
            String updateSQL =
                "UPDATE orders SET status='Cancelled' " +
                "WHERE order_id=? AND user_id=?";

            try (PreparedStatement ps = con.prepareStatement(updateSQL)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                ps.executeUpdate();
            }

            // 6. Update payment order status if payment record exists
            String paymentSQL =
                "UPDATE payment SET Order_status='Cancelled' " +
                "WHERE order_id=? AND Order_status='PENDING_PAYMENT'";

            try (PreparedStatement ps = con.prepareStatement(paymentSQL)) {

                ps.setInt(1, orderId);
                ps.executeUpdate();
            }

            con.commit();

            response.sendRedirect(
                ctx + "/MyOrdersServlet?msg=Cancelled");

        } catch (Exception e) {

            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            throw new ServletException("Unable to cancel order", e);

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
