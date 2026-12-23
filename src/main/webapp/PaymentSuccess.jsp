
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.math.RoundingMode"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    Integer orderId =
        (Integer) request.getAttribute("orderId");

    BigDecimal amount =
        (BigDecimal) request.getAttribute("amount");

    String paymentStatus =
        (String) request.getAttribute("paymentStatus");

    if (orderId == null || amount == null) {
        response.sendRedirect(ctx + "/UserDashboardServlet");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Payment Successful</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #141e30, #243b55);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
            padding: 15px;
        }

        .box {
            background: white;
            padding: 45px;
            border-radius: 15px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.3);
            text-align: center;
            width: 450px;
            max-width: 95%;
            animation: zoom 0.5s ease;
        }

        @keyframes zoom {
            0% {
                transform: scale(0.5);
                opacity: 0;
            }
            100% {
                transform: scale(1);
                opacity: 1;
            }
        }

        .tick {
            font-size: 80px;
            color: #28a745;
        }

        h1 {
            margin: 10px 0;
            color: #333;
        }

        .info {
            background: #f1f3f6;
            padding: 15px;
            border-radius: 10px;
            margin-top: 20px;
        }

        .info p {
            margin: 12px 0;
            color: #333;
        }

        .status {
            color: #d97706;
            font-weight: bold;
        }

        .btn {
            display: inline-block;
            margin-top: 15px;
            padding: 12px 20px;
            background: #0072ff;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            font-weight: bold;
        }

        .btn:hover {
            background: #004ecb;
        }

        .receipt-btn {
            background: #28a745;
        }

        .receipt-btn:hover {
            background: #1e7e34;
        }

        .note {
            font-size: 13px;
            color: #777;
            margin-top: 18px;
            line-height: 1.5;
        }
    </style>
</head>

<body>

<div class="box">

    <div class="tick">✔</div>

    <h1>Payment Submitted Successfully!</h1>

    <p>Your UPI payment details have been submitted.</p>

    <div class="info">

        <p>
            <b>Order ID:</b>
            <%= orderId %>
        </p>

        <p>
            <b>Total Amount:</b>
            ₹<%= amount.setScale(2, RoundingMode.HALF_UP) %>
        </p>

        <p>
            <b>Payment Status:</b>
            <span class="status">
                <%= paymentStatus %>
            </span>
        </p>

    </div>

    <p class="note">
        Your payment is waiting for Admin verification.
        Final payment confirmation will be updated after verification.
    </p>

    <a href="<%=ctx%>/OrderSuccessServlet?order_id=<%=orderId%>"
       class="btn">
        Next
    </a>

    <a href="<%=ctx%>/PaymentReceiptServlet?order_id=<%=orderId%>"
       class="btn receipt-btn">
        Payment Receipt
    </a>

</div>

</body>
</html>
