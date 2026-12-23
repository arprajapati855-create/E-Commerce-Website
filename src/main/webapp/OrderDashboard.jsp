
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>

<%
if(session.getAttribute("userId") == null ||
   !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
    response.sendRedirect("login.jsp");
    return;
}

int total = request.getAttribute("totalOrders") == null ? 0 :
    ((Number)request.getAttribute("totalOrders")).intValue();

int delivered = request.getAttribute("deliveredOrders") == null ? 0 :
    ((Number)request.getAttribute("deliveredOrders")).intValue();

int pending = request.getAttribute("pendingOrders") == null ? 0 :
    ((Number)request.getAttribute("pendingOrders")).intValue();

int cancelled = request.getAttribute("cancelledOrders") == null ? 0 :
    ((Number)request.getAttribute("cancelledOrders")).intValue();

List<Map<String,Object>> orders =
    (List<Map<String,Object>>)request.getAttribute("orders");

String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Order Dashboard</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
rel="stylesheet">

<style>
body {
    margin:0;
    background:#f3f5fa;
    font-family:Arial;
}

.sidebar {
    width:250px;
    min-height:100vh;
    background:linear-gradient(180deg,#7200d8,#2875ff);
    position:fixed;
    color:white;
    padding-top:30px;
}

.sidebar h2 {
    padding:10px 25px 30px;
    font-weight:bold;
}

.sidebar a {
    display:block;
    padding:16px 30px;
    color:white;
    text-decoration:none;
    font-size:17px;
}

.sidebar a:hover,.sidebar .active {
    background:rgba(255,255,255,.25);
}

.main {
    margin-left:250px;
    padding:30px;
}

.topbar {
    background:white;
    padding:22px;
    border-radius:12px;
    margin-bottom:25px;
    box-shadow:0 2px 10px #ddd;
}

.stat-card {
    background:white;
    padding:25px;
    border-radius:12px;
    box-shadow:0 2px 10px #ddd;
    border-left:5px solid #2875ff;
    height:100%;
}

.stat-card h6 {
    color:#777;
    font-weight:bold;
}

.stat-card h2 {
    font-weight:bold;
    margin-top:12px;
}

.stat-card.purple {border-color:#7200d8;}
.stat-card.green {border-color:#16a05a;}
.stat-card.orange {border-color:#f0a000;}
.stat-card.red {border-color:#e63946;}

.box {
    background:white;
    padding:25px;
    border-radius:12px;
    box-shadow:0 2px 10px #ddd;
    margin-top:25px;
}

.table th,.table td {
    text-align:center;
    padding:16px;
    vertical-align:middle;
}

@media(max-width:768px) {
    .sidebar {
        width:100%;
        min-height:auto;
        position:relative;
    }
    .main {
        margin-left:0;
        padding:15px;
    }
}
</style>
</head>

<body>

<div class="sidebar">

    <h2>Admin Panel</h2>

    <a href="<%=ctx%>/adminDashboard.jsp">Dashboard</a>

    <a href="<%=ctx%>/ManageProductsServlet">Products</a>

    <a href="<%=ctx%>/OrderDashboardServlet" class="active">Orders</a>

    <a href="<%=ctx%>/ManageCustomersServlet">Customers</a>

    <a href="<%=request.getContextPath()%>/ReportServlet">Reports</a>
    
     <a href="<%=request.getContextPath()%>/ManagePaymentServlet">Payment</a>
     <a href="<%=request.getContextPath()%>/ManageFeedbackServlet">Feedback</a>
    <a href="<%=ctx%>/LogoutServlet">Logout</a>

</div>

<div class="main">

<div class="topbar d-flex justify-content-between align-items-center flex-wrap gap-2">

<div>
<h2 class="fw-bold mb-1">Order Dashboard</h2>
<p class="text-muted mb-0">Order Management Overview</p>
</div>

<a href="<%=ctx%>/ManageOrdersServlet"
class="btn btn-primary px-4">Manage All Orders</a>

</div>

<div class="row g-4">

<div class="col-md-6 col-xl-3">
<div class="stat-card purple">
<h6>Total Orders</h6>
<h2><%=total%></h2>
</div>
</div>

<div class="col-md-6 col-xl-3">
<div class="stat-card green">
<h6>Delivered Orders</h6>
<h2><%=delivered%></h2>
</div>
</div>

<div class="col-md-6 col-xl-3">
<div class="stat-card orange">
<h6>Pending Orders</h6>
<h2><%=pending%></h2>
</div>
</div>

<div class="col-md-6 col-xl-3">
<div class="stat-card red">
<h6>Cancelled Orders</h6>
<h2><%=cancelled%></h2>
</div>
</div>

</div>

<div class="box">

<h4 class="fw-bold mb-4">Recent Orders</h4>

<div class="table-responsive">

<table class="table table-hover">

<thead class="table-primary">
<tr>
<th>Order ID</th>
<th>Customer</th>
<th>Amount</th>
<th>Status</th>
<th>Date</th>
<th>Action</th>
</tr>
</thead>

<tbody>

<%
if(orders != null && !orders.isEmpty()) {
    for(Map<String,Object> o : orders) {

        int id = ((Number)o.get("orderId")).intValue();
        String status = o.get("status") == null ?
            "Pending" : String.valueOf(o.get("status"));
%>

<tr>

<td>#<%=id%></td>

<td><%=o.get("customer") == null ?
"Unknown" : o.get("customer")%></td>

<td class="text-success fw-bold">
&#8377;<%=o.get("amount")%>
</td>

<td><%=status%></td>

<td><%=o.get("date")%></td>

<td>
<a href="<%=ctx%>/OrderDetailsServlet?orderId=<%=id%>"
class="btn btn-sm btn-primary">View Details</a>
</td>

</tr>

<% } } else { %>

<tr>
<td colspan="6" class="text-danger">No Orders Available</td>
</tr>

<% } %>

</tbody>
</table>

</div>
</div>

</div>
</body>
</html>
