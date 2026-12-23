
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.ecomerce.config.DBConnection;

@WebServlet("/AdminDashboardServlet")
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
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

        int totalProducts = 0;
        int totalOrders = 0;
        int totalCustomers = 0;
        double totalSales = 0;

        try (Connection con = DBConnection.getConnection()) {

            // Total Products
            String productSQL =
                "SELECT COUNT(*) FROM products";

            try (PreparedStatement ps = con.prepareStatement(productSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalProducts = rs.getInt(1);
                }
            }

            // Total Orders
            String orderSQL =
                "SELECT COUNT(*) FROM orders";

            try (PreparedStatement ps = con.prepareStatement(orderSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalOrders = rs.getInt(1);
                }
            }

            // Total Customers
            String customerSQL =
                "SELECT COUNT(*) FROM users WHERE UserType = 1";

            try (PreparedStatement ps = con.prepareStatement(customerSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalCustomers = rs.getInt(1);
                }
            }

            // Delivered Sales
            String salesSQL =
                "SELECT COALESCE(SUM(Total_amount),0) " +
                "FROM orders WHERE LOWER(status)='delivered'";

            try (PreparedStatement ps = con.prepareStatement(salesSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalSales = rs.getDouble(1);
                }
            }

        } catch (Exception e) {
            throw new ServletException(
                "Admin Dashboard Error", e);
        }

        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("totalOrders", totalOrders);
        request.setAttribute("totalCustomers", totalCustomers);
        request.setAttribute("totalSales", totalSales);

        request.getRequestDispatcher("/adminDashboard.jsp")
               .forward(request, response);
    }
}
