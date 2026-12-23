
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="java.net.URLEncoder"%>

<%!
    public String esc(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public String normalizeCategory(String value) {
        if (value == null) {
            return "";
        }
        return value.toLowerCase().trim().replaceAll("[^a-z0-9]", "");
    }

    public int getCategoryIndex(String value, String[] categories,
            String[] categoryNames) {
        String key = normalizeCategory(value);

        // Explicit aliases for values that may already exist in the database.
        if (key.equals("computer") || key.equals("computers")
                || key.equals("laptop") || key.equals("laptops")
                || key.equals("computerlaptops")) {
            return 2;
        }

        if (key.equals("mobiletablet") || key.equals("mobiletablets")
                || key.equals("mobiles") || key.equals("tablet")
                || key.equals("tablets")) {
            return 1;
        }

        for (int i = 0; i < categories.length; i++) {
            if (key.equals(normalizeCategory(categories[i]))
                    || key.equals(normalizeCategory(categoryNames[i]))) {
                return i;
            }
        }

        return 13; // Other
    }
%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null
            || !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    List<Map<String, Object>> products
            = (List<Map<String, Object>>) request.getAttribute("products");

    String search = (String) request.getAttribute("search");
    if (search == null) {
        search = "";
    }

    String name = (String) session.getAttribute("name");
    if (name == null) {
        name = "Customer";
    }

    if (products == null) {
        response.sendRedirect(ctx + "/UserDashboardServlet");
        return;
    }

    String[] categories = {
        "Electronics", "Mobile", "Computer & Laptop", "Clothing",
        "Footwear", "Grocery", "Home", "Furniture",
        "Beauty", "Sports", "Books", "Toys",
        "Accessories", "Other"
    };

    String[] categoryNames = {
        "Electronics", "Mobile & Tablets", "Computer & Laptop",
        "Clothing & Fashion", "Shoes & Footwear", "Grocery & Food",
        "Home & Kitchen", "Furniture", "Beauty & Personal Care",
        "Sports & Fitness", "Books & Stationery", "Toys & Games",
        "Accessories", "Other"
    };

    String[] icons = {
        "⚡", "📱", "💻", "👕", "👟", "🛒", "🏠",
        "🛋️", "💄", "🏏", "📚", "🧸", "🎒", "📦"
    };
%>

<!DOCTYPE html>
<html>
    <head>

        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>E-Comerce | User Dashboard</title>

        <style>

            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }

            html {
                scroll-behavior: smooth;
            }

            body {
                font-family: Arial, sans-serif;
                background: #f5f7fb;
                color: #202b3c;
            }

            /* TOP HEADER */

            .top-header {
                background: #092b55;
                color: white;
                padding: 9px 6%;
                display: flex;
                justify-content: space-between;
                font-size: 12px;
            }

            /* NAVBAR */

            .navbar {
                background: white;
                padding: 17px 6%;
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 20px;
                flex-wrap: wrap;
                position: sticky;
                top: 0;
                z-index: 1000;
                box-shadow: 0 3px 15px rgba(0,0,0,.07);
            }

            .logo {
                font-size: 27px;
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
                gap: 20px;
                flex-wrap: wrap;
            }

            .menu a {
                text-decoration: none;
                color: #333;
                font-size: 13px;
                font-weight: bold;
                transition: .2s;
            }

            .menu a:hover {
                color: #0756b5;
            }

            .logout-btn {
                background: #e53935;
                color: white !important;
                padding: 11px 17px;
                border-radius: 6px;
            }

            /* PREMIUM WELCOME BANNER */

            .welcome {
                position: relative;
                overflow: hidden;
                background: linear-gradient(120deg, #102b65, #2457c5, #713bd8);
                color: white;
                min-height: 290px;
                padding: 45px 7%;
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 30px;
            }

            .welcome-content {
                position: relative;
                z-index: 2;
                max-width: 650px;
            }

            .welcome-badge {
                display: inline-block;
                padding: 9px 15px;
                background: rgba(255,255,255,.15);
                border: 1px solid rgba(255,255,255,.25);
                border-radius: 30px;
                font-size: 11px;
                font-weight: bold;
                letter-spacing: 1px;
                margin-bottom: 18px;
            }

            .welcome h1 {
                font-size: 35px;
                font-weight: 800;
                margin-bottom: 10px;
            }

            .welcome h1 span {
                color: #ffd166;
            }

            .welcome h2 {
                font-size: 21px;
                margin-bottom: 12px;
                color: #e5eaff;
            }

            .welcome p {
                font-size: 14px;
                line-height: 1.8;
                color: #e1eaff;
                max-width: 540px;
                margin-bottom: 22px;
            }

            .shop-now-btn {
                display: inline-block;
                background: #ffbd35;
                color: #172554;
                padding: 13px 23px;
                border-radius: 8px;
                text-decoration: none;
                font-size: 13px;
                font-weight: bold;
                transition: .3s;
            }

            .shop-now-btn:hover {
                background: white;
                transform: translateY(-3px);
            }

            /* SHOPPING VISUAL */

            .welcome-visual {
                width: 300px;
                height: 220px;
                position: relative;
                display: flex;
                align-items: center;
                justify-content: center;
                flex-shrink: 0;
            }

            .shopping-icon {
                width: 150px;
                height: 150px;
                border-radius: 50%;
                background: rgba(255,255,255,.15);
                border: 2px solid rgba(255,255,255,.3);
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 85px;
                position: relative;
                z-index: 2;
                box-shadow: 0 10px 35px rgba(0,0,0,.15);
            }

            .circle {
                position: absolute;
                border-radius: 50%;
                border: 1px solid rgba(255,255,255,.2);
            }

            .circle-one {
                width: 210px;
                height: 210px;
            }

            .circle-two {
                width: 260px;
                height: 260px;
            }

            .floating-icon {
                position: absolute;
                width: 45px;
                height: 45px;
                background: white;
                border-radius: 12px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 24px;
                box-shadow: 0 5px 15px rgba(0,0,0,.15);
                z-index: 3;
            }

            .icon-one {
                top: 5px;
                right: 25px;
            }

            .icon-two {
                bottom: 20px;
                left: 10px;
            }

            .icon-three {
                bottom: 5px;
                right: 15px;
            }

            .offer-card {
                position: absolute;
                top: 5px;
                left: -25px;
                background: white;
                color: #183153;
                padding: 10px 14px;
                border-radius: 9px;
                display: flex;
                flex-direction: column;
                gap: 4px;
                z-index: 4;
                box-shadow: 0 5px 15px rgba(0,0,0,.12);
            }

            .offer-card span {
                font-size: 9px;
                color: #64748b;
                font-weight: bold;
            }

            .offer-card strong {
                font-size: 12px;
            }

            /* BENEFITS */

            .benefits {
                max-width: 1300px;
                margin: 25px auto;
                padding: 0 20px;
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 18px;
            }

            .benefit {
                background: white;
                padding: 18px;
                border-radius: 10px;
                display: flex;
                align-items: center;
                gap: 13px;
                box-shadow: 0 3px 12px rgba(0,0,0,.04);
            }

            .benefit-icon {
                font-size: 29px;
            }

            .benefit h3 {
                font-size: 14px;
                margin-bottom: 5px;
            }

            .benefit p {
                color: #888;
                font-size: 12px;
            }

            /* CONTAINER */

            .container {
                max-width: 1300px;
                margin: auto;
                padding: 25px 20px 50px;
            }

            /* SEARCH */

            .search-container {
                display: flex;
                justify-content: center;
                margin: 10px 0 35px;
            }

            .search-form {
                display: flex;
                width: 100%;
                max-width: 700px;
                background: white;
                border-radius: 8px;
                box-shadow: 0 3px 14px rgba(0,0,0,.07);
            }
            .search-form:focus-within {
                border: 2px solid #0756b5;
                box-shadow: 0 4px 18px rgba(7,86,181,.18);
            }
            .search-box {
                flex: 1;
                min-width: 0;
                padding: 16px;
                border: 1px solid #e1e6ef;
                border-right: none;
                border-radius: 8px 0 0 8px;
                outline: none;
                font-size: 14px;
            }

            .search-btn {
                padding: 0 25px;
                background: #0756b5;
                color: white;
                border: none;
                border-radius: 0 8px 8px 0;
                cursor: pointer;
                font-weight: bold;
            }

            /* SECTION HEADING */

            .section-heading {
                margin-bottom: 22px;
            }

            .section-heading h2 {
                font-size: 23px;
            }

            .section-heading p {
                color: #888;
                font-size: 13px;
                margin-top: 7px;
            }

            .heading-line {
                width: 55px;
                height: 4px;
                background: #ff9800;
                border-radius: 5px;
                margin-top: 10px;
            }

            /* CATEGORY MENU */

            .category-grid {
                display: grid;
                grid-template-columns: repeat(7, 1fr);
                gap: 15px;
                margin-bottom: 45px;
            }

            .category-card {
                background: white;
                border: 1px solid #edf0f5;
                border-radius: 12px;
                padding: 19px 8px;
                text-align: center;
                text-decoration: none;
                color: #263238;
                transition: .25s;
                box-shadow: 0 3px 12px rgba(0,0,0,.04);
                cursor: pointer;
            }

            .category-card:hover {
                background: #0756b5;
                color: white;
                transform: translateY(-5px);
            }

            .category-card.active {
                background: #0756b5;
                color: white;
                border-color: #0756b5;
            }

            .category-icon {
                display: block;
                font-size: 32px;
                margin-bottom: 12px;
            }

            .category-card h3 {
                font-size: 12px;
                line-height: 1.5;
            }

            /* PRODUCTS */

            #products {
                scroll-margin-top: 100px;
            }

            .products {
                display: grid;
                grid-template-columns: repeat(5, minmax(0, 1fr));
                gap: 18px;
            }

            .card {
                background: white;
                border: 1px solid #edf0f5;
                border-radius: 12px;
                padding: 13px;
                display: flex;
                flex-direction: column;
                transition: .25s;
                min-width: 0;
            }

            .card:hover {
                transform: translateY(-5px);
                box-shadow: 0 9px 22px rgba(0,0,0,.10);
            }

            .image-area {
                height: 175px;
                background: #f8fafc;
                border-radius: 9px;
                display: flex;
                align-items: center;
                justify-content: center;
                overflow: hidden;
            }

            .image-area a {
                width: 100%;
                height: 100%;
                display: flex;
                align-items: center;
                justify-content: center;
            }

            .card img {
                width: 100%;
                height: 165px;
                object-fit: contain;
            }

            .no-image {
                color: #999;
                font-size: 13px;
            }

            .product-category {
                color: #0756b5;
                font-size: 11px;
                margin-top: 13px;
                font-weight: bold;
            }

            .card h3 {
                font-size: 15px;
                line-height: 1.5;
                margin: 7px 0;
                min-height: 43px;
                overflow-wrap: anywhere;
            }

            .price {
                font-size: 21px;
                color: #159447;
                font-weight: bold;
                margin: 6px 0;
            }

            .stock-status {
                font-size: 11px;
                padding: 6px 10px;
                border-radius: 20px;
                display: inline-block;
                align-self: flex-start;
                margin: 5px 0;
                font-weight: bold;
            }

            .in-stock {
                background: #e0f7e8;
                color: #16803d;
            }

            .out-stock {
                background: #ffe4e4;
                color: #c62828;
            }

            .description {
                color: #888;
                font-size: 12px;
                line-height: 1.5;
                min-height: 38px;
                margin: 6px 0;
                overflow-wrap: anywhere;
            }

            /* BUTTONS */

            .button-container {
                display: flex;
                gap: 7px;
                margin-top: auto;
                padding-top: 12px;
            }

            .button-container form {
                flex: 1;
                min-width: 0;
            }

            .cart-btn, .buy-btn {
                width: 100%;
                padding: 11px 4px;
                color: white;
                border: none;
                border-radius: 6px;
                cursor: pointer;
                font-size: 11px;
                font-weight: bold;
            }

            .cart-btn {
                background: #159447;
            }

            .buy-btn {
                background: #ff9800;
            }

            .cart-btn:hover {
                background: #107436;
            }

            .buy-btn:hover {
                background: #e68900;
            }

            button:disabled {
                background: #999 !important;
                cursor: not-allowed;
            }

            /* EMPTY MESSAGE */

            .empty {
                background: white;
                padding: 45px 20px;
                text-align: center;
                color: #777;
                border-radius: 12px;
                grid-column: 1 / -1;
            }

            .no-category-message {
                display: none;
            }

            /* FOOTER */

            .footer {
                background: #10243d;
                color: white;
                padding: 45px 6% 0;
            }

            .footer-content {
                max-width: 1250px;
                margin: auto;
                display: grid;
                grid-template-columns: 2fr 1fr 1fr;
                gap: 45px;
            }

            .footer-section h3 {
                font-size: 17px;
                margin-bottom: 18px;
            }

            .footer-section p,
            .footer-section a {
                color: #b9c4d0;
                font-size: 13px;
                line-height: 2;
                text-decoration: none;
            }

            .footer-section a:hover {
                color: white;
            }

            .footer-bottom {
                border-top: 1px solid #30445c;
                margin-top: 35px;
                padding: 18px;
                text-align: center;
                color: #b9c4d0;
                font-size: 12px;
            }

            /* RESPONSIVE */

            @media(max-width:1000px) {
                .category-grid {
                    grid-template-columns: repeat(4, 1fr);
                }

                .products {
                    grid-template-columns: repeat(3, 1fr);
                }
            }

            @media(max-width:700px) {
                .welcome {
                    padding: 35px 20px;
                    text-align: center;
                    justify-content: center;
                    min-height: auto;
                }

                .welcome h1 {
                    font-size: 27px;
                }

                .welcome h2 {
                    font-size: 17px;
                }

                .welcome p {
                    font-size: 13px;
                }

                .welcome-visual {
                    display: none;
                }
            }

            @media(max-width:650px) {
                .top-header {
                    display: none;
                }

                .navbar {
                    justify-content: center;
                }

                .menu {
                    justify-content: center;
                    gap: 13px;
                }

                .benefits {
                    grid-template-columns: 1fr;
                }

                .category-grid {
                    grid-template-columns: repeat(2, 1fr);
                    gap: 10px;
                }

                .products {
                    grid-template-columns: repeat(2, minmax(0, 1fr));
                    gap: 11px;
                }

                .card {
                    padding: 9px;
                }

                .image-area {
                    height: 125px;
                }

                .card img {
                    height: 115px;
                }

                .card h3 {
                    font-size: 13px;
                }

                .price {
                    font-size: 18px;
                }

                .footer-content {
                    grid-template-columns: 1fr;
                    gap: 25px;
                }
            }

        </style>

    </head>

    <body>

        <!-- TOP HEADER -->

        <div class="top-header">
            <span>Welcome to E-Comerce Online Shopping</span>
            <span>📞 +91 6352414699 | ✉ support@ecomerce.com</span>
        </div>

        <!-- NAVBAR -->

        <nav class="navbar">

            <div class="logo">🛒 E-<span>Comerce</span></div>

            <div class="menu">

                <a href="<%=ctx%>/UserDashboardServlet">Home</a>
                <a href="#categories">Categories</a>
                <a href="#products">Products</a>
                <a href="<%=ctx%>/MyCartServlet">🛒 My Cart</a>
                <a href="<%=ctx%>/MyOrdersServlet">My Orders</a>
                <a href="<%=ctx%>/profile.jsp">Profile</a>
                <a href="<%=ctx%>/LogoutServlet" class="logout-btn">Logout</a>

            </div>

        </nav>

        <!-- PREMIUM WELCOME BANNER -->

        <section class="welcome">

            <div class="welcome-content">

                <div class="welcome-badge">
                    ✨ YOUR SHOPPING DESTINATION
                </div>

                <h1>
                    Hello, <span><%=esc(name)%></span>! 👋
                </h1>

                <h2>
                    Discover Something Amazing Today!
                </h2>

                <p>
                    Explore our latest collection, find your favourite products
                    and enjoy a wonderful online shopping experience.
                </p>

                <a href="#products" class="shop-now-btn">
                    Explore Products &nbsp; →
                </a>

            </div>

            <div class="welcome-visual">

                <div class="circle circle-one"></div>
                <div class="circle circle-two"></div>

                <div class="shopping-icon">🛍️</div>

                <div class="floating-icon icon-one">🎁</div>
                <div class="floating-icon icon-two">🏷️</div>
                <div class="floating-icon icon-three">🛒</div>

                <div class="offer-card">
                    <span>YOUR STORE</span>
                    <strong>Happy Shopping!</strong>
                </div>

            </div>

        </section>

        <!-- BENEFITS -->

        <div class="benefits">

            <div class="benefit">
                <div class="benefit-icon">🛍️</div>
                <div>
                    <h3>Easy Shopping</h3>
                    <p>Browse products easily</p>
                </div>
            </div>

            <div class="benefit">
                <div class="benefit-icon">💳</div>
                <div>
                    <h3>Easy Ordering</h3>
                    <p>Simple checkout process</p>
                </div>
            </div>

            <div class="benefit">
                <div class="benefit-icon">🎧</div>
                <div>
                    <h3>Customer Support</h3>
                    <p>We are here to help</p>
                </div>
            </div>

        </div>

        <div class="container">

            <!-- CATEGORY MENU -->

            <section id="categories">

                <div class="section-heading">

                    <h2>Shop By Categories</h2>

                    <div class="heading-line"></div>

                    <p>Explore your favourite categories</p>

                </div>

                <div class="category-grid">

                    <a href="javascript:void(0)"
                       class="category-card active"
                       onclick="filterProducts('All', this)">

                        <span class="category-icon">🛍️</span>
                        <h3>All Products</h3>

                    </a>

                    <% for (int i = 0; i < categories.length; i++) {%>

                    <a href="javascript:void(0)"
                       class="category-card"
                       onclick="filterProducts('<%=esc(categories[i])%>', this)">

                        <span class="category-icon"><%=icons[i]%></span>
                        <h3><%=categoryNames[i]%></h3>

                    </a>

                    <% }%>

                </div>

            </section>

            <!-- LIVE SEARCH -->

            <div class="search-container">

                <form class="search-form" onsubmit="return false;">

                    <input type="text"
                           id="liveSearch"
                           class="search-box"
                           placeholder="Search products, categories..."
                           autocomplete="off">

                    <button type="button"
                            class="search-btn"
                            onclick="liveSearchProducts()">
                        🔍 Search
                    </button>

                </form>

            </div>

            <!-- PRODUCTS -->

            <section id="products">

                <div class="section-heading">

                    <h2 id="productHeading">All Products</h2>

                    <div class="heading-line"></div>

                    <p id="productSubheading">
                        Explore our complete collection of products
                    </p>

                </div>

                <div class="products" id="productGrid">

                    <% if (products.isEmpty()) { %>

                    <div class="empty" id="initialEmpty">
                        <h3>🛍️ No Products Found!</h3>
                    </div>

                    <% } else { %>

                    <% for (Map<String, Object> product : products) {

                            int id = ((Number) product.get("productId")).intValue();

                            String productName
                                    = String.valueOf(product.get("productName"));

                            String image = product.get("image") == null
                                    ? "" : String.valueOf(product.get("image"));

                            String description = product.get("description") == null
                                    ? "No description available"
                                    : String.valueOf(product.get("description"));

                            String productCategory = product.get("category") == null
                                    ? "" : String.valueOf(product.get("category")).trim();

                            int stock = product.get("quantity") == null
                                    ? 0 : ((Number) product.get("quantity")).intValue();

                            double price = ((Number) product.get("price")).doubleValue();

                            if (description.trim().isEmpty()) {
                                description = "No description available";
                            }

                            if (description.length() > 75) {
                                description = description.substring(0, 75) + "...";
                            }

                            int categoryIndex
                                    = getCategoryIndex(productCategory, categories, categoryNames);

                            String displayCategory = categoryNames[categoryIndex];
                            String filterCategory = categories[categoryIndex];
                    %>

                    <div class="card product-card"
                         data-category="<%=esc(filterCategory)%>">

                        <div class="image-area">

                            <% if (!image.trim().isEmpty()) {%>

                            <a href="<%=ctx%>/ProductDetailsServlet?id=<%=id%>">

                                <img src="<%=ctx%>/images/<%=URLEncoder.encode(image, "UTF-8")%>"
                                     alt="<%=esc(productName)%>">

                            </a>

                            <% } else { %>

                            <div class="no-image">
                                No Image Available
                            </div>

                            <% }%>

                        </div>

                        <div class="product-category">
                            <%=esc(displayCategory)%>
                        </div>

                        <h3><%=esc(productName)%></h3>

                        <div class="price">
                            ₹<%=String.format(Locale.US, "%.2f", price)%>
                        </div>

                        <div class="stock-status <%=stock > 0 ? "in-stock" : "out-stock"%>">
                            <%=stock > 0
                                    ? "✓ In Stock"
                                    : "Out of Stock"%>
                        </div>

                        <div class="description">
                            <%=esc(description)%>
                        </div>

                        <div class="button-container">

                            <form method="post"
                                  action="<%=ctx%>/AddToCartServlet">

                                <input type="hidden"
                                       name="pid"
                                       value="<%=id%>">

                                <input type="hidden"
                                       name="quantity"
                                       value="1">

                                <button type="submit"
                                        class="cart-btn"
                                        <%=stock <= 0 ? "disabled" : ""%>>
                                    Add to Cart
                                </button>

                            </form>

                            <form method="post"
                                  action="<%=ctx%>/BuyNowServlet">

                                <input type="hidden"
                                       name="pid"
                                       value="<%=id%>">

                                <input type="hidden"
                                       name="quantity"
                                       value="1">

                                <button type="submit"
                                        class="buy-btn"
                                        <%=stock <= 0 ? "disabled" : ""%>>
                                    Buy Now
                                </button>

                            </form>

                        </div>

                    </div>

                    <% } %>

                    <% }%>

                    <div class="empty no-category-message"
                         id="noCategoryProducts">

                        <h3>🛍️ No Products Found in This Category!</h3>

                        <p style="margin-top:10px;">
                            Please select another category.
                        </p>

                    </div>

                </div>

            </section>

        </div>

        <!-- FOOTER -->

        <footer class="footer">

            <div class="footer-content">

                <div class="footer-section">

                    <h3>🛒 About E-Comerce</h3>

                    <p>
                        Explore a wide range of products at affordable prices.
                        Enjoy easy shopping and convenient order tracking.
                    </p>

                </div>

                <div class="footer-section">

                    <h3>Quick Links</h3>

                    <p><a href="<%=ctx%>/UserDashboardServlet">Home</a></p>
                    <p><a href="#categories">Categories</a></p>
                    <p><a href="<%=ctx%>/MyCartServlet">My Cart</a></p>
                    <p><a href="<%=ctx%>/MyOrdersServlet">My Orders</a></p>
                    <p><a href="<%=ctx%>/profile.jsp">Profile</a></p>

                </div>

                <div class="footer-section">

                    <h3>Contact Us</h3>

                    <p>📍 Deesa, Gujarat, India</p>
                    <p>📞 +91 6352414699</p>
                    <p>✉ support@ecomerce.com</p>

                </div>

            </div>

            <div class="footer-bottom">
                &copy; 2026 E-Comerce | All Rights Reserved.
            </div>

        </footer>

        <!-- LIVE SEARCH AND CATEGORY FILTER -->

        <script>

            var searchInput = document.getElementById("liveSearch");

            function normalizeCategory(value) {
                if (value === null || value === undefined) {
                    return "";
                }

                var key = value.toLowerCase().trim()
                        .replace(/[^a-z0-9]/g, "");

                if (key === "computer" ||
                        key === "computers" ||
                        key === "laptop" ||
                        key === "laptops" ||
                        key === "computerlaptops") {
                    return "computerlaptop";
                }

                if (key === "mobiletablet" ||
                        key === "mobiletablets" ||
                        key === "mobiles" ||
                        key === "tablet" ||
                        key === "tablets") {
                    return "mobile";
                }

                return key;
            }

            // LIVE SEARCH

            function liveSearchProducts() {

                var keyword = searchInput.value.toLowerCase().trim();

                var cards = document.getElementsByClassName("product-card");

                var heading = document.getElementById("productHeading");

                var subheading = document.getElementById("productSubheading");

                var noProducts = document.getElementById("noCategoryProducts");

                var initialEmpty = document.getElementById("initialEmpty");

                var count = 0;

                for (var i = 0; i < cards.length; i++) {

                    var productName = cards[i].querySelector("h3")
                            .innerText.toLowerCase();

                    var productCategory = cards[i].querySelector(".product-category")
                            .innerText.toLowerCase();

                    var productDescription = cards[i].querySelector(".description")
                            .innerText.toLowerCase();

                    var searchText = productName + " " +
                            productCategory + " " +
                            productDescription;

                    if (searchText.includes(keyword)) {

                        cards[i].style.display = "flex";
                        count++;

                    } else {

                        cards[i].style.display = "none";

                    }
                }

                if (initialEmpty) {
                    initialEmpty.style.display = "none";
                }

                if (keyword === "") {

                    heading.innerHTML = "All Products";

                    subheading.innerHTML =
                            "Explore our complete collection of products";

                } else {

                    heading.innerHTML = "Search Results";

                    subheading.innerHTML =
                            count + " products found";

                }

                noProducts.style.display =
                        count === 0 ? "block" : "none";

                // Remove category active selection

                var categoryCards =
                        document.getElementsByClassName("category-card");

                for (var j = 0; j < categoryCards.length; j++) {

                    categoryCards[j].classList.remove("active");

                }

                if (keyword === "" && categoryCards.length > 0) {

                    categoryCards[0].classList.add("active");

                }

            }

            // Search while typing

            searchInput.addEventListener("input", function () {

                liveSearchProducts();

            });


            // CATEGORY FILTER

            function filterProducts(category, selectedCard) {

                // Clear search box

                searchInput.value = "";

                var cards = document.getElementsByClassName("product-card");

                var heading = document.getElementById("productHeading");

                var subheading = document.getElementById("productSubheading");

                var noProducts = document.getElementById("noCategoryProducts");

                var selectedCategory = normalizeCategory(category);

                var count = 0;

                for (var i = 0; i < cards.length; i++) {

                    var productCategory = normalizeCategory(
                            cards[i].getAttribute("data-category")
                            );

                    if (selectedCategory === "all" ||
                            productCategory === selectedCategory) {

                        cards[i].style.display = "flex";

                        count++;

                    } else {

                        cards[i].style.display = "none";

                    }

                }

                if (selectedCategory === "all") {

                    heading.innerHTML = "All Products";

                    subheading.innerHTML =
                            "Explore our complete collection of products";

                } else {

                    heading.innerHTML = category + " Products";

                    subheading.innerHTML =
                            "Products available in selected category";

                }

                noProducts.style.display =
                        count === 0 ? "block" : "none";

                // Active category button

                var categoryCards =
                        document.getElementsByClassName("category-card");

                for (var j = 0; j < categoryCards.length; j++) {

                    categoryCards[j].classList.remove("active");

                }

                if (selectedCard) {

                    selectedCard.classList.add("active");

                }

                document.getElementById("products").scrollIntoView({
                    behavior: "smooth"
                });

            }

        </script>

    </body>
</html>
