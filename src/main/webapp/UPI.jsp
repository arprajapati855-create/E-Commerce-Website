
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="com.ecomerce.config.DBConnection"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    String orderParam = request.getParameter("order_id");

    if (orderParam == null || !orderParam.matches("\\d+")) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    int orderId = Integer.parseInt(orderParam);
    int userId = Integer.parseInt(session.getAttribute("userId").toString());

    double amount = 0;
    boolean validOrder = false;
    String orderStatus = "";

    String sql = "SELECT Total_amount, status FROM orders WHERE order_id=? AND user_id=?";

    try (Connection con = DBConnection.getConnection()) {

        if (con == null) {
            throw new ServletException("Database connection failed");
        }

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    amount = rs.getDouble("Total_amount");
                    orderStatus = rs.getString("status");
                    validOrder = true;
                }
            }
        }

    } catch (Exception e) {
        throw new ServletException("Unable to load order", e);
    }

    if (!validOrder) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    if (!"PENDING_PAYMENT".equalsIgnoreCase(orderStatus)) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    String upiId = "6352414699-2@ybl";

    String upiLink = "upi://pay?pa=" + upiId
                   + "&pn=Ecomerce"
                   + "&am=" + String.format(java.util.Locale.US, "%.2f", amount)
                   + "&cu=INR"
                   + "&tn=Order%20" + orderId;

    String qrUrl = "https://quickchart.io/qr?size=250&text="
                 + java.net.URLEncoder.encode(upiLink, "UTF-8");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>UPI Payment | E-comerce</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 20px;
            font-family: Arial, sans-serif;
            background: #f0f4fa;
        }

        .payment-box {
            max-width: 480px;
            margin: 35px auto;
            padding: 30px;
            background: white;
            border-radius: 15px;
            text-align: center;
            box-shadow: 0 5px 25px rgba(0,0,0,.10);
        }

        h2 {
            color: #0756b5;
            margin-top: 0;
        }

        .amount {
            font-size: 30px;
            color: #159447;
            font-weight: bold;
            margin: 20px 0;
        }

        .qr {
            width: 220px;
            max-width: 100%;
            height: auto;
            border: 1px solid #ddd;
            padding: 8px;
            border-radius: 10px;
        }

        .upi-id {
            background: #f1f5ff;
            padding: 13px;
            border-radius: 8px;
            margin: 15px 0;
            font-weight: bold;
            word-break: break-all;
        }

        .copy-btn {
            background: #0756b5;
            color: white;
            padding: 9px 18px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
        }

        .paid-btn {
            display: block;
            width: 100%;
            padding: 13px;
            margin-top: 18px;
            background: #ff9800;
            color: white;
            border: none;
            border-radius: 7px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
        }

        .paid-btn:hover {
            background: #e68900;
        }

        .note {
            font-size: 13px;
            color: #777;
            line-height: 1.6;
            margin-top: 20px;
        }

        .back {
            display: inline-block;
            margin-top: 18px;
            color: #0756b5;
            text-decoration: none;
        }
    </style>
</head>

<body>

<div class="payment-box">

    <h2>UPI Payment</h2>

    <p>Order ID: <strong>#<%=orderId%></strong></p>

    <div class="amount">
        &#8377;<%=String.format(java.util.Locale.US, "%.2f", amount)%>
    </div>

    <p>Scan QR Code using any UPI App</p>

    <img src="<%=qrUrl%>" class="qr" alt="UPI QR Code">

    <div class="upi-id">
        UPI ID: <%=upiId%>
    </div>

    <button type="button" class="copy-btn" onclick="copyUPI()">
        Copy UPI ID
    </button>

    <form action="<%=ctx%>/UPIPaidServlet" method="post">

        <input type="hidden" name="order_id" value="<%=orderId%>">

        <button type="submit" class="paid-btn">
            I Have Paid
        </button>

    </form>

    <p class="note">
        Please complete payment using your UPI App.
        After payment, click I Have Paid.
        Your payment will remain Pending Verification until Admin verifies it.
    </p>

    <a href="<%=ctx%>/UserDashboardServlet" class="back">
        ← Back to Dashboard
    </a>

</div>

<script>
function copyUPI() {
    navigator.clipboard.writeText("<%=upiId%>")
        .then(function() {
            alert("UPI ID Copied Successfully!");
        })
        .catch(function() {
            alert("Unable to copy UPI ID.");
        });
}
</script>

</body>
</html>
