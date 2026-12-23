
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    List<Map<String, Object>> cartItems =
        (List<Map<String, Object>>) request.getAttribute("cartItems");

    Double totalAmount = (Double) request.getAttribute("totalAmount");

    if (totalAmount == null) {
        totalAmount = 0.0;
    }

    String msg = request.getParameter("msg");
    String stock = request.getParameter("stock");
%>

<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Cart | E-Comerce</title>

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

        /* TOP HEADER */

        .top-header {
            background: #102b55;
            color: white;
            padding: 9px 6%;
            display: flex;
            justify-content: space-between;
            font-size: 12px;
        }

        /* STICKY NAVBAR */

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

        /* PAGE CONTAINER */

        .main-container {
            max-width: 1250px;
            margin: 35px auto;
            padding: 0 20px;
        }

        .page-header {
            margin-bottom: 25px;
        }

        .page-title {
            font-size: 29px;
            color: #142d50;
            margin-bottom: 8px;
        }

        .subtitle {
            color: #8491a5;
            font-size: 14px;
        }

        /* CART LAYOUT */

        .cart-layout {
            display: grid;
            grid-template-columns: minmax(0, 1fr) 340px;
            gap: 25px;
            align-items: start;
        }

        /* CART BOX */

        .cart-box {
            background: white;
            border-radius: 13px;
            padding: 23px;
            box-shadow: 0 4px 18px rgba(0,0,0,.05);
            border: 1px solid #edf0f5;
            min-width: 0;
        }

        .cart-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            padding-bottom: 17px;
            border-bottom: 1px solid #edf0f5;
            font-size: 19px;
            font-weight: bold;
            color: #172554;
        }

        .item-count {
            background: #eaf3ff;
            color: #0756b5;
            padding: 7px 12px;
            border-radius: 20px;
            font-size: 12px;
        }

        /* PRODUCT SCROLL AREA */

        .cart-items-scroll {
            max-height: 570px;
            overflow-y: auto;
            overflow-x: hidden;
            padding-right: 8px;
        }

        .cart-items-scroll::-webkit-scrollbar {
            width: 7px;
        }

        .cart-items-scroll::-webkit-scrollbar-track {
            background: #f1f5f9;
            border-radius: 10px;
        }

        .cart-items-scroll::-webkit-scrollbar-thumb {
            background: #b8c9df;
            border-radius: 10px;
        }

        .cart-items-scroll::-webkit-scrollbar-thumb:hover {
            background: #0756b5;
        }

        /* CART ITEM */

        .cart-item {
            display: flex;
            gap: 20px;
            padding: 23px 5px;
            border-bottom: 1px solid #edf0f5;
        }

        .product-image {
            width: 135px;
            height: 135px;
            flex-shrink: 0;
            background: #f8fafc;
            border: 1px solid #e8edf4;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
        }

        .product-image img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            padding: 10px;
        }

        .details {
            flex: 1;
            min-width: 0;
        }

        .product-name {
            font-size: 18px;
            font-weight: bold;
            color: #172554;
            margin-bottom: 12px;
            overflow-wrap: anywhere;
        }

        .price {
            color: #64748b;
            font-size: 14px;
        }

        .price strong {
            color: #159447;
            font-size: 18px;
        }

        .subtotal {
            margin-top: 12px;
            font-size: 14px;
            color: #64748b;
        }

        .subtotal strong {
            color: #172554;
            font-size: 16px;
        }

        /* QUANTITY */

        .qty-area {
            display: flex;
            align-items: center;
            gap: 9px;
            margin-top: 15px;
            flex-wrap: wrap;
        }

        .qty-label {
            font-size: 13px;
            font-weight: bold;
            color: #475569;
        }

        .qty-btn {
            width: 32px;
            height: 32px;
            display: inline-flex;
            justify-content: center;
            align-items: center;
            background: #eaf3ff;
            border: 1px solid #bfdbfe;
            color: #0756b5;
            text-decoration: none;
            font-size: 20px;
            font-weight: bold;
            border-radius: 6px;
            transition: .2s;
        }

        .qty-btn:hover {
            background: #0756b5;
            color: white;
        }

        .qty-input {
            width: 42px;
            height: 32px;
            text-align: center;
            border: 1px solid #dbe3ed;
            border-radius: 6px;
            font-weight: bold;
            color: #172554;
            background: #fff;
        }

        /* ACTION BUTTONS */

        .actions {
            display: flex;
            gap: 10px;
            margin-top: 15px;
            flex-wrap: wrap;
        }

        .delete-btn {
            display: inline-block;
            padding: 10px 15px;
            background: #fff1f2;
            color: #dc3545;
            border: 1px solid #fecdd3;
            border-radius: 6px;
            text-decoration: none;
            font-weight: bold;
            font-size: 12px;
            cursor: pointer;
            transition: .2s;
        }

        .delete-btn:hover {
            background: #dc3545;
            color: white;
        }

        .buy-btn {
            padding: 10px 18px;
            background: #ff9800;
            color: white;
            border: none;
            border-radius: 6px;
            font-weight: bold;
            font-size: 12px;
            cursor: pointer;
            transition: .2s;
        }

        .buy-btn:hover {
            background: #e68900;
        }

        /* CONTINUE SHOPPING */

        .continue {
            display: inline-block;
            color: #0756b5;
            text-decoration: none;
            margin-top: 20px;
            font-size: 13px;
            font-weight: bold;
        }

        .continue:hover {
            text-decoration: underline;
        }

        /* ORDER SUMMARY */

        .summary {
            background: white;
            border-radius: 13px;
            padding: 24px;
            box-shadow: 0 4px 18px rgba(0,0,0,.05);
            border: 1px solid #edf0f5;
            position: sticky;
            top: 95px;
        }

        .summary h3 {
            font-size: 20px;
            color: #172554;
            padding-bottom: 17px;
            border-bottom: 1px solid #edf0f5;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            margin: 19px 0;
            color: #64748b;
            font-size: 14px;
        }

        .summary-row strong {
            color: #263449;
        }

        .summary-total {
            display: flex;
            justify-content: space-between;
            gap: 10px;
            border-top: 1px solid #edf0f5;
            padding-top: 20px;
            margin-top: 20px;
            font-size: 19px;
            font-weight: bold;
            color: #172554;
        }

        .summary-total span:last-child {
            color: #159447;
        }

        .continue-btn {
            display: block;
            text-align: center;
            background: #0756b5;
            color: white;
            text-decoration: none;
            padding: 14px;
            border-radius: 7px;
            margin-top: 25px;
            font-weight: bold;
            font-size: 14px;
            transition: .2s;
        }

        .continue-btn:hover {
            background: #06428b;
            transform: translateY(-2px);
        }

        .secure {
            text-align: center;
            color: #159447;
            font-size: 12px;
            margin-top: 18px;
        }

        /* EMPTY CART */

        .empty {
            background: white;
            padding: 65px 20px;
            text-align: center;
            border-radius: 13px;
            box-shadow: 0 4px 18px rgba(0,0,0,.05);
        }

        .empty-icon {
            font-size: 70px;
            margin-bottom: 15px;
        }

        .empty h2 {
            color: #172554;
            margin-bottom: 10px;
        }

        .empty p {
            color: #64748b;
            font-size: 14px;
        }

        .shop-btn {
            display: inline-block;
            background: #0756b5;
            color: white;
            padding: 13px 25px;
            border-radius: 7px;
            text-decoration: none;
            margin-top: 22px;
            font-weight: bold;
            font-size: 13px;
        }

        .shop-btn:hover {
            background: #06428b;
        }

        /* FOOTER */

        footer {
            background: #102b55;
            color: #cbd5e1;
            text-align: center;
            padding: 22px;
            margin-top: 45px;
            font-size: 13px;
        }

        /* RESPONSIVE */

        @media(max-width: 900px) {

            .cart-layout {
                grid-template-columns: 1fr;
            }

            .summary {
                position: static;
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

            .page-title {
                font-size: 24px;
            }

            .cart-items-scroll {
                max-height: 500px;
            }

        }

        @media(max-width: 500px) {

            .cart-item {
                gap: 12px;
                flex-wrap: wrap;
            }

            .product-image {
                width: 100px;
                height: 100px;
            }

            .product-name {
                font-size: 16px;
            }

            .cart-box {
                padding: 14px;
            }

            .summary {
                padding: 18px;
            }

            .main-container {
                padding: 0 12px;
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

        <a href="<%=ctx%>/MyCartServlet" class="active">
            🛒 My Cart
        </a>

        <a href="<%=ctx%>/MyOrdersServlet">My Orders</a>

        <a href="<%=ctx%>/profile.jsp">Profile</a>

        <a href="<%=ctx%>/LogoutServlet" class="logout-btn">
            Logout
        </a>

    </div>

</nav>

<!-- MAIN CONTENT -->

<div class="main-container">

    <div class="page-header">

        <h1 class="page-title">
            My Shopping Cart 🛒
        </h1>

        <p class="subtitle">
            Review your products before placing your order.
        </p>

    </div>

    <% if ("limit".equals(msg) && stock != null) { %>

        <script>
            alert('Only <%=stock%> items available');
        </script>

    <% } %>

    <% if (cartItems == null || cartItems.isEmpty()) { %>

        <!-- EMPTY CART -->

        <div class="empty">

            <div class="empty-icon">🛍️</div>

            <h2>Your Cart is Empty!</h2>

            <p>
                You haven't added any products to your cart yet.
            </p>

            <a href="<%=ctx%>/UserDashboardServlet" class="shop-btn">
                Continue Shopping
            </a>

        </div>

    <% } else { %>

        <div class="cart-layout">

            <!-- CART PRODUCTS -->

            <div class="cart-box">

                <div class="cart-heading">

                    <span>Shopping Items</span>

                    <span class="item-count">
                        <%=cartItems.size()%> Items
                    </span>

                </div>

                <!-- SCROLLABLE PRODUCT LIST -->

                <div class="cart-items-scroll">

                    <% for (Map<String, Object> item : cartItems) {

                        int cartId = ((Number)item.get("cartId")).intValue();

                        int quantity = ((Number)item.get("quantity")).intValue();

                        double price = ((Number)item.get("price")).doubleValue();

                        double subtotal = ((Number)item.get("subtotal")).doubleValue();

                        String productName = (String)item.get("productName");

                        String image = (String)item.get("image");
                    %>

                    <div class="cart-item">

                        <div class="product-image">

                            <img
                                src="<%=ctx%>/images/<%=image == null ? "" : image%>"
                                alt="Product"
                                onerror="this.src='<%=ctx%>/images/default.jpg'">

                        </div>

                        <div class="details">

                            <div class="product-name">
                                <%=productName == null ? "Product" : productName%>
                            </div>

                            <div class="price">

                                Price:

                                <strong>
                                    ₹<%=String.format(Locale.US, "%.2f", price)%>
                                </strong>

                            </div>

                            <div class="qty-area">

                                <span class="qty-label">
                                    Quantity:
                                </span>

                                <a
                                    href="<%=ctx%>/CartActionServlet?action=minus&cartId=<%=cartId%>"
                                    class="qty-btn">−</a>

                                <input
                                    type="text"
                                    value="<%=quantity%>"
                                    class="qty-input"
                                    readonly>

                                <a
                                    href="<%=ctx%>/CartActionServlet?action=plus&cartId=<%=cartId%>"
                                    class="qty-btn">+</a>

                            </div>

                            <div class="subtotal">

                                Subtotal:

                                <strong>
                                    ₹<%=String.format(Locale.US, "%.2f", subtotal)%>
                                </strong>

                            </div>

                            <div class="actions">

                                <a
                                    href="<%=ctx%>/CartActionServlet?action=remove&cartId=<%=cartId%>"
                                    class="delete-btn"
                                    onclick="return confirm('Are you sure you want to delete this item?')">

                                    🗑 Delete

                                </a>

                                <form
                                    action="<%=ctx%>/BuyNowServlet"
                                    method="post"
                                    style="display:inline">

                                    <input
                                        type="hidden"
                                        name="cart_id"
                                        value="<%=cartId%>">

                                    <button type="submit" class="buy-btn">
                                        Buy Now
                                    </button>

                                </form>

                            </div>

                        </div>

                    </div>

                    <% } %>

                </div>

                <a href="<%=ctx%>/UserDashboardServlet" class="continue">
                    ← Continue Shopping
                </a>

            </div>

            <!-- ORDER SUMMARY -->

            <div class="summary">

                <h3>Order Summary</h3>

                <div class="summary-row">

                    <span>Total Items</span>

                    <strong>
                        <%=cartItems.size()%>
                    </strong>

                </div>

                <div class="summary-row">

                    <span>Subtotal</span>

                    <strong>
                        ₹<%=String.format(Locale.US, "%.2f", totalAmount)%>
                    </strong>

                </div>

                <div class="summary-row">

                    <span>Delivery Charges</span>

                    <strong style="color:#159447;">
                        Free
                    </strong>

                </div>

                <div class="summary-total">

                    <span>Total Amount</span>

                    <span>
                        ₹<%=String.format(Locale.US, "%.2f", totalAmount)%>
                    </span>

                </div>

                <a href="<%=ctx%>/UserDashboardServlet" class="continue-btn">
                    Continue Shopping
                </a>

                <div class="secure">
                    🔒 Safe and Secure Shopping
                </div>

            </div>

        </div>

    <% } %>

</div>

<!-- FOOTER -->

<footer>

    © 2026 E-Comerce | All Rights Reserved.

    <br><br>

    Contact: +91 6352414699 |
    support@ecomerce.com

</footer>

</body>
</html>
