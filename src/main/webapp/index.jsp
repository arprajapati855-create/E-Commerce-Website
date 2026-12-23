
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="com.ecomerce.config.DBConnection"%>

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

        String dbCategory = normalizeCategory(value);

        for (int i = 0; i < categories.length; i++) {
            if (dbCategory.equals(normalizeCategory(categories[i]))
                    || dbCategory.equals(normalizeCategory(categoryNames[i]))) {
                return i;
            }
        }

        // Unknown or blank category goes to Other
        return 13;
    }
%>

<%
    String ctx = request.getContextPath();
    String search = request.getParameter("search");

    if (search == null) {
        search = "";
    }

    // 14 ORIGINAL CATEGORIES
    String[] categories = {
        "Electronics", "Mobile", "Computer & Laptop", "Clothing",
        "Footwear", "Grocery", "Home", "Furniture",
        "Beauty", "Sports", "Books", "Toys",
        "Accessories", "Other"
    };

    // CATEGORY DISPLAY NAMES
    String[] categoryNames = {
        "Electronics", "Mobile & Tablets", "Computer & Laptop",
        "Clothing & Fashion", "Shoes & Footwear", "Grocery & Food",
        "Home & Kitchen", "Furniture", "Beauty & Personal Care",
        "Sports & Fitness", "Books & Stationery", "Toys & Games",
        "Accessories", "Other"
    };

    // ORIGINAL ICONS - UNCHANGED
    String[] icons = {
        "⚡", "📱", "💻", "👕", "👟", "🛒", "🏠",
        "🛋️", "💄", "🏏", "📚", "🧸", "🎒", "📦"
    };

    List<Map<String, Object>> products = new ArrayList<>();
    // DATABASE PRODUCTS

    try (Connection con = DBConnection.getConnection()) {

        if (con != null) {

            String sql = "SELECT Product_id, Product_name, category, Price, "
                    + "quantity, image, description "
                    + "FROM products WHERE status='Active' "
                    + "ORDER BY Product_id DESC";

            try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> p = new HashMap<>();

                    p.put("id", rs.getInt("Product_id"));
                    p.put("name", rs.getString("Product_name"));
                    p.put("category", rs.getString("category"));
                    p.put("price", rs.getDouble("Price"));
                    p.put("quantity", rs.getInt("quantity"));
                    p.put("image", rs.getString("image"));
                    p.put("description", rs.getString("description"));

                    products.add(p);
                }
            }
        }

    } catch (Exception e) {
        application.log("Index product loading error", e);
    }

// SEARCH FILTER
    if (!search.trim().isEmpty()) {

        String keyword = search.trim().toLowerCase();

        List<Map<String, Object>> filteredProducts = new ArrayList<>();

        for (Map<String, Object> p : products) {

            String productName = String.valueOf(p.get("name")).toLowerCase();
            String productCategory = String.valueOf(p.get("category")).toLowerCase();

            int index = getCategoryIndex(
                    (String) p.get("category"), categories, categoryNames
            );

            String displayCategory = categoryNames[index].toLowerCase();

            if (productName.contains(keyword)
                    || productCategory.contains(keyword)
                    || displayCategory.contains(keyword)) {

                filteredProducts.add(p);
            }
        }

        products = filteredProducts;
    }

    // GROUP PRODUCTS CATEGORY-WISE
    List<List<Map<String, Object>>> categoryProducts = new ArrayList<>();

    for (int i = 0; i < categories.length; i++) {
        categoryProducts.add(new ArrayList<Map<String, Object>>());
    }

    for (Map<String, Object> p : products) {

        String dbCategory = (String) p.get("category");

        int index = getCategoryIndex(
                dbCategory, categories, categoryNames
        );

        categoryProducts.get(index).add(p);
    }
%>

