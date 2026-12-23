
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.sql.Date"%>
<%@page import="java.text.SimpleDateFormat"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    Integer orderId = (Integer) request.getAttribute("orderId");
    String customerName = (String) request.getAttribute("customerName");
    String email = (String) request.getAttribute("email");
    String address = (String) request.getAttribute("address");

    BigDecimal amount = (BigDecimal) request.getAttribute("amount");

    String paymentMethod = (String) request.getAttribute("paymentMethod");
    String paymentStatus = (String) request.getAttribute("paymentStatus");
    String upiId = (String) request.getAttribute("upiId");

    Date paymentDate = (Date) request.getAttribute("paymentDate");

    if (orderId == null) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    String safeName = customerName == null ? "" : customerName;
    String safeEmail = email == null ? "" : email;
    String safeAddress = address == null ? "" : address;
    String safeMethod = paymentMethod == null ? "" : paymentMethod;
    String safeStatus = paymentStatus == null ? "Pending" : paymentStatus;
    String safeUpi = upiId == null || upiId.trim().isEmpty()
            ? "N/A" : upiId;

    String dateText = paymentDate == null
            ? "Not Available"
            : new SimpleDateFormat("dd-MM-yyyy").format(paymentDate);

    String statusColor = "Completed".equalsIgnoreCase(safeStatus)
            ? "#198754"
            : ("Failed".equalsIgnoreCase(safeStatus)
                ? "#dc3545" : "#f39c12");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Payment Receipt</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            margin: 0;
            padding: 30px 15px;
        }

        .invoice {
            max-width: 700px;
            margin: 20px auto;
            background: white;
            padding: 35px;
            box-shadow: 0 0 12px rgba(0,0,0,0.12);
            border-radius: 8px;
        }

        .header {
            text-align: center;
            border-bottom: 2px dashed #ddd;
            padding-bottom: 20px;
        }

        .header h2 {
            color: #198754;
            margin-bottom: 8px;
        }

        .header p {
            color: #777;
        }

        .order-info {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            margin-top: 20px;
        }

        h3 {
            color: #333;
            margin-top: 25px;
        }

        .table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 12px;
        }

        .table td {
            padding: 12px 8px;
            border-bottom: 1px solid #eee;
            font-size: 14px;
            word-break: break-word;
        }

        .table td:first-child {
            color: #666;
            width: 40%;
        }

        .table td:last-child {
            font-weight: bold;
            color: #333;
        }

        .amount {
            color: #198754 !important;
            font-size: 20px !important;
        }

        .status {
            color: <%=statusColor%> !important;
        }

        .print {
            text-align: center;
            margin-top: 30px;
        }

        .btn {
            display: inline-block;
            padding: 11px 22px;
            background: #007bff;
            color: white;
            border: none;
            border-radius: 5px;
            text-decoration: none;
            cursor: pointer;
            margin: 5px;
        }

        .btn:hover {
            background: #0056b3;
        }

        .back-btn {
            background: #198754;
        }

        .back-btn:hover {
            background: #146c43;
        }

        @media print {
            body {
                background: white;
                padding: 0;
            }

            .invoice {
                box-shadow: none;
                margin: 0 auto;
            }

            .print {
                display: none;
            }
        }
    </style>
</head>

<body>

<div class="invoice">

    <div class="header">
        <h2>✓ Payment Receipt</h2>
        <p>Computer Shop - Order Payment Details</p>
    </div>

    <div class="order-info">
        <p><b>Order ID:</b> #<%=orderId%></p>
        <p><b>Payment Date:</b> <%=dateText%></p>
    </div>

    <h3>Customer Details</h3>

    <table class="table">
        <tr>
            <td>Name</td>
            <td><%=safeName%></td>
        </tr>

        <tr>
            <td>Email</td>
            <td><%=safeEmail%></td>
        </tr>

        <tr>
            <td>Address</td>
            <td><%=safeAddress%></td>
        </tr>
    </table>

    <h3>Payment Details</h3>

    <table class="table">

        <tr>
            <td>Payment ID</td>
            <td>#<%=request.getAttribute("paymentId")%></td>
        </tr>

        <tr>
            <td>Amount</td>
            <td class="amount">
                ₹<%=amount == null ? "0.00" : amount.toPlainString()%>
            </td>
        </tr>

        <tr>
            <td>Payment Mode</td>
            <td><%=safeMethod%></td>
        </tr>

        <tr>
            <td>UPI ID</td>
            <td><%=safeUpi%></td>
        </tr>

        <tr>
            <td>Payment Status</td>
            <td class="status"><%=safeStatus%></td>
        </tr>

    </table>

    <div class="print">

        <button onclick="window.print()" class="btn">
            Print Receipt
        </button>

        <a href="<%=ctx%>/MyOrdersServlet"
           class="btn">
            My Orders
        </a>

        <a href="<%=ctx%>/UserDashboardServlet"
           class="btn back-btn">
            Continue Shopping
        </a>

    </div>

</div>

</body>
</html>
