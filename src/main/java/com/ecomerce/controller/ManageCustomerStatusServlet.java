
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/ManageCustomerStatusServlet")
public class ManageCustomerStatusServlet extends HttpServlet {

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

        try {

            int customerId = Integer.parseInt(
                request.getParameter("customerId"));

            String status = request.getParameter("status");

            if (!"Active".equals(status) &&
                !"Inactive".equals(status)) {

                response.sendError(400, "Invalid Customer Status");
                return;
            }

            String sql =
                "UPDATE users SET status=? " +
                "WHERE user_id=? AND UserType=1";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, status);
                ps.setInt(2, customerId);

                ps.executeUpdate();
            }

            response.sendRedirect(ctx + "/ManageCustomersServlet");

        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid Customer ID");
        } catch (Exception e) {
            throw new ServletException("Customer Status Update Error", e);
        }
    }
}
