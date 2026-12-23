
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    List<Map<String, Object>> customers
            = (List<Map<String, Object>>) request.getAttribute("customers");

    int total = request.getAttribute("totalCustomers") == null ? 0
            : (Integer) request.getAttribute("totalCustomers");

    int active = request.getAttribute("activeCustomers") == null ? 0
            : (Integer) request.getAttribute("activeCustomers");

    int inactive = request.getAttribute("inactiveCustomers") == null ? 0
            : (Integer) request.getAttribute("inactiveCustomers");

    String search = request.getAttribute("search") == null ? ""
            : (String) request.getAttribute("search");

    if (customers == null) {
        customers = new ArrayList<>();
    }
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Manage Customers | Admin Panel</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">

        <style>
            * {
                margin:0;
                padding:0;
                box-sizing:border-box;
            }

            body {
                font-family:Arial,sans-serif;
                background:#f2f4f8;
                color:#222;
            }

            .sidebar {
                width:250px;
                height:100vh;
                position:fixed;
                background:linear-gradient(180deg,#7014d5,#286cf0);
                color:white;
                padding-top:30px;
            }

            .logo {
                text-align:center;
                font-size:25px;
                font-weight:bold;
                margin-bottom:40px;
            }

            .sidebar a {
                display:block;
                padding:17px 28px;
                color:white;
                text-decoration:none;
                font-size:16px;
            }

            .sidebar a:hover,.sidebar a.active {
                background:rgba(255,255,255,.2);
                border-left:5px solid white;
            }

            .main {
                margin-left:250px;
                padding:30px;
            }

            .header {
                background:white;
                padding:25px;
                border-radius:12px;
                display:flex;
                justify-content:space-between;
                align-items:center;
                flex-wrap:wrap;
                gap:15px;
                margin-bottom:25px;
                box-shadow:0 3px 10px #ddd;
            }

            .header h1 {
                font-size:28px;
            }

            .header-actions {
                display:flex;
                gap:10px;
                flex-wrap:wrap;
            }

            .header-btn {
                padding:12px 18px;
                border-radius:7px;
                text-decoration:none;
                color:white;
                font-weight:bold;
            }

            .back {
                background:#286cf0;
            }

            .logout {
                background:#dc3545;
            }

            .stats {
                display:grid;
                grid-template-columns:repeat(3,1fr);
                gap:20px;
                margin-bottom:25px;
            }

            .card {
                background:white;
                padding:28px;
                border-radius:12px;
                box-shadow:0 3px 10px #ddd;
                border-left:5px solid #286cf0;
            }

            .card h2 {
                font-size:30px;
                margin-bottom:10px;
            }

            .card p {
                color:#777;
                font-size:16px;
            }

            .green {
                border-color:#18a558;
            }

            .red {
                border-color:#dc3545;
            }

            .table-box {
                background:white;
                padding:25px;
                border-radius:12px;
                box-shadow:0 3px 10px #ddd;
            }

            .table-heading {
                font-size:23px;
                margin-bottom:20px;
            }

            .search-form {
                display:flex;
                gap:10px;
                margin-bottom:22px;
            }

            .search-form input {
                padding:12px;
                width:300px;
                max-width:100%;
                border:1px solid #ccc;
                border-radius:6px;
                font-size:15px;
            }

            .search-form button {
                background:#286cf0;
                color:white;
                border:0;
                padding:12px 22px;
                border-radius:6px;
                cursor:pointer;
            }

            .search-form a {
                background:#777;
                color:white;
                text-decoration:none;
                padding:12px 18px;
                border-radius:6px;
            }

            .table-responsive {
                overflow-x:auto;
            }

            table {
                width:100%;
                min-width:950px;
                border-collapse:collapse;
            }

            th {
                background:#286cf0;
                color:white;
                padding:16px 12px;
            }

            td {
                text-align:center;
                padding:16px 10px;
                border-bottom:1px solid #eee;
                font-size:14px;
            }

            tr:hover {
                background:#f7f9ff;
            }

            .badge {
                padding:8px 13px;
                border-radius:20px;
                color:white;
                font-size:12px;
                font-weight:bold;
            }

            .active-status {
                background:#18a558;
            }

            .inactive-status {
                background:#dc3545;
            }

            .action-btn {
                border:0;
                padding:9px 13px;
                border-radius:6px;
                color:white;
                cursor:pointer;
                font-weight:bold;
            }

            .activate {
                background:#18a558;
            }

            .deactivate {
                background:#dc3545;
            }

            .empty {
                padding:30px;
                color:#777;
            }

            @media(max-width:900px) {
                .sidebar {
                    width:100%;
                    height:auto;
                    position:relative;
                }

                .sidebar a {
                    display:inline-block;
                    padding:12px;
                }

                .logo {
                    margin-bottom:10px;
                }

                .main {
                    margin-left:0;
                    padding:15px;
                }

                .stats {
                    grid-template-columns:1fr;
                }
            }
        </style>
    </head>

    <body>

        <div class="sidebar">

            <div class="logo">ADMIN PANEL</div>

            <a href="<%=ctx%>/AdminDashboardServlet">Dashboard</a>
            <a href="<%=ctx%>/ManageProductsServlet">Products</a>
            <a href="<%=ctx%>/OrderDashboardServlet">Orders</a>
            <a href="<%=ctx%>/ManageCustomersServlet" class="active">Customers</a>
            <a href="<%=request.getContextPath()%>/ReportServlet">Reports</a>
            <a href="<%=request.getContextPath()%>/ManagePaymentServlet">Payment</a>
            <a href="<%=request.getContextPath()%>/ManageFeedbackServlet">Feedback</a>
            <a href="<%=ctx%>/LogoutServlet">Logout</a>

        </div>

        <div class="main">

            <div class="header">

                <h1>Manage Customers</h1>

                <div class="header-actions">

                    <a href="<%=ctx%>/LogoutServlet"
                       class="header-btn logout">
                        Logout
                    </a>

                </div>

            </div>

            <div class="stats">

                <div class="card">
                    <h2><%=total%></h2>
                    <p>Total Customers</p>
                </div>

                <div class="card green">
                    <h2><%=active%></h2>
                    <p>Active Customers</p>
                </div>

                <div class="card red">
                    <h2><%=inactive%></h2>
                    <p>Inactive Customers</p>
                </div>

            </div>

            <div class="table-box">

                <h2 class="table-heading">Customer Information</h2>

                <form class="search-form"
                      action="<%=ctx%>/ManageCustomersServlet"
                      method="get">

                    <input type="text"
                           name="search"
                           placeholder="Search Name, Email or Mobile"
                           value="<%=search%>">

                    <button type="submit">Search</button>

                    <a href="<%=ctx%>/ManageCustomersServlet">Reset</a>

                </form>

                <div class="table-responsive">

                    <table>

                        <tr>
                            <th>Customer ID</th>
                            <th>Name</th>
                            <th>Mobile</th>
                            <th>Email</th>
                            <th>Address</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>

                        <%
                            if (customers.isEmpty()) {
                        %>

                        <tr>
                            <td colspan="7" class="empty">
                                No Customers Found
                            </td>
                        </tr>

                        <%
                        } else {

                            for (Map<String, Object> c : customers) {

                                int id = (Integer) c.get("id");

                                String status = (String) c.get("status");

                                if (status == null || status.trim().isEmpty()) {
                                    status = "Inactive";
                                }

                                boolean isActive
                                        = status.equalsIgnoreCase("Active");
                        %>

                        <tr>

                            <td>#<%=id%></td>

                            <td><%=c.get("name") == null ? "" : c.get("name")%></td>

                            <td><%=c.get("mobile") == null ? "" : c.get("mobile")%></td>

                            <td><%=c.get("email") == null ? "" : c.get("email")%></td>

                            <td><%=c.get("address") == null ? "" : c.get("address")%></td>

                            <td>
                                <span class="badge <%=isActive ? "active-status" : "inactive-status"%>">
                                    <%=status.toUpperCase()%>
                                </span>
                            </td>

                            <td>

                                <form action="<%=ctx%>/ManageCustomerStatusServlet"
                                      method="post"
                                      onsubmit="return confirm('Are you sure you want to change customer status?');">

                                    <input type="hidden"
                                           name="customerId"
                                           value="<%=id%>">

                                    <input type="hidden"
                                           name="status"
                                           value="<%=isActive ? "Inactive" : "Active"%>">

                                    <button type="submit"
                                            class="action-btn <%=isActive ? "deactivate" : "activate"%>">

                                        <%=isActive ? "Deactivate" : "Activate"%>

                                    </button>

                                </form>

                            </td>

                        </tr>

                        <%
                                }
                            }
                        %>

                    </table>

                </div>

            </div>

        </div>

    </body>
</html>
