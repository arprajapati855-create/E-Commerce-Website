
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/OrderStatusServlet")
public class OrderStatusServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            int orderId = Integer.parseInt(
                request.getParameter("orderId"));

            String status = request.getParameter("status");

            if (!"Placed".equals(status) &&
                !"Shipped".equals(status) &&
                !"Delivered".equals(status) &&
                !"Cancelled".equals(status)) {

                response.sendError(400, "Invalid order status");
                return;
            }

            String sql =
                "UPDATE orders SET status=? WHERE order_id=?";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, status);
                ps.setInt(2, orderId);

                int rows = ps.executeUpdate();

                if (rows == 0) {
                    response.sendError(404, "Order not found");
                    return;
                }
            }

            response.sendRedirect(
                request.getContextPath() + "/ManageOrdersServlet");

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath() + "/ManageOrdersServlet");

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException(
                "Unable to update order status", e);
        }
    }
}
