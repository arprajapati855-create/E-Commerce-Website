
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/DeleteProductServlet")
public class DeleteProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String id = request.getParameter("id");

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/manageProducts.jsp?error=invalid");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                throw new Exception("Database connection failed");
            }

            String sql = "UPDATE products SET status = 'Inactive' WHERE Product_id = ?";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, Integer.parseInt(id));

                int result = ps.executeUpdate();

                if (result > 0) {
                    response.sendRedirect(request.getContextPath() + "/manageProducts.jsp?deleted=1");
                } else {
                    response.sendRedirect(request.getContextPath() + "/manageProducts.jsp?error=notfound");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/manageProducts.jsp?error=delete");
        }
    }
}
