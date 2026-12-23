
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="java.text.NumberFormat"%>

<%!
    public String esc(Object value) {
        if (value == null) {
            return "";
        }
        return String.valueOf(value)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    Double totalSales = (Double) request.getAttribute("totalSales");
    Integer outOfStock = (Integer) request.getAttribute("outOfStock");
    Integer totalProducts = (Integer) request.getAttribute("totalProducts");

    if (totalSales == null) {
        totalSales = 0.0;
    }
    if (outOfStock == null) {
        outOfStock = 0;
    }
    if (totalProducts == null) {
        totalProducts = 0;
    }

    List<Map<String, Object>> recentOrders
            = (List<Map<String, Object>>) request.getAttribute("recentOrders");

    List<Map<String, Object>> productSales
            = (List<Map<String, Object>>) request.getAttribute("productSales");

    if (recentOrders == null) {
        recentOrders = new ArrayList<>();
    }
    if (productSales == null) {
        productSales = new ArrayList<>();
    }

    String categoryLabelsJson
            = (String) request.getAttribute("categoryLabelsJson");

    String categoryDataJson
            = (String) request.getAttribute("categoryDataJson");

    String salesLabelsJson
            = (String) request.getAttribute("salesLabelsJson");

    String salesDataJson
            = (String) request.getAttribute("salesDataJson");

    if (categoryLabelsJson == null) {
        categoryLabelsJson = "[]";
    }
    if (categoryDataJson == null) {
        categoryDataJson = "[]";
    }
    if (salesLabelsJson == null) {
        salesLabelsJson = "[]";
    }
    if (salesDataJson == null) {
        salesDataJson = "[]";
    }

    NumberFormat currency
            = NumberFormat.getNumberInstance(new Locale("en", "IN"));

    currency.setMinimumFractionDigits(2);
    currency.setMaximumFractionDigits(2);

    String[][] menu = {
        {"Dashboard", "AdminDashboardServlet"},
        {"Products", "ManageProductsServlet"},
        {"Orders", "OrderDashboardServlet"},
        {"Customers", "ManageCustomersServlet"},
        {"Reports", "OrderDashboardServlet"},
        {"Payment", "ManagePaymentServlet"},
        {"Feedback", "ManageFeedbackServlet"},
        {"Logout", "LogoutServlet"}
    };
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">

        <title>Business Reports | Admin</title>

        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

        <style>
            * {
                box-sizing: border-box;
            }

            body {
                margin: 0;
                font-family: 'Segoe UI', Arial, sans-serif;
                background: #f1f3f6;
            }

            .sidebar {
                width: 220px;
                height: 100vh;
                position: fixed;
                top: 0;
                left: 0;
                background: linear-gradient(#6a11cb,#2575fc);
                color: white;
                padding-top: 20px;
            }

            .sidebar h2 {
                text-align: center;
                margin-bottom: 30px;
                font-size: 21px;
            }

            .sidebar a {
                display: block;
                padding: 15px 25px;
                color: rgba(255,255,255,.85);
                text-decoration: none;
                transition: .3s;
            }

            .sidebar a:hover,
            .sidebar a.active {
                background: rgba(255,255,255,.15);
                color: white;
                padding-left: 35px;
            }

            .main {
                margin-left: 220px;
                padding: 28px;
            }

            .header {
                background: white;
                padding: 20px 24px;
                border-radius: 12px;
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 22px;
                box-shadow: 0 3px 12px rgba(0,0,0,.05);
            }

            .header h2 {
                margin: 0;
                color: #333;
            }

            .header p {
                margin: 5px 0 0;
                color: #777;
            }

            .header-actions {
                display: flex;
                gap: 9px;
                flex-wrap: wrap;
            }

            .btn {
                padding: 11px 17px;
                border: none;
                border-radius: 7px;
                color: white;
                text-decoration: none;
                cursor: pointer;
                font-weight: 600;
            }

            .btn-back {
                background: #6c757d;
            }
            .btn-print {
                background: #198754;
            }

            .stats {
                display: grid;
                grid-template-columns: repeat(4,1fr);
                gap: 18px;
                margin-bottom: 22px;
            }

            .stat-card, .report-card {
                background: white;
                padding: 22px;
                border-radius: 12px;
                box-shadow: 0 3px 12px rgba(0,0,0,.05);
            }

            .stat-card h4 {
                margin: 0;
                color: #777;
                font-size: 14px;
            }

            .stat-card h2 {
                margin: 12px 0 0;
                font-size: 27px;
            }

            .green {
                color: #198754;
            }
            .red {
                color: #dc3545;
            }
            .blue {
                color: #2575fc;
            }
            .purple {
                color: #6a11cb;
            }

            .chart-grid {
                display: grid;
                grid-template-columns: repeat(2,minmax(0,1fr));
                gap: 20px;
                margin-bottom: 22px;
            }

            .report-card h3 {
                margin: 0 0 18px;
                color: #333;
            }

            .chart-box {
                height: 280px;
                position: relative;
            }

            .table-card {
                margin-bottom: 22px;
            }

            .table-wrap {
                overflow-x: auto;
            }

            table {
                width: 100%;
                min-width: 650px;
                border-collapse: collapse;
            }

            th, td {
                padding: 13px;
                text-align: left;
                border-bottom: 1px solid #eee;
            }

            th {
                background: #f8f9fa;
                color: #555;
            }

            .status {
                padding: 5px 11px;
                border-radius: 20px;
                background: #e8efff;
                color: #2575fc;
                font-size: 12px;
            }

            .empty {
                text-align: center;
                padding: 25px;
                color: #888;
            }

            .footer {
                text-align: center;
                color: #777;
                margin-top: 25px;
            }

            @media(max-width:1000px) {
                .stats {
                    grid-template-columns: repeat(2,1fr);
                }
                .chart-grid {
                    grid-template-columns: 1fr;
                }
            }

            @media(max-width:650px) {
                .sidebar {
                    width: 160px;
                }
                .main {
                    margin-left: 160px;
                    padding: 12px;
                }
                .stats {
                    grid-template-columns: 1fr;
                }
                .header {
                    align-items: flex-start;
                    flex-direction: column;
                    gap: 15px;
                }
            }

            @media print {
                .sidebar, .header-actions {
                    display: none !important;
                }
                .main {
                    margin: 0;
                    padding: 0;
                }
                body {
                    background: white;
                }
                .stat-card, .report-card {
                    box-shadow: none;
                    border: 1px solid #ddd;
                    break-inside: avoid;
                }
            }
        </style>
    </head>

    <body>

        <div class="sidebar">
            <h2>ADMIN PANEL</h2>

            <% for (String[] item : menu) {%>
            <a href="<%=ctx%>/<%=item[1]%>"
               class="<%=item[0].equals("Reports") ? "active" : ""%>"
               style="<%=item[0].equals("Logout") ? "margin-top:40px;color:#ffb3b3;" : ""%>">
                <%=item[0]%>
            </a>
            <% }%>
        </div>

        <div class="main">

            <div class="header">
                <div>
                    <h2>Business Analytics Report</h2>
                    <p>Sales, Inventory and Product Performance</p>
                </div>

                <div class="header-actions">
                    <button class="btn btn-print" onclick="window.print()">
                        Print Report
                    </button>
                </div>
            </div>

            <!-- SUMMARY CARDS -->
            <div class="stats">

                <div class="stat-card">
                    <h4>Total Revenue</h4>
                    <h2 class="green">
                        &#8377;<%=currency.format(totalSales)%>
                    </h2>
                </div>

                <div class="stat-card">
                    <h4>Total Products</h4>
                    <h2 class="blue"><%=totalProducts%></h2>
                </div>

                <div class="stat-card">
                    <h4>Out of Stock</h4>
                    <h2 class="red"><%=outOfStock%></h2>
                </div>

                <div class="stat-card">
                    <h4>In Stock Products</h4>
                    <h2 class="purple"><%=totalProducts - outOfStock%></h2>
                </div>

            </div>

            <!-- CHARTS -->
            <div class="chart-grid">

                <div class="report-card">
                    <h3>Monthly Sales Performance</h3>
                    <div class="chart-box">
                        <canvas id="salesChart"></canvas>
                    </div>
                </div>

                <div class="report-card">
                    <h3>Category-wise Product Distribution</h3>
                    <div class="chart-box">
                        <canvas id="categoryChart"></canvas>
                    </div>
                </div>

            </div>

            <!-- PRODUCT SALES -->
            <div class="report-card table-card">

                <h3>Product-wise Sales Report</h3>

                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Product ID</th>
                                <th>Product Name</th>
                                <th>Quantity Sold</th>
                                <th>Total Revenue</th>
                            </tr>
                        </thead>

                        <tbody>
                            <% if (productSales.isEmpty()) { %>

                            <tr>
                                <td colspan="4" class="empty">
                                    No Product Sales Found
                                </td>
                            </tr>

                            <% } else {
                                for (Map<String, Object> product : productSales) {
                            %>

                            <tr>
                                <td><%=product.get("productId")%></td>
                                <td><%=esc(product.get("productName"))%></td>
                                <td><%=product.get("soldQuantity")%></td>
                                <td>
                                    &#8377;<%=currency.format(
                                    ((Number) product.get("revenue")).doubleValue())%>
                                </td>
                            </tr>

                            <%  }
                    } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- RECENT ORDERS -->
            <div class="report-card table-card">

                <h3>Recent Order Transactions</h3>

                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Order ID</th>
                                <th>Customer</th>
                                <th>Amount</th>
                                <th>Status</th>
                                <th>Date</th>
                            </tr>
                        </thead>

                        <tbody>
                            <% if (recentOrders.isEmpty()) { %>

                            <tr>
                                <td colspan="5" class="empty">
                                    No Orders Found
                                </td>
                            </tr>

                            <% } else {
                                for (Map<String, Object> order : recentOrders) {
                            %>

                            <tr>
                                <td>#<%=order.get("orderId")%></td>
                                <td>
                                    <%=order.get("name") == null
                                    ? "Unknown User" : esc(order.get("name"))%>
                                </td>
                                <td>
                                    &#8377;<%=currency.format(
                                    ((Number) order.get("amount")).doubleValue())%>
                                </td>
                                <td>
                                    <span class="status">
                                        <%=esc(order.get("status") == null
                                        ? "Unknown" : order.get("status"))%>
                                    </span>
                                </td>
                                <td><%=esc(order.get("date"))%></td>
                            </tr>

                            <%  }
                    }%>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="footer">
                E-Commerce Management System | Admin Reports
            </div>

        </div>

        <script>
            // Monthly Sales Chart
            const salesLabels = <%=salesLabelsJson%>;
            const salesData = <%=salesDataJson%>;

            new Chart(document.getElementById('salesChart'), {
                type: 'line',
                data: {
                    labels: salesLabels,
                    datasets: [{
                            label: 'Monthly Sales (₹)',
                            data: salesData,
                            borderColor: '#198754',
                            backgroundColor: 'rgba(25,135,84,.12)',
                            fill: true,
                            tension: .35
                        }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });

            // Category Chart
            const categoryLabels = <%=categoryLabelsJson%>;
            const categoryData = <%=categoryDataJson%>;

            new Chart(document.getElementById('categoryChart'), {
                type: 'pie',
                data: {
                    labels: categoryLabels,
                    datasets: [{
                            data: categoryData,
                            backgroundColor: [
                                '#6a11cb', '#2575fc', '#ffc107',
                                '#28a745', '#dc3545', '#17a2b8',
                                '#fd7e14', '#6610f2'
                            ]
                        }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });
        </script>

    </body>
</html>
