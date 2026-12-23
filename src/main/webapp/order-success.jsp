
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Locale"%>

<%!
    public String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    Integer orderId = (Integer)request.getAttribute("orderId");

    BigDecimal totalAmount =
        (BigDecimal)request.getAttribute("totalAmount");

    String orderStatus = (String)request.getAttribute("orderStatus");
    String address = (String)request.getAttribute("address");

    Timestamp orderDate =
        (Timestamp)request.getAttribute("orderDate");

    if (orderId == null || totalAmount == null) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    String formattedDate = "";

    if (orderDate != null) {
        formattedDate = new SimpleDateFormat(
            "dd-MM-yyyy hh:mm a"
        ).format(orderDate);
    }
%>

<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Order Successful | Computer Shop</title>

    <style>

        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f1f5f9;
            margin: 0;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }

        .box {
            background: white;
            width: 100%;
            max-width: 480px;
            padding: 35px;
            border-radius: 14px;
            text-align: center;
            box-shadow: 0 8px 30px rgba(0,0,0,.09);
        }

        .success-icon {
            width: 75px;
            height: 75px;
            background: #d8f5e2;
            color: #159447;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 40px;
            margin: 0 auto 20px;
        }

        .success {
            color: #159447;
            font-size: 23px;
            font-weight: bold;
            margin-bottom: 10px;
        }

        .message {
            color: #777;
            font-size: 14px;
            margin-bottom: 25px;
        }

        .details {
            background: #f7f9fc;
            padding: 18px;
            border-radius: 9px;
            text-align: left;
        }

        .details div {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 11px 0;
            border-bottom: 1px solid #e4e9ef;
            font-size: 14px;
        }

        .details div:last-child {
            border-bottom: none;
        }

        .details strong {
            color: #263238;
        }

        .details span {
            text-align: right;
            color: #555;
            overflow-wrap: anywhere;
        }

        .amount {
            color: #159447 !important;
            font-weight: bold;
            font-size: 17px;
        }

        .buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 25px;
        }

        .btn {
            flex: 1;
            min-width: 140px;
            padding: 12px 15px;
            background: #0756b5;
            color: white;
            text-decoration: none;
            border-radius: 7px;
            font-size: 13px;
            font-weight: bold;
        }

        .btn:hover {
            background: #06438d;
        }

        .feedback-btn {
            background: #159447;
        }

        .feedback-btn:hover {
            background: #107436;
        }

        @media(max-width: 450px) {
            .box {
                padding: 22px;
            }

            .buttons {
                flex-direction: column;
            }
        }

    </style>

</head>

<body>

    <div class="box">

        <div class="success-icon">✓</div>

        <div class="success">
            🎉 Order Placed Successfully!
        </div>

        <p class="message">
            Thank you for shopping with Computer Shop.
            Your order has been placed successfully.
        </p>

        <div class="details">

            <div>
                <strong>Order ID:</strong>
                <span>#<%=orderId%></span>
            </div>

            <div>
                <strong>Total Amount:</strong>
                <span class="amount">
                    &#8377;<%=String.format(Locale.US, "%.2f",
                                             totalAmount.doubleValue())%>
                </span>
            </div>

            <div>
                <strong>Status:</strong>
                <span><%=esc(orderStatus)%></span>
            </div>

            <div>
                <strong>Address:</strong>
                <span><%=esc(address)%></span>
            </div>

            <div>
                <strong>Order Date:</strong>
                <span><%=esc(formattedDate)%></span>
            </div>

        </div>

        <div class="buttons">

            <a href="<%=ctx%>/UserDashboardServlet" class="btn">
                Continue Shopping
            </a>

            <a href="<%=ctx%>/feedback.jsp" class="btn feedback-btn">
                ⭐ Give Feedback
            </a>

        </div>

    </div>

</body>
</html>
