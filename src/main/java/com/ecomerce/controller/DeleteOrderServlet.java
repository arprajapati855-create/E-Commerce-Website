
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/DeleteOrderServlet")
public class DeleteOrderServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        String orderIdText = request.getParameter("orderId");

        if (orderIdText == null ||
            !orderIdText.matches("\\d+")) {

            response.sendRedirect(ctx + "/ManageOrdersServlet");
            return;
        }

        int orderId = Integer.parseInt(orderIdText);

        Connection con = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {
                throw new SQLException("Database connection failed");
            }

            con.setAutoCommit(false);

            // Check whether order exists
            String checkSql =
                "SELECT order_id FROM orders WHERE order_id=? FOR UPDATE";

            try (PreparedStatement ps = con.prepareStatement(checkSql)) {

                ps.setInt(1, orderId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        con.rollback();
                        response.sendRedirect(ctx + "/ManageOrdersServlet");
                        return;
                    }
                }
            }

            // Step 1: Delete payment records
            String paymentSql =
                "DELETE FROM payment WHERE order_id=?";

            try (PreparedStatement ps = con.prepareStatement(paymentSql)) {

                ps.setInt(1, orderId);
                ps.executeUpdate();
            }

            // Step 2: Delete order items
            String itemSql =
                "DELETE FROM orders_items WHERE Order_id=?";

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, orderId);
                ps.executeUpdate();
            }

            // Step 3: Delete main order
            String orderSql =
                "DELETE FROM orders WHERE order_id=?";

            try (PreparedStatement ps = con.prepareStatement(orderSql)) {

                ps.setInt(1, orderId);
                ps.executeUpdate();
            }

            // Commit transaction
            con.commit();

            response.sendRedirect(ctx + "/ManageOrdersServlet");

        } catch (Exception e) {

            try {
                if (con != null) {
                    con.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            e.printStackTrace();

            throw new ServletException("Unable to delete order", e);

        } finally {

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
