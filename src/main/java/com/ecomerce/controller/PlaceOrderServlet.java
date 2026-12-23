
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/PlaceOrderServlet")
public class PlaceOrderServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String ctx = request.getContextPath();

        HttpSession session = request.getSession(false);

        // Customer Login Check
        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        Connection con = null;

        try {

            int userId = ((Number) session.getAttribute("userId")).intValue();

            int productId = Integer.parseInt(
                    request.getParameter("product_id"));

            int qty = Integer.parseInt(
                    request.getParameter("qty"));

            String address = request.getParameter("address");
            String payment = request.getParameter("payment");
            String cartIdParam = request.getParameter("cart_id");

            // Validation
            if (productId <= 0 || qty <= 0 ||
                address == null || address.trim().isEmpty() ||
                payment == null ||
                !(payment.equals("UPI") || payment.equals("COD"))) {

                response.sendRedirect(ctx + "/UserDashboardServlet");
                return;
            }

            Integer cartId = null;

            if (cartIdParam != null && !cartIdParam.trim().isEmpty()) {

                cartId = Integer.parseInt(cartIdParam);

                if (cartId <= 0) {
                    response.sendRedirect(ctx + "/MyCartServlet");
                    return;
                }
            }

            con = DBConnection.getConnection();

            if (con == null) {
                throw new SQLException("Database Connection Failed");
            }

            con.setAutoCommit(false);

            // Verify Customer
            String userSql =
                    "SELECT user_id FROM users " +
                    "WHERE user_id = ? AND UserType = 1";

            try (PreparedStatement ps = con.prepareStatement(userSql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new Exception("Customer Not Found");
                    }
                }
            }

            // Verify Cart Item
            if (cartId != null) {

                String cartSql =
                        "SELECT product_id, quantity FROM cart " +
                        "WHERE cart_id = ? AND user_id = ? FOR UPDATE";

                try (PreparedStatement ps = con.prepareStatement(cartSql)) {

                    ps.setInt(1, cartId);
                    ps.setInt(2, userId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new Exception("Cart Item Not Found");
                        }

                        if (rs.getInt("product_id") != productId ||
                            rs.getInt("quantity") != qty) {

                            throw new Exception(
                                    "Cart Details Changed. Please Checkout Again.");
                        }
                    }
                }
            }

            // Fetch Product and Lock Stock
            BigDecimal price;
            int stock;

            String productSql =
                    "SELECT Price, quantity FROM products " +
                    "WHERE Product_id = ? FOR UPDATE";

            try (PreparedStatement ps = con.prepareStatement(productSql)) {

                ps.setInt(1, productId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new Exception("Product Not Found");
                    }

                    price = rs.getBigDecimal("Price");
                    stock = rs.getInt("quantity");
                }
            }

            if (price == null || price.compareTo(BigDecimal.ZERO) < 0) {
                throw new Exception("Invalid Product Price");
            }

            if (stock < qty || stock <= 0) {

                con.rollback();

                response.sendRedirect(
                        ctx + "/UserDashboardServlet?msg=stock");

                return;
            }

            BigDecimal total =
                    price.multiply(BigDecimal.valueOf(qty));

            String status = payment.equals("UPI")
                    ? "PENDING_PAYMENT"
                    : "PLACED";

            // 1. Insert Order
            int orderId;

            String orderSql =
                    "INSERT INTO orders " +
                    "(user_id, Total_amount, status, address, Order_date) " +
                    "VALUES (?, ?, ?, ?, NOW())";

            try (PreparedStatement ps = con.prepareStatement(
                    orderSql, Statement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, userId);
                ps.setBigDecimal(2, total);
                ps.setString(3, status);
                ps.setString(4, address.trim());

                ps.executeUpdate();

                try (ResultSet rs = ps.getGeneratedKeys()) {

                    if (!rs.next()) {
                        throw new Exception("Order ID Not Generated");
                    }

                    orderId = rs.getInt(1);
                }
            }

            // 2. Insert Order Items
            String itemSql =
                    "INSERT INTO orders_items " +
                    "(Order_id, Product_id, quantity, Price, subtotal) " +
                    "VALUES (?, ?, ?, ?, ?)";

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, productId);
                ps.setInt(3, qty);
                ps.setBigDecimal(4, price);
                ps.setBigDecimal(5, total);

                ps.executeUpdate();
            }

            // 3. Insert Payment into YOUR payment table
            String paymentSql =
                    "INSERT INTO payment " +
                    "(order_id, upi_id, amount, Payment_status, Payment_Date, Order_status) " +
                    "VALUES (?, ?, ?, ?, CURDATE(), ?)";

            try (PreparedStatement ps = con.prepareStatement(paymentSql)) {

                ps.setInt(1, orderId);

                // UPI ID will be saved after UPI details are submitted
                ps.setNull(2, Types.VARCHAR);

                ps.setBigDecimal(3, total);

                // Initial payment status
                ps.setString(4, "Pending");

                ps.setString(5, status);

                ps.executeUpdate();
            }

            // 4. Reduce Product Stock
            String updateSql =
                    "UPDATE products SET quantity = quantity - ? " +
                    "WHERE Product_id = ? AND quantity >= ?";

            try (PreparedStatement ps = con.prepareStatement(updateSql)) {

                ps.setInt(1, qty);
                ps.setInt(2, productId);
                ps.setInt(3, qty);

                if (ps.executeUpdate() != 1) {
                    throw new Exception("Stock Update Failed");
                }
            }

            // 5. Remove Purchased Cart Item
            if (cartId != null) {

                String deleteCartSql =
                        "DELETE FROM cart WHERE cart_id = ? AND user_id = ?";

                try (PreparedStatement ps = con.prepareStatement(deleteCartSql)) {

                    ps.setInt(1, cartId);
                    ps.setInt(2, userId);

                    ps.executeUpdate();
                }
            }

            // Commit Transaction
            con.commit();

            // 6. Redirect
            if (payment.equals("UPI")) {

                response.sendRedirect(
                        ctx + "/UPI.jsp?order_id=" + orderId);

            } else {

                response.sendRedirect(
                        ctx + "/OrderSuccessServlet?order_id=" + orderId);
            }

        } catch (NumberFormatException e) {

            rollback(con);

            response.sendRedirect(ctx + "/UserDashboardServlet");

        } catch (Exception e) {

            rollback(con);

            throw new ServletException("Order Placement Failed", e);

        } finally {

            try {
                if (con != null) {
                    con.setAutoCommit(true);
                    con.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private void rollback(Connection con) {

        try {
            if (con != null) {
                con.rollback();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
