package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UpdateProfileServlet")
public class UpdateProfileServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String ctx = request.getContextPath();

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("userId") == null
                || !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        String name = request.getParameter("name");
        String mobile = request.getParameter("mobile");
        String address = request.getParameter("address");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (name == null || mobile == null
                || address == null || email == null || password == null
                || name.trim().isEmpty()
                || address.trim().isEmpty()
                || !mobile.matches("[0-9]{10}")
                || !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")
                || (!password.isEmpty() && password.length() < 6)) {

            response.sendRedirect(ctx + "/profile.jsp?msg=invalid");
            return;
        }

        String sql;

        if (password.trim().isEmpty()) {
            sql = "UPDATE users SET name=?, mobile=?, address=?, email=? "
                    + "WHERE user_id=?";
        } else {
            sql = "UPDATE users SET name=?, mobile=?, address=?, email=?, password=? "
                    + "WHERE user_id=?";
        }

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, name.trim());
                ps.setString(2, mobile.trim());
                ps.setString(3, address.trim());
                ps.setString(4, email.trim());

                if (password.trim().isEmpty()) {
                    ps.setInt(5, userId);
                } else {
                    ps.setString(5, password);
                    ps.setInt(6, userId);
                }

                int result = ps.executeUpdate();

                if (result > 0) {
                    session.setAttribute("name", name.trim());

                    response.sendRedirect(
                            ctx + "/UserDashboardServlet?msg=profileUpdated"
                    );
                } else {
                    response.sendRedirect(
                            ctx + "/UserDashboardServlet?msg=profileUpdated"
                    );
                }
            }

        } catch (Exception e) {
            e.printStackTrace();

            response.sendRedirect(
                    ctx + "/profile.jsp?msg=error"
            );
        }
    }
}
