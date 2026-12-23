
<%@page import="java.sql.*"%>
<%@page import="com.ecomerce.config.DBConnection"%>

<%
    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Order Management | Admin Panel</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f1f3f7;
        }

        .header {
            background: white;
            padding: 25px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 8px #ddd;
        }

        .header h2 {
            font-size: 28px;
            color: #222;
        }

        .logout {
            background: #dc3545;
            color: white;
            padding: 13px 25px;
            text-decoration: none;
            border-radius: 6px;
            font-weight: bold;
        }

        .container {
            padding: 25px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin-bottom: 35px;
        }

        .stat-card {
            padding: 35px 15px;
            text-align: center;
            border-radius: 12px;
            color: white;
        }

        .stat-card h2 {
            font-size: 28px;
            margin-bottom: 10px;
        }

        .blue { background: #2196f3; }
        .green { background: #28a745; }
        .yellow { background: #ffc107; color: black; }
        .red { background: #dc3545; }

        .table-box {
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 3px 10px #ddd;
        }

        .table-box h2 {
            margin-bottom: 25px;
            font-size: 24px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 17px 12px;
            text-align: center;
            border: 1px solid #eee;
        }

        th {
            background: #f8f9fa;
            font-size: 17px;
        }

        tr:hover {
            background: #f8faff;
        }

        .amount {
            color: #28a745;
            font-weight: bold;
        }

        .status {
            padding: 9px 16px;
            border-radius: 25px;
            color: white;
            font-size: 13px;
            font-weight: bold;
            display: inline-block;
        }

        .placed { background: #17a2b8; }
        .shipped { background: #ffc107; color: black; }
        .delivered { background: #28a745; }
        .cancelled { background: #dc3545; }

        .action-btn {
            border: none;
            padding: 10px 14px;
            border-radius: 6px;
            color: white;
            cursor: pointer;
            font-weight: bold;
            margin: 3px;
            text-decoration: none;
            display: inline-block;
            font-size: 13px;
        }

        .place-btn { background: #f0a000; }
        .ship-btn { background: #4285f4; }
        .deliver-btn { background: #16a34a; }
        .track-btn { background: #8b5cf6; }
        .delete-btn { background: #dc3545; }

        form {
            display: inline-block;
        }

        .back {
            display: inline-block;
            margin-top: 25px;
            text-decoration: none;
            color: #286cf0;
            font-weight: bold;
        }

        @media(max-width: 900px) {
            .stats {
                grid-template-columns: repeat(2, 1fr);
            }

            .table-box {
                overflow-x: auto;
            }

            table {
                min-width: 900px;
            }
        }
    </style>
</head>

<body>

<div class="header">
    <h2>Order Management</h2>
    <a href="logout.jsp" class="logout">Logout</a>
</div>

<div class="container">

    <%
        int total = 0;
        int delivered = 0;
        int pending = 0;
        int cancelled = 0;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                 "SELECT COUNT(*) AS total, " +
                 "SUM(CASE WHEN LOWER(status)='delivered' THEN 1 ELSE 0 END) AS delivered, " +
                 "SUM(CASE WHEN LOWER(status) IN ('placed','shipped','pending') THEN 1 ELSE 0 END) AS pending, " +
                 "SUM(CASE WHEN LOWER(status)='cancelled' THEN 1 ELSE 0 END) AS cancelled " +
                 "FROM orders");
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getInt("total");
                delivered = rs.getInt("delivered");
                pending = rs.getInt("pending");
                cancelled = rs.getInt("cancelled");
            }
        } catch(Exception e) {
            out.println("Statistics Error: " + e.getMessage());
        }
    %>

    <div class="stats">

        <div class="stat-card blue">
            <h2><%=total%></h2>
            Total Orders
        </div>

        <div class="stat-card green">
            <h2><%=delivered%></h2>
            Delivered
        </div>

        <div class="stat-card yellow">
            <h2><%=pending%></h2>
            Active / Pending
        </div>

        <div class="stat-card red">
            <h2><%=cancelled%></h2>
            Cancelled
        </div>

    </div>

    <div class="table-box">

        <h2>Recent Transactions</h2>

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
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement ps = con.prepareStatement(
                         "SELECT o.order_id, u.name, o.Total_amount, " +
                         "o.Order_date, o.status " +
                         "FROM orders o " +
                         "LEFT JOIN users u ON o.user_id = u.user_id " +
                         "ORDER BY o.order_id DESC");
                     ResultSet rs = ps.executeQuery()) {

                    while(rs.next()) {

                        int id = rs.getInt("order_id");
                        String customer = rs.getString("name");
                        double amount = rs.getDouble("Total_amount");
                        String date = rs.getString("Order_date");
                        String status = rs.getString("status");

                        if(customer == null) customer = "Unknown";
                        if(status == null) status = "Pending";

                        String statusClass = status.equalsIgnoreCase("Delivered")
                            ? "delivered"
                            : status.equalsIgnoreCase("Shipped")
                            ? "shipped"
                            : status.equalsIgnoreCase("Cancelled")
                            ? "cancelled" : "placed";
            %>

            <tr>

                <td>#<%=id%></td>

                <td><b><%=customer%></b></td>

                <td class="amount">
                    ?<%=String.format("%.2f", amount)%>
                </td>

                <td><%=date%></td>

                <td>
                    <span class="status <%=statusClass%>">
                        <%=status.toUpperCase()%>
                    </span>
                </td>

                <td>

                    <% if(!status.equalsIgnoreCase("Cancelled")) { %>

                    <form action="UpdateOrderStatusServlet" method="post">
                        <input type="hidden" name="orderId" value="<%=id%>">
                        <input type="hidden" name="status" value="Placed">
                        <button class="action-btn place-btn">Placed</button>
                    </form>

                    <form action="UpdateOrderStatusServlet" method="post">
                        <input type="hidden" name="orderId" value="<%=id%>">
                        <input type="hidden" name="status" value="Shipped">
                        <button class="action-btn ship-btn">Ship</button>
                    </form>

                    <form action="UpdateOrderStatusServlet" method="post">
                        <input type="hidden" name="orderId" value="<%=id%>">
                        <input type="hidden" name="status" value="Delivered">
                        <button class="action-btn deliver-btn">Deliver</button>
                    </form>

                    <% } else { %>

                        <b style="color:red;">ORDER CANCELLED</b>

                    <% } %>

                    <br>

                    <a class="action-btn track-btn"
                       href="orderDetails.jsp?id=<%=id%>">
                       Track
                    </a>

                    <form action="DeleteOrderServlet" method="post"
                          onsubmit="return confirm('Delete this order?');">

                        <input type="hidden" name="orderId" value="<%=id%>">

                        <button class="action-btn delete-btn">
                            Delete
                        </button>

                    </form>

                </td>

            </tr>

            <%
                    }

                } catch(Exception e) {
            %>

            <tr>
                <td colspan="6">
                    Database Error: <%=e.getMessage()%>
                </td>
            </tr>

            <% } %>

        </table>

        <a href="adminDashboard.jsp" class="back">
            ? Back to Dashboard
        </a>

    </div>

</div>

</body>
</html>
