
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {

        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    HashMap<String, Object> order =
        (HashMap<String, Object>) request.getAttribute("order");

    ArrayList<HashMap<String, Object>> items =
        (ArrayList<HashMap<String, Object>>) request.getAttribute("items");

    if (order == null || items == null) {
        response.sendRedirect(ctx + "/MyOrdersServlet");
        return;
    }

    int orderId = (Integer) order.get("orderId");
    String status = String.valueOf(order.get("status"));

    boolean canCancel =
        !"Cancelled".equalsIgnoreCase(status) &&
        !"Delivered".equalsIgnoreCase(status);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>View Order</title>

    <style>
        body {
            font-family: Arial;
            background: #f4f4f4;
            margin: 0;
        }

        .container {
            width: 500px;
            max-width: 90%;
            margin: 50px auto;
            background: white;
            padding: 20px;
            box-shadow: 0 0 10px #ccc;
            border-radius: 5px;
        }

        h2 {
            text-align: center;
        }

        p {
            font-size: 18px;
        }

        .track-btn {
            display: block;
            background: #28a745;
            color: white;
            padding: 10px;
            text-align: center;
            text-decoration: none;
            border-radius: 5px;
            margin-top: 15px;
            font-weight: bold;
        }

        .track-btn:hover {
            background: #1e7e34;
        }

        .back {
            display: block;
            text-align: center;
            margin-top: 15px;
            color: #2563eb;
        }

        .cancel-btn {
            display: block;
            width: 100%;
            background: red;
            color: white;
            padding: 10px;
            border: none;
            border-radius: 5px;
            margin-top: 15px;
            cursor: pointer;
        }

        .product {
            border-bottom: 1px solid #ddd;
            padding: 10px 0;
        }
    </style>
</head>

<body>

<div class="container">

    <h2>Order Details</h2>

    <p>
        <b>Order ID :</b>
        <%=order.get("orderId")%>
    </p>

    <% for (HashMap<String, Object> item : items) { %>

        <div class="product">

            <p>
                <b>Product Name :</b>
                <%=item.get("productName")%>
            </p>

            <p>
                <b>Price :</b>
                ₹ <%=item.get("price")%>
            </p>

            <p>
                <b>Quantity :</b>
                <%=item.get("quantity")%>
            </p>

            <p>
                <b>Subtotal :</b>
                ₹ <%=item.get("subtotal")%>
            </p>

        </div>

    <% } %>

    <p>
        <b>Total :</b>
        ₹ <%=order.get("totalAmount")%>
    </p>

    <p>
        <b>Status :</b>
        <%=order.get("status")%>
    </p>

    <p>
        <b>Order Date :</b>
        <%=order.get("orderDate")%>
    </p>

    <p>
        <b>Delivery Address :</b>
        <%=order.get("address")%>
    </p>

    <a href="<%=ctx%>/OrderTrackingServlet?order_id=<%=orderId%>"
       class="track-btn">
        📦 Track Order
    </a>

    <% if (canCancel) { %>

        <form action="<%=ctx%>/CancelOrderServlet"
              method="post"
              onsubmit="return confirm('Are you sure you want to cancel this order?');">

            <input type="hidden" name="order_id" value="<%=orderId%>">


        </form>

    <% } %>

    <a href="<%=ctx%>/MyOrdersServlet" class="back">
        Back to My Orders
    </a>

</div>

</body>
</html>
