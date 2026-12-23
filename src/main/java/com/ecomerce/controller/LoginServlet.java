
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {

            Connection con = DBConnection.getConnection();

            String sql = "SELECT * FROM users WHERE email=? AND password=? AND status='Active'";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, email);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                int userId = rs.getInt("user_id");
                int userType = rs.getInt("UserType");
                String name = rs.getString("name");

                HttpSession session = request.getSession();

                session.setAttribute("userId", userId);
                session.setAttribute("name", name);
                session.setAttribute("userType", userType);

                if (userType == 1) {

                    response.sendRedirect("userDashboard.jsp");

                } else if (userType == 0) {

                    response.sendRedirect("adminDashboard.jsp");

                }

            } else {

                response.sendRedirect("login.jsp?error=invalid");

            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();
            response.getWriter().println("Login Error: " + e.getMessage());

        }
    }
}
