
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/FeedbackServlet")
public class FeedbackServlet extends HttpServlet {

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

        String rating = request.getParameter("rating");
        String message = request.getParameter("message");

        if (rating == null || message == null ||
            message.trim().isEmpty()) {

            response.sendRedirect(ctx + "/feedback.jsp?msg=empty");
            return;
        }

        try {
            int userId = (Integer) session.getAttribute("userId");
            int star = Integer.parseInt(rating);

            if (star < 1 || star > 5) {
                response.sendRedirect(ctx + "/feedback.jsp?msg=invalid");
                return;
            }

            String sql = "INSERT INTO feedback "
                    + "(User_id, Rating, Comment, Feedback_date) "
                    + "VALUES (?, ?, ?, NOW())";

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    throw new Exception("Database connection failed");
                }

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setInt(1, userId);
                    ps.setInt(2, star);
                    ps.setString(3, message.trim());

                    ps.executeUpdate();
                }
            }

            response.sendRedirect(ctx + "/UserDashboardServlet?msg=feedback");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(ctx + "/feedback.jsp?msg=error");
        }
    }
}
