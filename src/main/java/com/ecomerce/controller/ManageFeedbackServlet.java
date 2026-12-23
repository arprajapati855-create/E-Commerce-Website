package com.ecomerce.controller;




import com.ecomerce.config.DBConnection;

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
import javax.servlet.http.*;

@WebServlet("/ManageFeedbackServlet")
public class ManageFeedbackServlet extends HttpServlet {

    // ADMIN LOGIN CHECK
    private boolean isAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userId") != null
                && Integer.valueOf(0).equals(session.getAttribute("userType"));
    }

    // SHOW ALL FEEDBACK
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Map<String, Object>> feedbackList = new ArrayList<>();

        int totalFeedback = 0;
        double averageRating = 0;

        String sql =
            "SELECT f.Feedback_id, f.User_id, u.name, " +
            "f.Rating, f.Comment, f.Feedback_date " +
            "FROM feedback f " +
            "LEFT JOIN users u ON f.User_id = u.user_id " +
            "ORDER BY f.Feedback_id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Map<String, Object> item = new HashMap<>();

                item.put("id", rs.getInt("Feedback_id"));
                item.put("userId", rs.getInt("User_id"));
                item.put("name", rs.getString("name"));
                item.put("rating", rs.getInt("Rating"));
                item.put("comment", rs.getString("Comment"));
                item.put("date", rs.getTimestamp("Feedback_date"));

                feedbackList.add(item);

                totalFeedback++;
                averageRating += rs.getInt("Rating");
            }

            if (totalFeedback > 0) {
                averageRating = averageRating / totalFeedback;
            }

            request.setAttribute("feedbackList", feedbackList);
            request.setAttribute("totalFeedback", totalFeedback);
            request.setAttribute("averageRating", averageRating);

            request.getRequestDispatcher("/manageFeedback.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load feedback", e);
        }
    }

    // DELETE FEEDBACK
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        if (!isAdmin(request)) {
            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        String feedbackIdText = request.getParameter("feedbackId");

        try {
            if (feedbackIdText == null || feedbackIdText.trim().isEmpty()) {
                response.sendRedirect(ctx + "/ManageFeedbackServlet?msg=error");
                return;
            }

            int feedbackId = Integer.parseInt(feedbackIdText);

            if (feedbackId <= 0) {
                response.sendRedirect(ctx + "/ManageFeedbackServlet?msg=error");
                return;
            }

            String sql = "DELETE FROM feedback WHERE Feedback_id = ?";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, feedbackId);

                int result = ps.executeUpdate();

                if (result > 0) {
                    response.sendRedirect(ctx + "/ManageFeedbackServlet?msg=deleted");
                } else {
                    response.sendRedirect(ctx + "/ManageFeedbackServlet?msg=notfound");
                }
            }

        } catch (NumberFormatException e) {
            response.sendRedirect(ctx + "/ManageFeedbackServlet?msg=error");

        } catch (Exception e) {
            throw new ServletException("Unable to delete feedback", e);
        }
    }
}
