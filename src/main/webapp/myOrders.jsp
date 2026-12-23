
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    ArrayList<HashMap<String, Object>> orders =
        (ArrayList<HashMap<String, Object>>) request.getAttribute("orders");

    if (orders == null) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    String msg = request.getParameter("msg");
%>

<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Orders | E-Comerce</title>

    <style>

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f4f7fc;
            color: #263449;
        }

        /* TOP HEADER - SAME AS MY CART */

        .top-header {
            background: #102b55;
            color: white;
            padding: 9px 6%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 8px;
            font-size: 12px;
        }

        /* STICKY NAVBAR - SAME AS MY CART */

        .navbar {
            background: white;
            padding: 15px 6%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            position: sticky;
            top: 0;
            z-index: 1000;
            box-shadow: 0 3px 15px rgba(0,0,0,.09);
        }

        .logo {
            font-size: 26px;
            font-weight: bold;
            color: #0756b5;
            white-space: nowrap;
        }

        .logo span {
            color: #ff9800;
        }

        .menu {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 22px;
        }

        .menu a {
            color: #263449;
            text-decoration: none;
            font-size: 13px;
            font-weight: bold;
            transition: .2s;
        }

        .menu a:hover {
            color: #0756b5;
        }

        .menu .active {
            color: #0756b5;
            border-bottom: 2px solid #0756b5;
            padding-bottom: 7px;
        }

        .logout-btn {
            background: #e53935;
            color: white !important;
            padding: 11px 17px;
            border-radius: 6px;
        }

        .logout-btn:hover {
            background: #c62828;
        }

        /* PAGE HEADER */

        .page-header {
            background: linear-gradient(120deg, #0756c9, #3998ff);
            color: white;
            padding: 45px 6%;
        }

        .page-header h1 {
            font-size: 34px;
            margin-bottom: 10px;
        }

        .page-header p {
            color: #e5efff;
            font-size: 15px;
        }

        /* MAIN CONTAINER */

        .container {
            width: 90%;
            max-width: 1350px;
            margin: 32px auto;
        }

        /* ORDER CARD */

        .orders-card {
            background: white;
            padding: 27px;
            border-radius: 14px;
            box-shadow: 0 4px 18px rgba(0,0,0,.05);
            border: 1px solid #edf0f5;
        }

        .card-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 24px;
        }

        .heading-left {
            display: flex;
            align-items: center;
            gap: 13px;
        }

        .heading-icon {
            width: 48px;
            height: 48px;
            background: #eaf3ff;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 25px;
        }

        .card-heading h2 {
            font-size: 24px;
            color: #172554;
        }

        .card-heading small {
            display: block;
            color: #8491a5;
            margin-top: 5px;
            font-size: 13px;
        }

        .order-count {
            background: #eaf3ff;
            color: #0756b5;
            padding: 10px 18px;
            border-radius: 22px;
            font-size: 13px;
            font-weight: bold;
        }

        /* MESSAGES */

        .success-msg {
            color: #16803c;
            font-weight: bold;
            background: #e8f8ed;
            padding: 13px;
            border-radius: 7px;
            margin-bottom: 18px;
            border: 1px solid #b7ebc7;
        }

        .error-msg {
            color: #d32f2f;
            font-weight: bold;
            background: #ffeaea;
            padding: 13px;
            border-radius: 7px;
            margin-bottom: 18px;
            border: 1px solid #ffcaca;
        }

        /* TABLE */

        .table-wrapper {
            width: 100%;
            overflow-x: auto;
            border: 1px solid #edf0f5;
            border-radius: 10px;
        }

        table {
            width: 100%;
            min-width: 750px;
            border-collapse: collapse;
        }

        th {
            background: #edf4ff;
            color: #344563;
            padding: 18px 12px;
            text-align: center;
            font-size: 15px;
            border-bottom: 2px solid #dce6f5;
        }

        td {
            padding: 19px 12px;
            text-align: center;
            border-bottom: 1px solid #edf0f5;
            font-size: 14px;
            color: #45546b;
        }

        tbody tr:hover {
            background: #f8fbff;
        }

        tbody tr:last-child td {
            border-bottom: none;
        }

        .order-id {
            color: #0756b5;
            font-weight: bold;
            font-size: 16px;
        }

        .amount {
            font-weight: bold;
            color: #172554;
            font-size: 15px;
        }

        /* STATUS */

        .status {
            display: inline-block;
            padding: 8px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .placed {
            background: #e3f2fd;
            color: #1565c0;
        }

        .confirmed {
            background: #e8f5e9;
            color: #2e7d32;
        }

        .delivered {
            background: #d1fae5;
            color: #047857;
        }

        .cancelled {
            background: #ffebee;
            color: #c62828;
        }

        .pending {
            background: #fff3e0;
            color: #e65100;
        }

        .default-status {
            background: #eeeeee;
            color: #555;
        }

        /* ACTION BUTTONS */

        .actions {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .view-btn {
            background: #2563eb;
            color: white;
            padding: 10px 18px;
            text-decoration: none;
            border-radius: 6px;
            display: inline-block;
            font-size: 13px;
            font-weight: bold;
            transition: .3s;
        }

        .view-btn:hover {
            background: #1746b0;
        }

        .cancel-btn {
            background: #fff1f2;
            color: #dc3545;
            padding: 9px 14px;
            border: 1px solid #fecdd3;
            border-radius: 6px;
            cursor: pointer;
            font-size: 12px;
            font-weight: bold;
            transition: .3s;
        }

        .cancel-btn:hover {
            background: #dc3545;
            color: white;
        }

        /* EMPTY ORDERS */

        .no-orders {
            text-align: center;
            padding: 45px 20px;
            color: #777;
        }

        .no-orders-icon {
            font-size: 48px;
            margin-bottom: 10px;
        }

        .no-orders strong {
            display: block;
            color: #172554;
            font-size: 18px;
            margin-bottom: 7px;
        }

        /* FOOTER */

        footer {
            background: #102b55;
            color: #cbd5e1;
            text-align: center;
            padding: 22px;
            margin-top: 40px;
            font-size: 13px;
        }

        footer p {
            margin: 7px;
        }

        /* RESPONSIVE */

        @media(max-width: 900px) {

            .container {
                width: 94%;
            }

        }

        @media(max-width: 650px) {

            .top-header {
                display: none;
            }

            .navbar {
                justify-content: center;
            }

            .menu {
                justify-content: center;
                gap: 14px;
            }

            .page-header h1 {
                font-size: 26px;
            }

            .orders-card {
                padding: 17px 12px;
            }

            .card-heading h2 {
                font-size: 20px;
            }

            .heading-icon {
                width: 40px;
                height: 40px;
                font-size: 21px;
            }

            .container {
                margin: 22px auto;
            }

        }

    </style>

</head>

<body>

<!-- TOP HEADER -->

<div class="top-header">

    <span>Welcome to E-Comerce Online Shopping</span>

    <span>
        📞 +91 6352414699 |
        ✉ support@ecomerce.com
    </span>

</div>

<!-- STICKY NAVBAR -->

<nav class="navbar">

    <div class="logo">
        🛒 E-<span>Comerce</span>
    </div>

    <div class="menu">

        <a href="<%=ctx%>/UserDashboardServlet">Home</a>

        <a href="<%=ctx%>/MyCartServlet">My Cart</a>

        <a href="<%=ctx%>/MyOrdersServlet" class="active">
            My Orders
        </a>

        <a href="<%=ctx%>/profile.jsp">Profile</a>

        <a href="<%=ctx%>/LogoutServlet" class="logout-btn">
            Logout
        </a>

    </div>

</nav>

<!-- PAGE HEADER -->

<div class="page-header">

    <h1>My Orders</h1>

    <p>Track your orders and manage your purchases.</p>

</div>

<!-- MAIN CONTENT -->

<div class="container">

    <div class="orders-card">

        <div class="card-heading">

            <div class="heading-left">

                <div class="heading-icon">📦</div>

                <div>
                    <h2>My Order History</h2>
                    <small>View and manage all your purchases</small>
                </div>

            </div>

            <span class="order-count">
                Total Orders: <%=orders.size()%>
            </span>

        </div>

        <% if ("Cancelled".equals(msg)) { %>

            <p class="success-msg">
                ✓ Order Cancelled Successfully!
            </p>

        <% } else if ("CannotCancel".equals(msg)) { %>

            <p class="error-msg">
                ✕ This Order Cannot Be Cancelled!
            </p>

        <% } %>

        <div class="table-wrapper">

            <table>

                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Order Date</th>
                        <th>Total Amount</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>

                <tbody>

                    <% if (orders.isEmpty()) { %>

                        <tr>
                            <td colspan="5" class="no-orders">

                                <div class="no-orders-icon">📦</div>

                                <strong>No Orders Found</strong>

                                Your orders will appear here.

                            </td>
                        </tr>

                    <% } else { %>

                        <% for (HashMap<String, Object> order : orders) {

                            int orderId = (Integer) order.get("orderId");

                            String status = String.valueOf(order.get("status"));

                            boolean canCancel =
                                !"Cancelled".equalsIgnoreCase(status) &&
                                !"Delivered".equalsIgnoreCase(status);

                            String statusClass = "default-status";

                            if ("PLACED".equalsIgnoreCase(status)) {
                                statusClass = "placed";
                            } else if ("Confirmed".equalsIgnoreCase(status)) {
                                statusClass = "confirmed";
                            } else if ("Delivered".equalsIgnoreCase(status)) {
                                statusClass = "delivered";
                            } else if ("Cancelled".equalsIgnoreCase(status)) {
                                statusClass = "cancelled";
                            } else if (status.toUpperCase().contains("PENDING")) {
                                statusClass = "pending";
                            }
                        %>

                        <tr>

                            <td class="order-id">
                                #<%=orderId%>
                            </td>

                            <td>
                                <%=order.get("orderDate")%>
                            </td>

                            <td class="amount">
                                ₹ <%=order.get("totalAmount")%>
                            </td>

                            <td>
                                <span class="status <%=statusClass%>">
                                    <%=status%>
                                </span>
                            </td>

                            <td>

                                <div class="actions">

                                    <a class="view-btn"
                                       href="<%=ctx%>/ViewOrderServlet?order_id=<%=orderId%>">
                                        View
                                    </a>

                                    <% if (canCancel) { %>

                                        <form action="<%=ctx%>/CancelOrderServlet"
                                              method="post"
                                              style="display:inline;"
                                              onsubmit="return confirm('Are you sure you want to Cancel this Order?');">

                                            <input type="hidden"
                                                   name="order_id"
                                                   value="<%=orderId%>">

                                            <button type="submit" class="cancel-btn">
                                                Cancel
                                            </button>

                                        </form>

                                    <% } %>

                                </div>

                            </td>

                        </tr>

                        <% } %>

                    <% } %>

                </tbody>

            </table>

        </div>

    </div>

</div>

<!-- FOOTER -->

<footer>

    <p>© 2026 E-comerce. All Rights Reserved.</p>

    <p>Contact: +91 6352414699 | support@ecomerce.com</p>

</footer>

</body>
</html>