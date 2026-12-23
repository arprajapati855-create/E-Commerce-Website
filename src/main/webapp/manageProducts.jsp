
<%@page import="java.sql.*"%>
<%@page import="com.ecomerce.config.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Products | E-comerce</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #f4f6fb;
            color: #253047;
        }

        /* Header */
        .header {
            background: linear-gradient(135deg, #102b50, #1764a5);
            padding: 22px 35px;
            color: white;
            box-shadow: 0 4px 15px rgba(0,0,0,0.12);
        }

        .header-content {
            max-width: 1450px;
            margin: auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 15px;
        }

        .brand {
            font-size: 23px;
            font-weight: bold;
            letter-spacing: .5px;
        }

        .brand span {
            color: #78c5ff;
        }

        .header-subtitle {
            font-size: 13px;
            color: #d5e9ff;
            margin-top: 5px;
        }

        /* Main Container */
        .main {
            max-width: 1450px;
            margin: 30px auto;
            padding: 0 25px;
        }

        .page-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 25px;
        }

        .page-heading h1 {
            font-size: 27px;
            color: #183153;
            margin-bottom: 6px;
        }

        .page-heading p {
            color: #7a8799;
            font-size: 14px;
        }

        /* Buttons */
        .btn {
            display: inline-block;
            padding: 11px 17px;
            border-radius: 7px;
            text-decoration: none;
            color: white;
            font-size: 13px;
            font-weight: 600;
            border: none;
            cursor: pointer;
            transition: .25s;
            margin: 3px;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 10px rgba(0,0,0,.15);
        }

        .add-btn {
            background: #2563eb;
        }

        .dashboard-btn {
            background: #334155;
        }

        .edit {
            background: #f0a629;
            color: #fff;
        }

        .active-btn {
            background: #159b65;
        }

        .inactive-btn {
            background: #dc3545;
        }

        /* Table Card */
        .table-card {
            background: #fff;
            border-radius: 13px;
            padding: 22px;
            box-shadow: 0 5px 25px rgba(30,50,80,.07);
            border: 1px solid #e9edf4;
        }

        .table-title {
            font-size: 17px;
            font-weight: bold;
            color: #183153;
            margin-bottom: 18px;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 1050px;
            border-collapse: collapse;
        }

        th {
            background: #edf3fb;
            color: #254568;
            padding: 15px 12px;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: .4px;
            border-bottom: 2px solid #dce6f2;
        }

        td {
            padding: 14px 12px;
            text-align: center;
            border-bottom: 1px solid #edf0f5;
            font-size: 13px;
            color: #46536a;
        }

        tr {
            transition: .2s;
        }

        tbody tr:hover {
            background: #f7faff;
        }

        .product-img {
            width: 72px;
            height: 65px;
            object-fit: contain;
            border-radius: 9px;
            background: #f7f9fc;
            padding: 5px;
            border: 1px solid #e7ebf2;
        }

        /* Stock */
        .stock {
            padding: 7px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            display: inline-block;
        }

        .in-stock {
            background: #e0f7eb;
            color: #12804b;
        }

        .out-stock {
            background: #ffe6e7;
            color: #c62828;
        }

        /* Product Status */
        .status {
            padding: 7px 13px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            display: inline-block;
        }

        .status-active {
            background: #dcfce7;
            color: #15803d;
        }

        .status-inactive {
            background: #fee2e2;
            color: #b91c1c;
        }

        .empty {
            padding: 35px;
            color: #7a8799;
            font-size: 15px;
        }

        .footer {
            text-align: center;
            color: #8993a3;
            font-size: 12px;
            padding: 25px 10px;
        }

        @media(max-width: 600px) {
            .header {
                padding: 18px;
            }

            .main {
                padding: 0 12px;
                margin-top: 20px;
            }

            .page-heading h1 {
                font-size: 22px;
            }

            .table-card {
                padding: 13px;
            }

            .page-heading .actions {
                width: 100%;
            }

            .page-heading .btn {
                margin-bottom: 5px;
            }
        }
    </style>
</head>

<body>

