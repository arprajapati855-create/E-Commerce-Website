
<%@page import="java.sql.*"%>
<%@page import="com.ecomerce.config.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    int totalOrders = 0;
    int delivered = 0;
    int active = 0;
    int cancelled = 0;
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Order Management | Admin Panel</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">

        <style>
            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }

            body {
                font-family: Arial, sans-serif;
                background: #f2f4f8;
                color: #222;
            }

            .sidebar {
                width: 260px;
                height: 100vh;
                position: fixed;
                top: 0;
                left: 0;
                background: linear-gradient(180deg,#6810c9,#286af5);
                color: white;
                padding-top: 35px;
            }

            .sidebar h2 {
                text-align: center;
                margin-bottom: 40px;
                font-size: 27px;
            }

            .sidebar a {
                display: block;
                padding: 17px 30px;
                color: white;
                text-decoration: none;
                font-size: 17px;
            }

            .sidebar a:hover,
            .sidebar a.active {
                background: rgba(255,255,255,.22);
            }

            .main {
                margin-left: 260px;
                padding: 30px;
            }

            .header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                flex-wrap: wrap;
                gap: 15px;
                margin-bottom: 30px;
            }

            .header h1 {
                font-size: 29px;
            }

            .header-actions {
                display: flex;
                gap: 12px;
                flex-wrap: wrap;
            }

            .header-btn {
                color: white;
                padding: 12px 22px;
                border-radius: 7px;
                text-decoration: none;
                font-weight: bold;
            }

            .back-btn {
                background: #2868e8;
            }

            .logout {
                background: #e94343;
            }

            .stats {
                display: grid;
                grid-template-columns: repeat(4,1fr);
                gap: 20px;
                margin-bottom: 30px;
            }

            .stat-card {
                padding: 28px 15px;
                border-radius: 13px;
                color: white;
                box-shadow: 0 4px 12px rgba(0,0,0,.08);
                text-align: center;
            }

            .stat-card h2 {
                font-size: 30px;
                margin-bottom: 10px;
            }

            .stat-card p {
                font-size: 16px;
            }

            .blue {
                background: #2868e8;
            }
            .green {
                background: #18a558;
            }
            .yellow {
                background: #f1aa16;
            }
            .red {
                background: #e94343;
            }

            .table-box {
                background: white;
                padding: 25px;
                border-radius: 13px;
                box-shadow: 0 3px 12px rgba(0,0,0,.07);
            }

            .table-title {
                font-size: 23px;
                margin-bottom: 25px;
            }

            .table-responsive {
                width: 100%;
                overflow-x: auto;
            }

            table {
                width: 100%;
                min-width: 950px;
                border-collapse: collapse;
            }

            th {
                background: #2868e8;
                color: white;
                padding: 17px 12px;
                font-size: 16px;
            }

            td {
                padding: 17px 10px;
                text-align: center;
                border-bottom: 1px solid #e5e5e5;
                font-size: 15px;
            }

            tr:hover {
                background: #f7f9ff;
            }

            .amount {
                color: #138b37;
                font-weight: bold;
            }

            .status {
                display: inline-block;
                padding: 8px 13px;
                border-radius: 20px;
                color: white;
                font-size: 12px;
                font-weight: bold;
            }

            .placed {
                background: #f0a000;
            }
            .shipped {
                background: #3985ed;
            }
            .delivered {
                background: #159b58;
            }
            .cancelled {
                background: #e94343;
            }
            .other {
                background: #777;
            }

            .action-row {
                display: flex;
                justify-content: center;
                gap: 6px;
                flex-wrap: wrap;
            }

            .action-row form {
                display: inline-block;
            }

            .btn {
                border: none;
                padding: 9px 12px;
                border-radius: 6px;
                color: white;
                font-weight: bold;
                cursor: pointer;
                text-decoration: none;
                font-size: 12px;
                display: inline-block;
            }

            .btn-placed {
                background: #f0a000;
            }
            .btn-ship {
                background: #3985ed;
            }
            .btn-deliver {
                background: #159b58;
            }
            .btn-track {
                background: #8955e8;
            }
            .btn-delete {
                background: #e94343;
            }

            .btn:hover, .header-btn:hover {
                opacity: .85;
            }

            .cancel-text {
                color: #e32626;
                font-weight: bold;
                background: #ffe5e5;
                padding: 9px;
                border-radius: 5px;
                display: inline-block;
            }

            .empty {
                padding: 30px;
                color: #777;
            }

            @media(max-width:1000px) {
                .stats {
                    grid-template-columns: repeat(2,1fr);
                }
            }

            @media(max-width:700px) {
                .sidebar {
                    width: 100%;
                    height: auto;
                    position: relative;
                }

                .sidebar h2 {
                    margin-bottom: 10px;
                }

                .sidebar a {
                    display: inline-block;
                    padding: 12px;
                }

                .main {
                    margin-left: 0;
                    padding: 15px;
                }

                .stats {
                    grid-template-columns: 1fr;
                }

                .header h1 {
                    font-size: 22px;
                }
            }
        </style>
    </head>

    <body>

        <div class="sidebar">

            <h2>Admin Panel</h2>

            <a href="<%=ctx%>/adminDashboard.jsp">Dashboard</a>
            <a href="<%=ctx%>/manageProducts.jsp">Products</a>
            <a href="<%=ctx%>/OrderDashboardServlet" class="active">Orders</a>
            <a href="<%=ctx%>/ManageCustomersServlet">Customers</a>
            <a href="<%=request.getContextPath()%>/ReportServlet">Reports</a>
            <a href="<%=request.getContextPath()%>/ManagePaymentServlet">Payment</a>
            <a href="<%=request.getContextPath()%>/FeedbackServlet">Feedback</a>
            <a href="<%=ctx%>/LogoutServlet">Logout</a>

        </div>

        <div class="main">

            <div class="header">

                <h1>Order Management</h1>

                <div class="header-actions">

                    <a href="<%=ctx%>/LogoutServlet"
                       class="header-btn logout">
                        Logout
                    </a>

                </div>

            </div>

            <%
                String countSQL
                        = "SELECT COUNT(*) AS total, "
                        + "COALESCE(SUM(CASE WHEN LOWER(status)='delivered' THEN 1 ELSE 0 END),0) AS delivered, "
                        + "COALESCE(SUM(CASE WHEN LOWER(status) IN ('placed','pending','shipped') THEN 1 ELSE 0 END),0) AS active, "
                        + "COALESCE(SUM(CASE WHEN LOWER(status)='cancelled' THEN 1 ELSE 0 END),0) AS cancelled "
                        + "FROM orders";

                try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(countSQL); ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        totalOrders = rs.getInt("total");
                        delivered = rs.getInt("delivered");
                        active = rs.getInt("active");
                        cancelled = rs.getInt("cancelled");
                    }

                } catch (Exception e) {
            %>
            <p style="color:red;margin-bottom:15px;">
                Database Error: <%=e.getMessage()%>
            </p>
            <%
                }
            %>

            <div class="stats">

                <div class="stat-card blue">
                    <h2><%=totalOrders%></h2>
                    <p>Total Orders</p>
                </div>

                <div class="stat-card green">
                    <h2><%=delivered%></h2>
                    <p>Delivered Orders</p>
                </div>

                <div class="stat-card yellow">
                    <h2><%=active%></h2>
                    <p>Active / Pending</p>
                </div>

                <div class="stat-card red">
                    <h2><%=cancelled%></h2>
                    <p>Cancelled Orders</p>
                </div>

            </div>

            <div class="table-box">

                <h2 class="table-title">All Orders</h2>

                <div class="table-responsive">

                    <table>

                        <tr>
                            <th>Order ID</th>
                            <th>Customer</th>
                            <th>Total Amount</th>
                            <th>Date</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>

                        <%
                            String sql
                                    = "SELECT o.order_id, o.Total_amount, o.status, "
                                    + "o.Order_date, u.name "
                                    + "FROM orders o "
                                    + "LEFT JOIN users u ON o.user_id=u.user_id "
                                    + "ORDER BY o.order_id DESC";

                            try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {

                                boolean found = false;

                                while (rs.next()) {

                                    found = true;

                                    int orderId = rs.getInt("order_id");

                                    String status = rs.getString("status");

                                    if (status == null) {
                                        status = "Pending";
                                    }

                                    String css = "other";

                                    if (status.equalsIgnoreCase("Placed"))
                                        css = "placed";
                                    else if (status.equalsIgnoreCase("Shipped"))
                                        css = "shipped";
                                    else if (status.equalsIgnoreCase("Delivered"))
                                        css = "delivered";
                                    else if (status.equalsIgnoreCase("Cancelled"))
                                        css = "cancelled";
                        %>

                        <tr>

                            <td>#<%=orderId%></td>

                            <td>
                                    <b><%=rs.getString("name") == null
                                ? "Unknown Customer"
                                : rs.getString("name")%></b>
                            </td>

                            <td class="amount">
                                ₹<%=rs.getBigDecimal("Total_amount")%>
                            </td>

                            <td>
                                <%=rs.getDate("Order_date")%>
                            </td>

                            <td>
                                <span class="status <%=css%>">
                                    <%=status.toUpperCase()%>
                                </span>
                            </td>

                            <td>

                                <% if (!status.equalsIgnoreCase("Cancelled")) {%>

                                <div class="action-row">

                                    <form action="<%=ctx%>/OrderStatusServlet" method="post">
                                        <input type="hidden" name="orderId" value="<%=orderId%>">
                                        <input type="hidden" name="status" value="Placed">
                                        <button type="submit" class="btn btn-placed">Placed</button>
                                    </form>

                                    <form action="<%=ctx%>/OrderStatusServlet" method="post">
                                        <input type="hidden" name="orderId" value="<%=orderId%>">
                                        <input type="hidden" name="status" value="Shipped">
                                        <button type="submit" class="btn btn-ship">Ship</button>
                                    </form>

                                    <form action="<%=ctx%>/OrderStatusServlet" method="post">
                                        <input type="hidden" name="orderId" value="<%=orderId%>">
                                        <input type="hidden" name="status" value="Delivered">
                                        <button type="submit" class="btn btn-deliver">Deliver</button>
                                    </form>

                                </div>

                                <% } else { %>

                                <span class="cancel-text">ORDER CANCELLED</span>

                                <% }%>

                                <div class="action-row" style="margin-top:9px;">

                                    <a href="<%=ctx%>/OrderTrackingServlet?order_id=<%=orderId%>"
                                       class="btn btn-track">
                                        Track
                                    </a>

                                    <form action="<%=ctx%>/DeleteOrderServlet"
                                          method="post"
                                          onsubmit="return confirm('Are you sure you want to delete this order?');">

                                        <input type="hidden" name="orderId" value="<%=orderId%>">

                                        <button type="submit" class="btn btn-delete">
                                            Delete
                                        </button>

                                    </form>

                                </div>

                            </td>

                        </tr>

                        <%
                            }

                            if (!found) {
                        %>

                        <tr>
                            <td colspan="6" class="empty">No Orders Found</td>
                        </tr>

                        <%
                            }

                        } catch (Exception e) {
                        %>

                        <tr>
                            <td colspan="6" class="empty">
                                Database Error: <%=e.getMessage()%>
                            </td>
                        </tr>

                        <%
                            }
                        %>

                    </table>

                </div>

            </div>

        </div>

    </body>
</html>
