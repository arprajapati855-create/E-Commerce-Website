
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    Integer userType = (Integer) session.getAttribute("userType");

    // Dashboard URL according to User Type
    String dashboardUrl;

    if (Integer.valueOf(0).equals(userType)) {
        dashboardUrl = ctx + "/adminDashboard.jsp";
    } else {
        dashboardUrl = ctx + "/UserDashboardServlet";
    }

    Integer orderId = (Integer) request.getAttribute("orderId");
    Double totalAmount = (Double) request.getAttribute("totalAmount");
    String status = (String) request.getAttribute("orderStatus");
    Object orderDate = request.getAttribute("orderDate");

    if (orderId == null) {
        response.sendRedirect(dashboardUrl);
        return;
    }

    if (status == null) {
        status = "";
    }

    String currentStatus = status.trim().toUpperCase();

    boolean placed = currentStatus.equals("PLACED")
                  || currentStatus.equals("CONFIRMED")
                  || currentStatus.equals("SHIPPED")
                  || currentStatus.equals("DELIVERED");

    boolean shipped = currentStatus.equals("SHIPPED")
                   || currentStatus.equals("DELIVERED");

    boolean delivered = currentStatus.equals("DELIVERED");
    boolean cancelled = currentStatus.equals("CANCELLED");

    NumberFormat currency =
        NumberFormat.getNumberInstance(new Locale("en", "IN"));

    currency.setMinimumFractionDigits(2);
    currency.setMaximumFractionDigits(2);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Order Tracking</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f5f5f5;
            margin: 0;
        }

        .container {
            width: 600px;
            max-width: 94%;
            margin: 50px auto;
            background: white;
            padding: 25px;
            border-radius: 8px;
            box-shadow: 0 0 10px #ccc;
        }

        h2 {
            text-align: center;
            margin-bottom: 20px;
            color: #333;
        }

        .info {
            background: #f1f1f1;
            padding: 15px;
            border-radius: 6px;
            line-height: 1.5;
        }

        .info p {
            margin: 8px 0;
        }

        .track {
            display: flex;
            justify-content: space-between;
            margin: 45px 0 35px;
            position: relative;
        }

        .track::before {
            content: '';
            position: absolute;
            top: 20px;
            left: 0;
            width: 100%;
            height: 4px;
            background: #ddd;
            z-index: 0;
        }

        .step {
            text-align: center;
            position: relative;
            z-index: 1;
            width: 33.33%;
        }

        .circle {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: #ddd;
            line-height: 40px;
            color: white;
            margin: auto;
            font-weight: bold;
        }

        .active {
            background: #28a745;
        }

        .label {
            margin-top: 10px;
            font-size: 14px;
            font-weight: bold;
            color: #555;
        }

        .status-box {
            text-align: center;
            padding: 12px;
            margin-top: 20px;
            background: #e8f5e9;
            color: #218838;
            border-radius: 6px;
            font-weight: bold;
        }

        .cancelled-box {
            background: #f8d7da;
            color: #721c24;
        }

        .back-btn {
            display: block;
            width: fit-content;
            margin: 25px auto 0;
            padding: 11px 22px;
            background: #2575fc;
            color: white;
            text-decoration: none;
            border-radius: 6px;
        }

        .back-btn:hover {
            background: #6a11cb;
        }

        @media(max-width: 480px) {
            .container {
                padding: 18px;
            }

            .label {
                font-size: 11px;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <h2>Order Tracking</h2>

    <div class="info">

        <p>
            <b>Order ID:</b> #<%=orderId%>
        </p>

        <p>
            <b>Total:</b>
            &#8377;<%=currency.format(totalAmount == null ? 0 : totalAmount)%>
        </p>

        <p>
            <b>Order Date:</b>
            <%=orderDate == null ? "-" : orderDate%>
        </p>

        <p>
            <b>Status:</b>
            <%=status.isEmpty() ? "Unknown" : status%>
        </p>

    </div>

    <% if (!cancelled) { %>

        <div class="track">

            <div class="step">
                <div class="circle <%=placed ? "active" : ""%>">1</div>
                <div class="label">Order Placed</div>
            </div>

            <div class="step">
                <div class="circle <%=shipped ? "active" : ""%>">2</div>
                <div class="label">Shipped</div>
            </div>

            <div class="step">
                <div class="circle <%=delivered ? "active" : ""%>">3</div>
                <div class="label">Delivered</div>
            </div>

        </div>

        <div class="status-box">

            <% if (delivered) { %>

                Your Order Has Been Delivered Successfully!

            <% } else if (shipped) { %>

                Your Order Has Been Shipped!

            <% } else if (placed) { %>

                Your Order Has Been Placed!

            <% } else if (currentStatus.equals("PENDING_PAYMENT")) { %>

                Your Payment Is Pending!

            <% } else { %>

                Your Order Is Being Processed.

            <% } %>

        </div>

    <% } else { %>

        <div class="status-box cancelled-box">
            This Order Has Been Cancelled.
        </div>

    <% } %>

    <!-- Dashboard Button According to User Type -->
    <a href="<%=dashboardUrl%>" class="back-btn">
        Back to Dashboard
    </a>

</div>

</body>
</html>
