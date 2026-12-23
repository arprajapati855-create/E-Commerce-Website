
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.net.URLEncoder"%>

<%
    HashMap<String, Object> product =
        (HashMap<String, Object>) request.getAttribute("product");

    ArrayList<String> images =
        (ArrayList<String>) request.getAttribute("images");

    if (product == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    int productId = (Integer) product.get("productId");
    String productName = (String) product.get("productName");
    BigDecimal price = (BigDecimal) product.get("price");
    int stock = (Integer) product.get("quantity");
    String description = (String) product.get("description");

    if (price == null) price = BigDecimal.ZERO;
    if (description == null) description = "";

    if (images == null || images.isEmpty()) {
        images = new ArrayList<>();
        images.add("default.jpg");
    }

    String mainImage = images.get(0);
    String contextPath = request.getContextPath();

    Integer userType = (Integer) session.getAttribute("userType");
    boolean loggedIn = session.getAttribute("userId") != null
                       && Integer.valueOf(1).equals(userType);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= productName %> | E-Comerce Online Shopping</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #f5f6fa;
            color: #252b3b;
        }

        /* NAVBAR */

        .navbar {
            background: #ffffff;
            padding: 17px 5%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 12px rgba(0,0,0,.07);
            position: sticky;
            top: 0;
            z-index: 10;
        }

        .logo {
            font-size: 25px;
            font-weight: 800;
            color: #2563eb;
            letter-spacing: -.5px;
        }

        .logo span {
            color: #172554;
        }

        .menu {
            display: flex;
            align-items: center;
            gap: 23px;
            flex-wrap: wrap;
        }

        .menu a {
            text-decoration: none;
            color: #374151;
            font-size: 14px;
            font-weight: 600;
            transition: .2s;
        }

        .menu a:hover {
            color: #2563eb;
        }

        .login-link {
            background: #2563eb;
            color: white !important;
            padding: 10px 18px;
            border-radius: 7px;
        }

        /* BREADCRUMB */

        .breadcrumb {
            max-width: 1200px;
            margin: 22px auto;
            padding: 0 15px;
            color: #858b99;
            font-size: 13px;
        }

        .breadcrumb a {
            text-decoration: none;
            color: #2563eb;
        }

        /* MAIN PRODUCT */

        .container {
            max-width: 1200px;
            margin: 0 auto 35px;
            padding: 0 15px;
        }

        .product-card {
            background: white;
            border-radius: 13px;
            padding: 35px;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 45px;
            box-shadow: 0 4px 22px rgba(0,0,0,.05);
            border: 1px solid #edf0f5;
        }

        /* IMAGE SECTION */

        .image-box {
            width: 100%;
        }

        .main-image-area {
            height: 430px;
            background: #f8fafc;
            border: 1px solid #edf0f5;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .main-img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            transition: .3s;
        }

        .thumb {
            display: flex;
            gap: 12px;
            margin-top: 18px;
            flex-wrap: wrap;
        }

        .thumb img {
            width: 75px;
            height: 75px;
            object-fit: contain;
            padding: 6px;
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            cursor: pointer;
            transition: .2s;
        }

        .thumb img:hover,
        .thumb img.selected {
            border: 2px solid #2563eb;
            background: #eff6ff;
        }

        /* DETAILS */

        .details {
            padding: 5px 0;
        }

        .product-label {
            display: inline-block;
            background: #eaf2ff;
            color: #2563eb;
            font-size: 12px;
            font-weight: 700;
            padding: 7px 13px;
            border-radius: 20px;
            margin-bottom: 15px;
        }

        .details h1 {
            font-size: 27px;
            line-height: 1.4;
            color: #172554;
            margin-bottom: 13px;
        }

        .rating {
            color: #f59e0b;
            font-size: 14px;
            margin-bottom: 22px;
        }

        .price-box {
            background: #f8fafc;
            padding: 17px;
            border-radius: 9px;
            margin-bottom: 18px;
        }

        .price {
            font-size: 31px;
            color: #dc2626;
            font-weight: 800;
        }

        .price-note {
            font-size: 12px;
            color: #858b99;
            margin-top: 5px;
        }

        .stock {
            display: inline-block;
            padding: 8px 14px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 700;
            background: #dcfce7;
            color: #15803d;
            margin-bottom: 18px;
        }

        .out-stock {
            background: #fee2e2;
            color: #dc2626;
        }

        .divider {
            border: none;
            border-top: 1px solid #edf0f5;
            margin: 18px 0;
        }

        /* QUANTITY */

        .quantity-title {
            font-size: 14px;
            font-weight: 700;
            margin-bottom: 12px;
        }

        .qty-box {
            display: flex;
            align-items: center;
            gap: 0;
            margin-bottom: 20px;
        }

        .qty-box button {
            width: 42px;
            height: 42px;
            background: #f1f5f9;
            border: 1px solid #dce2eb;
            font-size: 21px;
            cursor: pointer;
            color: #1e293b;
        }

        .qty-box button:first-child {
            border-radius: 7px 0 0 7px;
        }

        .qty-box button:last-child {
            border-radius: 0 7px 7px 0;
        }

        .qty-box input {
            width: 55px;
            height: 42px;
            text-align: center;
            border: 1px solid #dce2eb;
            border-left: none;
            border-right: none;
            font-size: 15px;
            font-weight: bold;
        }

        /* BUTTONS */

        .action-buttons {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .btn {
            padding: 14px 22px;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: .25s;
            flex: 1;
            min-width: 160px;
        }

        .cart {
            background: #2563eb;
            color: white;
        }

        .cart:hover {
            background: #1d4ed8;
        }

        .buy {
            background: #f59e0b;
            color: white;
        }

        .buy:hover {
            background: #d97706;
        }

        .login-btn {
            background: #2563eb;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 12px rgba(0,0,0,.12);
        }

        .login-note {
            font-size: 13px;
            color: #64748b;
            margin: 14px 0;
            line-height: 1.6;
        }

        /* DESCRIPTION */

        .description-card {
            background: white;
            padding: 28px 32px;
            border-radius: 12px;
            margin-top: 22px;
            box-shadow: 0 4px 22px rgba(0,0,0,.04);
        }

        .description-card h2 {
            color: #172554;
            font-size: 20px;
            margin-bottom: 15px;
        }

        .description-card p {
            color: #596579;
            font-size: 14px;
            line-height: 1.9;
            white-space: pre-wrap;
        }

        /* FOOTER */

        .footer {
            background: #172554;
            color: white;
            padding: 25px;
            text-align: center;
            font-size: 13px;
            margin-top: 40px;
        }

        @media(max-width: 800px) {
            .product-card {
                grid-template-columns: 1fr;
                gap: 28px;
                padding: 22px;
            }

            .main-image-area {
                height: 350px;
            }

            .details h1 {
                font-size: 23px;
            }
        }

        @media(max-width: 600px) {
            .navbar {
                flex-direction: column;
                gap: 15px;
            }

            .menu {
                justify-content: center;
                gap: 13px;
            }

            .menu a {
                font-size: 12px;
            }

            .product-card {
                padding: 15px;
            }

            .main-image-area {
                height: 280px;
            }

            .action-buttons {
                flex-direction: column;
            }

            .description-card {
                padding: 20px;
            }
        }
    </style>
</head>

<body>

<!-- NAVBAR -->

<div class="navbar">

    <div class="logo">
        E-<span>COMERCE</span>
    </div>

    <div class="menu">

        <% if (loggedIn) { %>

            <a href="<%=contextPath%>/UserDashboardServlet">Home</a>
            <a href="<%=contextPath%>/MyCartServlet">My Cart</a>
            <a href="<%=contextPath%>/MyOrdersServlet">My Orders</a>
            <a href="<%=contextPath%>/profile.jsp">Profile</a>
            <a href="<%=contextPath%>/LogoutServlet">Logout</a>

        <% } else { %>

            <a href="<%=contextPath%>/index.jsp">Home</a>
            <a href="<%=contextPath%>/login.jsp" class="login-link">Login</a>
            <a href="<%=contextPath%>/register.jsp" class="login-link">Register</a>

        <% } %>

    </div>

</div>

<!-- BREADCRUMB -->

<div class="breadcrumb">
    <a href="<%=loggedIn ? contextPath + "/UserDashboardServlet" : contextPath + "/index.jsp"%>">
        Home
    </a>
    &nbsp; / &nbsp; Product Details
</div>

<!-- PRODUCT -->

<div class="container">

    <div class="product-card">

        <!-- PRODUCT IMAGE -->

        <div class="image-box">

            <div class="main-image-area">

                <img id="mainImage"
                     src="<%=contextPath%>/images/<%=URLEncoder.encode(mainImage, "UTF-8")%>"
                     class="main-img"
                     alt="Product Image"
                     onerror="this.onerror=null;this.src='<%=contextPath%>/images/default.jpg';">

            </div>

            <div class="thumb">

                <% for (String img : images) { %>

                    <img
                        src="<%=contextPath%>/images/<%=URLEncoder.encode(img, "UTF-8")%>"
                        onclick="changeImage(this)"
                        alt="Product Thumbnail"
                        onerror="this.style.display='none';">

                <% } %>

            </div>

        </div>

        <!-- PRODUCT DETAILS -->

        <div class="details">

            <span class="product-label">ONLINE SHOPPING</span>

            <h1><%=productName%></h1>

            <div class="rating">
                ⭐⭐⭐⭐⭐ <span style="color:#64748b;">Customer Product</span>
            </div>

            <div class="price-box">

                <div class="price">
                    ₹ <span id="totalPrice"><%=price%></span>
                </div>

                <div class="price-note">
                    Price inclusive of all applicable taxes
                </div>

            </div>

            <% if (stock > 0) { %>

                <div class="stock">
                    ✓ In Stock - <%=stock%> Available
                </div>

            <% } else { %>

                <div class="stock out-stock">
                    ✕ Currently Out of Stock
                </div>

            <% } %>

            <hr class="divider">

            <% if (stock > 0) { %>

                <div class="quantity-title">Select Quantity</div>

                <form method="post">

                    <input type="hidden"
                           name="product_id"
                           value="<%=productId%>">

                    <input type="hidden"
                           name="pid"
                           value="<%=productId%>">

                    <input type="hidden"
                           id="unitPrice"
                           value="<%=price%>">

                    <input type="hidden"
                           name="quantity"
                           id="quantity"
                           value="1">

                    <div class="qty-box">

                        <button type="button"
                                onclick="changeQty(-1)">−</button>

                        <input type="text"
                               id="qtyDisplay"
                               value="1"
                               readonly>

                        <button type="button"
                                onclick="changeQty(1)">+</button>

                    </div>

                    <div class="action-buttons">

                        <% if (loggedIn) { %>

                            <button type="submit"
                                    formaction="<%=contextPath%>/AddToCartServlet"
                                    class="btn cart">
                                🛒 Add to Cart
                            </button>

                            <button type="submit"
                                    formaction="<%=contextPath%>/BuyNowServlet"
                                    class="btn buy">
                                ⚡ Buy Now
                            </button>

                        <% } else { %>

                            <a href="<%=contextPath%>/login.jsp"
                               class="btn cart">
                                🛒 Login to Add Cart
                            </a>

                            <a href="<%=contextPath%>/login.jsp"
                               class="btn buy">
                                ⚡ Login to Buy
                            </a>

                        <% } %>

                    </div>

                </form>

            <% } else { %>

                <button class="btn cart" disabled
                        style="background:#94a3b8;cursor:not-allowed;">
                    Out of Stock
                </button>

            <% } %>

        </div>

    </div>

    <!-- DESCRIPTION -->

    <div class="description-card">

        <h2>Product Description</h2>

        <p><%=description%></p>

    </div>

</div>

<!-- FOOTER -->

<div class="footer">
    © 2026 E-COMERCE | Online Shopping Store. All Rights Reserved.
</div>

<script>

    let stock = <%=stock%>;

    function changeImage(img) {

        document.getElementById("mainImage").src = img.src;

        let thumbnails = document.querySelectorAll(".thumb img");

        thumbnails.forEach(function(item) {
            item.classList.remove("selected");
        });

        img.classList.add("selected");
    }

    function changeQty(val) {

        let qty = document.getElementById("quantity");
        let disp = document.getElementById("qtyDisplay");

        let price = parseFloat(
            document.getElementById("unitPrice").value
        );

        let q = parseInt(qty.value) + val;

        if (q < 1) {
            q = 1;
        }

        if (q > stock) {
            alert("Only " + stock + " items available");
            q = stock;
        }

        qty.value = q;
        disp.value = q;

        document.getElementById("totalPrice").innerHTML =
            (q * price).toFixed(2);
    }

</script>

</body>
</html>