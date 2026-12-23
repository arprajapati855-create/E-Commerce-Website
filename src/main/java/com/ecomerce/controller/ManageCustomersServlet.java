
package com.ecomerce.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.ecomerce.config.DBConnection;

@WebServlet("/ManageCustomersServlet")
public class ManageCustomersServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // Admin Login Check
        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("userId") == null
                || !Integer.valueOf(0).equals(
                        session.getAttribute("userType"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        List<Map<String, Object>> customers = new ArrayList<>();

        int totalCustomers = 0;
        int activeCustomers = 0;
        int inactiveCustomers = 0;

        String search = request.getParameter("search");

        if (search == null) {
            search = "";
        }

        String sql =
                "SELECT user_id, name, mobile, email, address, status "
                + "FROM users "
                + "WHERE UserType = 1 "
                + "AND (name LIKE ? OR email LIKE ? OR mobile LIKE ?) "
                + "ORDER BY user_id DESC";

        String countSQL =
                "SELECT COUNT(*) AS total, "
                + "COALESCE(SUM(CASE WHEN LOWER(status)='active' "
                + "THEN 1 ELSE 0 END),0) AS active, "
                + "COALESCE(SUM(CASE WHEN LOWER(status)='inactive' "
                + "THEN 1 ELSE 0 END),0) AS inactive "
                + "FROM users WHERE UserType = 1";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new ServletException(
                        "Database connection is null. Check DBConnection.java");
            }

            // Customer Statistics
            try (PreparedStatement ps =
                    con.prepareStatement(countSQL);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalCustomers = rs.getInt("total");
                    activeCustomers = rs.getInt("active");
                    inactiveCustomers = rs.getInt("inactive");
                }
            }

            // Customer List
            try (PreparedStatement ps =
                    con.prepareStatement(sql)) {

                String keyword = "%" + search.trim() + "%";

                ps.setString(1, keyword);
                ps.setString(2, keyword);
                ps.setString(3, keyword);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> customer =
                                new HashMap<>();

                        customer.put("id",
                                rs.getInt("user_id"));

                        customer.put("name",
                                rs.getString("name"));

                        customer.put("mobile",
                                rs.getString("mobile"));

                        customer.put("email",
                                rs.getString("email"));

                        customer.put("address",
                                rs.getString("address"));

                        customer.put("status",
                                rs.getString("status"));

                        customers.add(customer);
                    }
                }
            }

        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(
                    "Manage Customers Error: " + e.getMessage(), e);
        }

        // Send Data to JSP
        request.setAttribute("customers", customers);
        request.setAttribute("totalCustomers", totalCustomers);
        request.setAttribute("activeCustomers", activeCustomers);
        request.setAttribute("inactiveCustomers", inactiveCustomers);
        request.setAttribute("search", search);

        request.getRequestDispatcher("/manageUsers.jsp")
                .forward(request, response);
    }
}