<!DOCTYPE html>
<html>
    <head>

        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>E-Comerce | Online Shopping</title>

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

            .nav-menu {
                display: flex;
                align-items: center;
                gap: 24px;
                flex-wrap: wrap;
            }

            .nav-menu a {
                text-decoration: none;
                color: #333;
                font-size: 14px;
                font-weight: bold;
            }

            .nav-menu a:hover {
                color: #0756b5;
            }

            .nav-btn {
                padding: 11px 20px;
                border-radius: 7px;
                color: white !important;
            }

            .login-btn {
                background: #0756b5;
            }

            .register-btn {
                background: #159447;
            }

            /* HERO */

            .hero {
                min-height: 340px;
                background: linear-gradient(115deg, #073b80, #0879dc);
                padding: 65px 8%;
                display: flex;
                align-items: center;
                justify-content: space-between;
                color: white;
                gap: 25px;
            }

            .hero-content {
                max-width: 650px;
            }

            .hero-label {
                display: inline-block;
                background: rgba(255,255,255,.17);
                padding: 9px 17px;
                border-radius: 25px;
                font-size: 13px;
                margin-bottom: 18px;
            }

            .hero h1 {
                font-size: 42px;
                line-height: 1.2;
                margin-bottom: 16px;
            }

            .hero p {
                font-size: 16px;
                line-height: 1.8;
                color: #e4efff;
                margin-bottom: 25px;
            }

            .hero-btn {
                display: inline-block;
                background: #ff9800;
                color: white;
                padding: 14px 27px;
                border-radius: 7px;
                text-decoration: none;
                font-weight: bold;
            }

            .hero-icon {
                font-size: 125px;
            }

            /* BENEFITS */

            .benefits {
                max-width: 1250px;
                margin: 25px auto;
                padding: 0 20px;
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 18px;
            }

            .benefit {
                background: white;
                padding: 19px;
                border-radius: 10px;
                display: flex;
                align-items: center;
                gap: 14px;
                box-shadow: 0 3px 12px rgba(0,0,0,.04);
            }

            .benefit-icon {
                font-size: 30px;
            }

            .benefit h3 {
                font-size: 14px;
                margin-bottom: 5px;
            }

            .benefit p {
                color: #888;
                font-size: 12px;
            }

            /* MAIN CONTAINER */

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
                padding: 0 28px;
                background: #0756b5;
                color: white;
                border: none;
                border-radius: 0 8px 8px 0;
                cursor: pointer;
                font-weight: bold;
            }

            /* SECTION HEADING */

            .section-heading {
                display: flex;
                justify-content: space-between;
                align-items: center;
                gap: 10px;
                margin-bottom: 22px;
            }

            .section-heading h2 {
                font-size: 23px;
                color: #202b3c;
            }

            .section-heading p {
                color: #888;
                font-size: 13px;
                margin-top: 6px;
            }

            .heading-line {
                width: 55px;
                height: 4px;
                background: #ff9800;
                border-radius: 5px;
                margin-top: 10px;
            }

            /* CATEGORY */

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
            }

            .category-card:hover {
                background: #0756b5;
                color: white;
                transform: translateY(-5px);
                box-shadow: 0 8px 18px rgba(7,86,181,.2);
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

            /* CATEGORY PRODUCTS */

            .category-section {
                margin-top: 42px;
                scroll-margin-top: 100px;
            }

            .category-heading {
                display: flex;
                justify-content: space-between;
                align-items: center;
                border-bottom: 1px solid #e4e9f1;
                padding-bottom: 15px;
                margin-bottom: 20px;
            }

            .category-heading h2 {
                font-size: 22px;
            }

            .category-heading a {
                color: #0756b5;
                text-decoration: none;
                font-size: 13px;
                font-weight: bold;
            }

            /* PRODUCTS */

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

            .image-link {
                display: block;
                width: 100%;
                height: 100%;
            }

            .image-area img {
                width: 100%;
                height: 165px;
                object-fit: contain;
                transition: transform .3s;
            }

            .image-link:hover img {
                transform: scale(1.05);
            }

            .no-image {
                color: #999;
                font-size: 13px;
                display: flex;
                width: 100%;
                height: 100%;
                align-items: center;
                justify-content: center;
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

            .button-container a {
                flex: 1;
                text-decoration: none;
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

            .disabled-btn {
                background: #999 !important;
                cursor: not-allowed;
            }

            .empty {
                background: white;
                padding: 45px 20px;
                text-align: center;
                color: #777;
                border-radius: 12px;
                grid-column: 1 / -1;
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

                .hero h1 {
                    font-size: 34px;
                }
            }

            @media(max-width:650px) {
                .top-header {
                    display: none;
                }

                .navbar {
                    justify-content: center;
                }

                .nav-menu {
                    justify-content: center;
                    gap: 13px;
                }

                .hero {
                    padding: 45px 22px;
                    text-align: center;
                }

                .hero h1 {
                    font-size: 28px;
                }

                .hero-icon {
                    display: none;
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

                .image-area {
                    height: 125px;
                }

                .image-area img {
                    height: 115px;
                }

                .card {
                    padding: 9px;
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

            <div class="nav-menu">
                <a href="<%=ctx%>/index.jsp">Home</a>
                <a href="#categories">Categories</a>
                <a href="#products">Products</a>
                <a href="<%=ctx%>/login.jsp" class="nav-btn login-btn">Login</a>
                <a href="<%=ctx%>/register.jsp" class="nav-btn register-btn">Register</a>
            </div>

        </nav>

        <!-- HERO -->

        <section class="hero">

            <div class="hero-content">

                <div class="hero-label">
                    ✨ Your Online Shopping Destination
                </div>

                <h1>Discover Amazing Products at Best Prices!</h1>

                <p>
                    Explore our wide range of products.
                    Find your favourite products and enjoy a better shopping experience.
                </p>

                <a href="#categories" class="hero-btn">
                    Explore Categories →
                </a>

            </div>

            <div class="hero-icon">🛍️</div>

        </section>

        <!-- BENEFITS -->

        <div class="benefits">

            <div class="benefit">
                <div class="benefit-icon">🚚</div>
                <div>
                    <h3>Easy Shopping</h3>
                    <p>Browse products easily</p>
                </div>
            </div>

            <div class="benefit">
                <div class="benefit-icon">💳</div>
                <div>
                    <h3>Secure Ordering</h3>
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
                    <div>
                        <h2>Shop By Categories</h2>
                        <div class="heading-line"></div>
                        <p>Explore products from your favourite categories</p>
                    </div>
                </div>

                <div class="category-grid">

                    <% for (int i = 0; i < categories.length; i++) {%>

                    <a href="#cat<%=i%>" class="category-card">

                        <span class="category-icon"><%=icons[i]%></span>

                        <h3><%=categoryNames[i]%></h3>

                    </a>

                    <% }%>

                </div>

            </section>
            <!-- LIVE SEARCH BAR -->

            <div class="search-container">

                <form class="search-form" onsubmit="return false;">

                    <input type="text"
                           id="liveSearch"
                           class="search-box"
                           placeholder="Search products or categories..."
                           autocomplete="off">

                    <button type="button"
                            class="search-btn"
                            onclick="liveSearchProducts()">
                        🔍 Search
                    </button>

                </form>

            </div>
            <!-- CATEGORY WISE PRODUCTS -->

            <section id="products">

                <div class="section-heading">
                    <div>

                        <h2 id="productHeading">Explore Our Products</h2>

                        <div class="heading-line"></div>

                        <p id="productSubheading">
                            Find the products you love
                        </p>

                    </div>
                </div>

                <%
                    boolean anyProduct = false;

                    for (int ci = 0; ci < categories.length; ci++) {

                        List<Map<String, Object>> list
                                = categoryProducts.get(ci);

                        if (!list.isEmpty()) {
                            anyProduct = true;
                %>

                <div class="category-section" id="cat<%=ci%>">

                    <div class="category-heading">

                        <h2>
                            <%=icons[ci]%> <%=categoryNames[ci]%>
                        </h2>

                        <a href="#categories">↑ Categories</a>

                    </div>

                    <div class="products">

                        <% for (Map<String, Object> p : list) {

                                int id = ((Number) p.get("id")).intValue();

                                String productName
                                        = (String) p.get("name");

                                String image
                                        = (String) p.get("image");

                                String description
                                        = (String) p.get("description");

                                int stock
                                        = ((Number) p.get("quantity")).intValue();

                                double price
                                        = ((Number) p.get("price")).doubleValue();

                                if (description == null
                                        || description.trim().isEmpty()) {

                                    description = "No description available";
                                }

                                if (description.length() > 75) {
                                    description
                                            = description.substring(0, 75) + "...";
                                }
                        %>

                        <div class="card product-card">

                            <div class="image-area">

                                <a href="<%=ctx%>/ProductDetailsServlet?id=<%=id%>"
                                   class="image-link">

                                    <% if (image != null
                                                && !image.trim().isEmpty()) {%>

                                    <img
                                        src="<%=ctx%>/images/<%=URLEncoder.encode(image, "UTF-8")%>"
                                        alt="<%=esc(productName)%>">

                                    <% } else { %>

                                    <div class="no-image">
                                        No Image Available
                                    </div>

                                    <% }%>

                                </a>

                            </div>

                            <div class="product-category">
                                <%=categoryNames[ci]%>
                            </div>

                            <h3><%=esc(productName)%></h3>

                            <div class="price">
                                &#8377;<%=String.format(Locale.US, "%.2f", price)%>
                            </div>

                            <div class="stock-status <%=stock > 0
                                         ? "in-stock" : "out-stock"%>">

                                <%=stock > 0
                                        ? "✓ In Stock "
                                        : "Out of Stock"%>

                            </div>

                            <div class="description">
                                <%=esc(description)%>
                            </div>

                            <div class="button-container">

                                <% if (stock > 0) {%>

                                <a href="<%=ctx%>/login.jsp">
                                    <button type="button" class="cart-btn">
                                        Add to Cart
                                    </button>
                                </a>

                                <a href="<%=ctx%>/login.jsp">
                                    <button type="button" class="buy-btn">
                                        Buy Now
                                    </button>
                                </a>

                                <% } else { %>

                                <button type="button"
                                        class="cart-btn disabled-btn"
                                        disabled>
                                    Add to Cart
                                </button>

                                <button type="button"
                                        class="buy-btn disabled-btn"
                                        disabled>
                                    Buy Now
                                </button>

                                <% } %>

                            </div>

                        </div>

                        <% } %>

                    </div>

                </div>

                <%
                        }
                    }

                    if (!anyProduct) {
                %>

                <div class="empty">

                    <h3>🛍️ No Products Found!</h3>

                    <p>
                        Please try another search or check back later.
                    </p>

                </div>

                <% }%>
                <div class="empty"
                     id="liveNoProducts"
                     style="display:none;">

                    <h3>🛍️ No Products Found!</h3>

                    <p style="margin-top:10px;">
                        Please try another search.
                    </p>

                </div>
            </section>

        </div>

        <!-- FOOTER -->

        <footer class="footer">

            <div class="footer-content">

                <div class="footer-section">

                    <h3>🛒 E-Comerce</h3>

                    <p>
                        Welcome to E-Comerce. Explore different categories
                        and discover your favourite products at great prices.
                    </p>

                </div>

                <div class="footer-section">

                    <h3>Quick Links</h3>

                    <p><a href="<%=ctx%>/index.jsp">Home</a></p>
                    <p><a href="#categories">Categories</a></p>
                    <p><a href="#products">Products</a></p>
                    <p><a href="<%=ctx%>/login.jsp">Login</a></p>
                    <p><a href="<%=ctx%>/register.jsp">Register</a></p>

                </div>

                <div class="footer-section">

                    <h3>Contact Us</h3>

                    <p>📍 Deesa, Gujarat</p>
                    <p>📞 +91 6352414699</p>
                    <p>✉ support@ecomerce.com</p>

                </div>

            </div>

            <div class="footer-bottom">
                &copy; 2026 E-Comerce | All Rights Reserved.
            </div>

        </footer>

    </body>
    <!-- LIVE SEARCH SCRIPT -->

    <script>

        var searchInput = document.getElementById("liveSearch");

        function liveSearchProducts() {

            var keyword = searchInput.value.toLowerCase().trim();

            var cards = document.getElementsByClassName("product-card");

            var sections = document.getElementsByClassName("category-section");

            var heading = document.getElementById("productHeading");

            var subheading = document.getElementById("productSubheading");

            var count = 0;

            // SEARCH PRODUCTS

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

            // HIDE EMPTY CATEGORY SECTIONS

            for (var j = 0; j < sections.length; j++) {

                var sectionCards =
                        sections[j].getElementsByClassName("product-card");

                var visibleCount = 0;

                for (var k = 0; k < sectionCards.length; k++) {

                    if (sectionCards[k].style.display !== "none") {

                        visibleCount++;

                    }

                }

                if (visibleCount > 0) {

                    sections[j].style.display = "block";

                } else {

                    sections[j].style.display = "none";

                }

            }

            // UPDATE HEADING

            if (keyword === "") {

                heading.innerHTML = "Explore Our Products";

                subheading.innerHTML = "Find the products you love";

            } else {

                heading.innerHTML = "Search Results";

                subheading.innerHTML = count + " products found";

            }

            // NO PRODUCTS MESSAGE

            var noProducts = document.getElementById("liveNoProducts");

            if (count === 0) {

                noProducts.style.display = "block";

            } else {

                noProducts.style.display = "none";

            }

        }

        // SEARCH WHILE TYPING

        searchInput.addEventListener("input", function () {

            liveSearchProducts();

        });

    </script>
</html>