<!-- Header -->
<div class="header">
    <div class="header-content">

        <div>
            <div class="brand">E-<span>COMERCE</span></div>
            <div class="header-subtitle">Admin Control Panel</div>
        </div>

        <a href="<%=ctx%>/AdminDashboardServlet"
           class="btn dashboard-btn">
            ← Back to Dashboard
        </a>

    </div>
</div>

<!-- Main Content -->
<div class="main">

    <div class="page-heading">

        <div>
            <h1>Manage Products</h1>
            <p>View, update and manage all your store products.</p>
        </div>

        <div class="actions">

            <a href="<%=ctx%>/addProduct.jsp" class="btn add-btn">
                + Add New Product
            </a>

        </div>

    </div>

    <div class="table-card">

        <div class="table-title">
            Product Inventory
        </div>

        <div class="table-responsive">

            <table>

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Image</th>
                        <th>Product Name</th>
                        <th>Category</th>
                        <th>Price</th>
                        <th>Stock Status</th>
                        <th>Product Status</th>
                        <th>Action</th>
                    </tr>
                </thead>

                <tbody>

                <%
                    try (Connection con = DBConnection.getConnection();
                         PreparedStatement ps = con.prepareStatement(
                             "SELECT * FROM products ORDER BY Product_id DESC");
                         ResultSet rs = ps.executeQuery()) {

                        boolean found = false;

                        while (rs.next()) {

                            found = true;

                            int productId = rs.getInt("Product_id");
                            int quantity = rs.getInt("quantity");

                            String image = rs.getString("image");
                            String status = rs.getString("status");

                            if (image == null || image.trim().isEmpty()) {
                                image = "default.jpg";
                            }

                            if (status == null) {
                                status = "Active";
                            }

                            String imageUrl = ctx + "/images/" + image;

                            boolean inStock = quantity > 0;
                            boolean isActive = "Active".equalsIgnoreCase(status);
                %>

                    <tr>

                        <td><strong>#<%=productId%></strong></td>

                        <td>
                            <img class="product-img"
                                 src="<%=imageUrl%>"
                                 alt="Product Image"
                                 onerror="this.onerror=null;this.src='<%=ctx%>/images/default.jpg';">
                        </td>

                        <td>
                            <strong><%=rs.getString("Product_name")%></strong>
                        </td>

                        <td><%=rs.getString("category")%></td>

                        <td>
                            <strong>&#8377; <%=rs.getBigDecimal("Price")%></strong>
                        </td>

                        <td>
                            <% if (inStock) { %>
                                <span class="stock in-stock">
                                    <%=quantity%> In Stock
                                </span>
                            <% } else { %>
                                <span class="stock out-stock">
                                    Out of Stock
                                </span>
                            <% } %>
                        </td>

                        <td>
                            <% if (isActive) { %>
                                <span class="status status-active">
                                    ● Active
                                </span>
                            <% } else { %>
                                <span class="status status-inactive">
                                    ● Inactive
                                </span>
                            <% } %>
                        </td>

                        <td>

                            <a class="btn edit"
                               href="<%=ctx%>/editProduct.jsp?id=<%=productId%>">
                                Edit
                            </a>

                            <% if (isActive) { %>

                                <a class="btn inactive-btn"
                                   href="<%=ctx%>/ProductStatusServlet?id=<%=productId%>&status=Inactive"
                                   onclick="return confirm('Make this product Inactive?');">
                                    Inactive
                                </a>

                            <% } else { %>

                                <a class="btn active-btn"
                                   href="<%=ctx%>/ProductStatusServlet?id=<%=productId%>&status=Active"
                                   onclick="return confirm('Make this product Active?');">
                                    Active
                                </a>

                            <% } %>

                        </td>

                    </tr>

                <%
                        }

                        if (!found) {
                %>

                    <tr>
                        <td colspan="8" class="empty">
                            No Products Available
                        </td>
                    </tr>

                <%
                        }

                    } catch (Exception e) {
                        application.log("Manage Products Error", e);
                %>

                    <tr>
                        <td colspan="8" style="color:red;padding:25px;">
                            Unable to load products. Please check server logs.
                        </td>
                    </tr>

                <%
                    }
                %>

                </tbody>

            </table>

        </div>

    </div>

</div>

<div class="footer">
    © 2026 E-comerce | Admin Product Management
</div>

</body>
</html>
