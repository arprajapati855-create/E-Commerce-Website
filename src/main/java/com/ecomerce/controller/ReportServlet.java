package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.IOException;
import java.sql.*;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ReportServlet")
public class ReportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null
                || session.getAttribute("userId") == null
                || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        double totalSales = 0;
        int outOfStock = 0;
        int totalProducts = 0;

        List<Map<String, Object>> recentOrders = new ArrayList<>();
        List<Map<String, Object>> productSales = new ArrayList<>();

        List<String> categoryLabels = new ArrayList<>();
        List<Integer> categoryData = new ArrayList<>();

        List<String> salesLabels = new ArrayList<>();
        List<Double> salesData = new ArrayList<>();

        try (Connection con = DBConnection.getConnection()) {

            // 1. Total Sales - Cancelled orders excluded
            String salesSql
                    = "SELECT COALESCE(SUM(Total_amount),0) AS total "
                    + "FROM orders WHERE status IS NULL OR LOWER(status) <> 'cancelled'";

            try (PreparedStatement ps = con.prepareStatement(salesSql); ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalSales = rs.getDouble("total");
                }
            }

            // 2. Product Stock Report
            String stockSql
                    = "SELECT COUNT(*) AS total, "
                    + "COALESCE(SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END),0) AS out_stock "
                    + "FROM products";

            try (PreparedStatement ps = con.prepareStatement(stockSql); ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalProducts = rs.getInt("total");
                    outOfStock = rs.getInt("out_stock");
                }
            }

            // 3. Category-wise Product Distribution
            String categorySql
                    = "SELECT category, COUNT(*) AS product_count "
                    + "FROM products GROUP BY category ORDER BY category";

            try (PreparedStatement ps = con.prepareStatement(categorySql); ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    categoryLabels.add(rs.getString("category"));
                    categoryData.add(rs.getInt("product_count"));
                }
            }

            // 4. Recent 10 Orders
            String orderSql
                    = "SELECT o.order_id, u.name, o.Total_amount, "
                    + "o.status, o.Order_date "
                    + "FROM orders o "
                    + "LEFT JOIN users u ON o.user_id = u.user_id "
                    + "ORDER BY o.Order_date DESC, o.order_id DESC LIMIT 10";

            try (PreparedStatement ps = con.prepareStatement(orderSql); ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> order = new HashMap<>();

                    order.put("orderId", rs.getInt("order_id"));
                    order.put("name", rs.getString("name"));
                    order.put("amount", rs.getDouble("Total_amount"));
                    order.put("status", rs.getString("status"));
                    order.put("date", rs.getString("Order_date"));

                    recentOrders.add(order);
                }
            }

            // 5. Monthly Sales - Last 6 Months
            String monthlySql
                    = "SELECT DATE_FORMAT(MIN(Order_date), '%b %Y') AS month_name, "
                    + "SUM(Total_amount) AS monthly_sales "
                    + "FROM orders "
                    + "WHERE (LOWER(status) <> 'cancelled' OR status IS NULL) "
                    + "AND Order_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) "
                    + "GROUP BY YEAR(Order_date), MONTH(Order_date) "
                    + "ORDER BY YEAR(Order_date), MONTH(Order_date)";

            try (PreparedStatement ps = con.prepareStatement(monthlySql); ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    salesLabels.add(rs.getString("month_name"));
                    salesData.add(rs.getDouble("monthly_sales"));
                }
            }

            // 6. Product-wise Sales Report
            String productSql
                    = "SELECT p.Product_id, p.Product_name, "
                    + "COALESCE(SUM(oi.quantity),0) AS sold_quantity, "
                    + "COALESCE(SUM(oi.subtotal),0) AS revenue "
                    + "FROM orders_items oi "
                    + "INNER JOIN orders o ON oi.Order_id = o.order_id "
                    + "INNER JOIN products p ON oi.Product_id = p.Product_id "
                    + "WHERE o.status IS NULL OR LOWER(o.status) <> 'cancelled' "
                    + "GROUP BY p.Product_id, p.Product_name "
                    + "ORDER BY sold_quantity DESC";

            try (PreparedStatement ps = con.prepareStatement(productSql); ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> product = new HashMap<>();

                    product.put("productId", rs.getInt("Product_id"));
                    product.put("productName", rs.getString("Product_name"));
                    product.put("soldQuantity", rs.getInt("sold_quantity"));
                    product.put("revenue", rs.getDouble("revenue"));

                    productSales.add(product);
                }
            }

            request.setAttribute("totalSales", totalSales);
            request.setAttribute("outOfStock", outOfStock);
            request.setAttribute("totalProducts", totalProducts);

            request.setAttribute("recentOrders", recentOrders);
            request.setAttribute("productSales", productSales);

            request.setAttribute("categoryLabelsJson",
                    toJsonStrings(categoryLabels));

            request.setAttribute("categoryDataJson",
                    toJsonNumbers(categoryData));

            request.setAttribute("salesLabelsJson",
                    toJsonStrings(salesLabels));

            request.setAttribute("salesDataJson",
                    toJsonNumbers(salesData));

            request.getRequestDispatcher("/reports.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load reports", e);
        }
    }

    private String toJsonStrings(List<String> values) {

        StringBuilder json = new StringBuilder("[");

        for (int i = 0; i < values.size(); i++) {

            if (i > 0) {
                json.append(",");
            }

            String value = values.get(i);

            if (value == null) {
                value = "";
            }

            value = value.replace("\\", "\\\\")
                    .replace("\"", "\\\"")
                    .replace("\n", "\\n")
                    .replace("\r", "\\r")
                    .replace("<", "\\u003c")
                    .replace(">", "\\u003e")
                    .replace("&", "\\u0026");

            json.append("\"").append(value).append("\"");
        }

        return json.append("]").toString();
    }

    private String toJsonNumbers(List<? extends Number> values) {

        StringBuilder json = new StringBuilder("[");

        for (int i = 0; i < values.size(); i++) {

            if (i > 0) {
                json.append(",");
            }

            json.append(values.get(i));
        }

        return json.append("]").toString();
    }
}
