
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.Locale"%>
<%@page import="com.ecomerce.config.DBConnection"%>

<%!
    public String jsEscape(String value) {
        if (value == null) return "";
        return value.replace("\\", "\\\\")
                    .replace("'", "\\'")
                    .replace("\"", "\\\"")
                    .replace("\r", " ")
                    .replace("\n", " ");
    }
%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    String name = (String) session.getAttribute("name");

    String totalCustomers = "0";
    String totalProducts = "0";
    String totalOrders = "0";
    String totalSales = "0.00";

    // Total Customers
    try (Connection con = DBConnection.getConnection()) {
        if (con != null) {
            try (PreparedStatement ps = con.prepareStatement(
                "SELECT COUNT(*) FROM users WHERE UserType=1");
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalCustomers = String.valueOf(rs.getInt(1));
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    // Total Products
    try (Connection con = DBConnection.getConnection()) {
        if (con != null) {
            try (PreparedStatement ps = con.prepareStatement(
                "SELECT COUNT(*) FROM products");
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalProducts = String.valueOf(rs.getInt(1));
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    // Total Orders and Total Sales
    String orderSql =
        "SELECT COUNT(*), COALESCE(SUM(Total_amount),0) " +
        "FROM orders " +
        "WHERE status IN ('Confirmed','PLACED','Delivered')";

    try (Connection con = DBConnection.getConnection()) {
        if (con != null) {
            try (PreparedStatement ps = con.prepareStatement(orderSql);
                 ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    totalOrders = String.valueOf(rs.getInt(1));
                    totalSales = String.format(
                        Locale.US, "%.2f", rs.getDouble(2)
                    );
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    // Product Sales Chart
    StringBuilder productLabels = new StringBuilder("[");
    StringBuilder productValues = new StringBuilder("[");

    String productSql =
        "SELECT p.Product_id, p.Product_name, " +
        "SUM(oi.quantity) AS sold " +
        "FROM orders_items oi " +
        "JOIN orders o ON oi.Order_id = o.order_id " +
        "JOIN products p ON oi.Product_id = p.Product_id " +
        "WHERE o.status IN ('Confirmed','PLACED','Delivered') " +
        "GROUP BY p.Product_id, p.Product_name " +
        "ORDER BY sold DESC LIMIT 5";

    try (Connection con = DBConnection.getConnection()) {
        if (con != null) {
            try (PreparedStatement ps = con.prepareStatement(productSql);
                 ResultSet rs = ps.executeQuery()) {

                boolean first = true;

                while (rs.next()) {

                    if (!first) {
                        productLabels.append(",");
                        productValues.append(",");
                    }

                    String productName =
                        rs.getString("Product_name") +
                        " (ID: " + rs.getInt("Product_id") + ")";

                    productLabels.append("'")
                                 .append(jsEscape(productName))
                                 .append("'");

                    productValues.append(rs.getInt("sold"));

                    first = false;
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    productLabels.append("]");
    productValues.append("]");

    // Monthly Sales Chart - Current Year
    double[] monthlySales = new double[12];

    String monthlySql =
        "SELECT MONTH(Order_date) AS monthNo, " +
        "SUM(Total_amount) AS sales " +
        "FROM orders " +
        "WHERE YEAR(Order_date)=YEAR(CURDATE()) " +
        "AND status IN ('Confirmed','PLACED','Delivered') " +
        "GROUP BY MONTH(Order_date)";

    try (Connection con = DBConnection.getConnection()) {
        if (con != null) {
            try (PreparedStatement ps = con.prepareStatement(monthlySql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    int month = rs.getInt("monthNo");

                    if (month >= 1 && month <= 12) {
                        monthlySales[month - 1] =
                            rs.getDouble("sales");
                    }
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    StringBuilder monthlyValues = new StringBuilder("[");

    for (int i = 0; i < 12; i++) {
        if (i > 0) {
            monthlyValues.append(",");
        }

        monthlyValues.append(
            String.format(Locale.US, "%.2f", monthlySales[i])
        );
    }

    monthlyValues.append("]");
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>Admin Dashboard | E-comerce</title>
<meta name="viewport" content="width=device-width, initial-scale=1">

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, sans-serif;
    background: #f1f3f7;
    color: #222;
}

.sidebar {
    width: 250px;
    height: 100vh;
    position: fixed;
    top: 0;
    left: 0;
    background: linear-gradient(180deg, #7014d5, #286cf0);
    color: white;
    padding-top: 30px;
}

.logo {
    text-align: center;
    font-size: 25px;
    font-weight: bold;
    margin-bottom: 45px;
}

.sidebar a {
    display: block;
    padding: 17px 30px;
    color: white;
    text-decoration: none;
    font-size: 17px;
    transition: 0.3s;
}

.sidebar a:hover,
.sidebar a.active {
    background: rgba(255,255,255,0.18);
    border-left: 5px solid #fff;
}

.logout {
    margin-top: 35px;
    color: #ffb2c1 !important;
}

.main {
    margin-left: 250px;
    padding: 20px 25px;
}

.topbar {
    background: white;
    padding: 30px;
    border-radius: 10px;
    box-shadow: 0 3px 10px rgba(0,0,0,0.08);
    margin-bottom: 28px;
}

.topbar h2 {
    font-size: 25px;
}

.welcome {
    margin-top: 10px;
    color: #777;
}

.stats {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 22px;
    margin-bottom: 28px;
}

.stat-card {
    background: white;
    padding: 35px 15px;
    text-align: center;
    border-radius: 10px;
    box-shadow: 0 3px 10px rgba(0,0,0,0.08);
    transition: 0.3s;
}

.stat-card:hover {
    transform: translateY(-5px);
}

.stat-card h1 {
    font-size: 30px;
    margin-bottom: 18px;
    color: #111;
}

.stat-card p {
    font-size: 19px;
    color: #444;
}

.charts {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 25px;
}

.chart-card {
    background: white;
    padding: 25px;
    border-radius: 10px;
    box-shadow: 0 3px 10px rgba(0,0,0,0.08);
    min-width: 0;
}

.chart-card h3 {
    margin-bottom: 30px;
    font-size: 21px;
}

.chart-box {
    position: relative;
    height: 300px;
    width: 100%;
}

footer {
    text-align: center;
    padding: 25px;
    margin-top: 30px;
    color: #777;
}

@media(max-width: 1100px) {
    .stats {
        grid-template-columns: repeat(2, 1fr);
    }

    .charts {
        grid-template-columns: 1fr;
    }
}

@media(max-width: 650px) {
    .sidebar {
        width: 100%;
        height: auto;
        position: relative;
        padding-top: 15px;
    }

    .logo {
        margin-bottom: 10px;
    }

    .sidebar a {
        display: inline-block;
        padding: 12px;
        font-size: 14px;
    }

    .logout {
        margin-top: 0;
    }

    .main {
        margin-left: 0;
        padding: 15px;
    }

    .stats {
        grid-template-columns: 1fr;
    }
}

</style>
</head>

<body>

<!-- Sidebar -->

<div class="sidebar">

    <div class="logo">ADMIN PANEL</div>

    <a href="#" class="active">Dashboard</a>

    <a href="<%=ctx%>/manageProducts.jsp">Products</a>

    <a href="<%=ctx%>/OrderDashboardServlet">Orders</a>

    <a href="<%=ctx%>/ManageCustomersServlet">Customers</a>

    <a href="<%=ctx%>/ReportServlet">Reports</a>

    <a href="<%=ctx%>/ManagePaymentServlet">Payment</a>

    <a href="<%=ctx%>/ManageFeedbackServlet">Feedback</a>

    <a href="<%=ctx%>/index.jsp" class="logout">Logout</a>

</div>

<!-- Main Dashboard -->

<div class="main">

    <div class="topbar">

        <h2>E-comerce Dashboard</h2>

        <p class="welcome">
            Welcome Admin, <%=name%>
        </p>

    </div>

    <!-- Statistics -->

    <div class="stats">

        <div class="stat-card">
            <h1><%=totalCustomers%></h1>
            <p>Total Customers</p>
        </div>

        <div class="stat-card">
            <h1><%=totalProducts%></h1>
            <p>Total Products</p>
        </div>

        <div class="stat-card">
            <h1><%=totalOrders%></h1>
            <p>Total Orders</p>
        </div>

        <div class="stat-card">
            <h1>&#8377;<%=totalSales%></h1>
            <p>Total Sales</p>
        </div>

    </div>

    <!-- Charts -->

    <div class="charts">

        <div class="chart-card">

            <h3>Product Sales</h3>

            <div class="chart-box">
                <canvas id="productChart"></canvas>
            </div>

        </div>

        <div class="chart-card">

            <h3>Monthly Sales</h3>

            <div class="chart-box">
                <canvas id="monthlyChart"></canvas>
            </div>

        </div>

    </div>

    <!-- Footer -->

    <footer>
        <p>E-comerce - Admin Panel</p>
        <p>Contact: +91 6352414699</p>
        <p>Email: support@ecomerce.com</p>
        <p>Copyright &copy; 2026 E-comerce</p>
    </footer>

</div>

<script>

// Product Sales Chart

new Chart(document.getElementById('productChart'), {

    type: 'bar',

    data: {
        labels: <%=productLabels.toString()%>,

        datasets: [{
            label: 'Sold Quantity',
            data: <%=productValues.toString()%>,
            backgroundColor: '#2878ed',
            borderRadius: 3
        }]
    },

    options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: {
            y: {
                beginAtZero: true,
                ticks: {
                    precision: 0
                }
            }
        }
    }

});


// Monthly Sales Chart

new Chart(document.getElementById('monthlyChart'), {

    type: 'line',

    data: {
        labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May',
                 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
                 'Nov', 'Dec'],

        datasets: [{
            label: 'Monthly Sales ₹',
            data: <%=monthlyValues.toString()%>,
            borderColor: '#7516d5',
            backgroundColor: 'rgba(117,22,213,0.1)',
            borderWidth: 3,
            tension: 0.3,
            fill: false
        }]
    },

    options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: {
            y: {
                beginAtZero: true
            }
        }
    }

});

</script>

</body>
</html>
