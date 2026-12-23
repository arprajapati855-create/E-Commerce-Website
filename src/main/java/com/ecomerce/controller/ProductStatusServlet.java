
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ProductStatusServlet")
public class ProductStatusServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        String id = request.getParameter("id");
        String status = request.getParameter("status");

        if (id == null ||
            !(status != null &&
              (status.equals("Active") || status.equals("Inactive")))) {

            response.sendRedirect(
                request.getContextPath() + "/manageProducts.jsp?msg=invalid"
            );
            return;
        }

        try {
            int productId = Integer.parseInt(id);

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    throw new Exception("Database connection failed");
                }

                String sql = "UPDATE products SET status=? WHERE Product_id=?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, status);
                    ps.setInt(2, productId);
                    ps.executeUpdate();
                }
            }

            response.sendRedirect(
                request.getContextPath() + "/manageProducts.jsp?msg=updated"
            );

        } catch (Exception e) {
            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath() + "/manageProducts.jsp?msg=error"
            );
        }
    }
}
