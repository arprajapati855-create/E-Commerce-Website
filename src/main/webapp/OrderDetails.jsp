
<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>

<%
    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Map<String, Object> order
            = (Map<String, Object>) request.getAttribute("order");

    List<Map<String, Object>> items
            = (List<Map<String, Object>>) request.getAttribute("items");

    String ctx = request.getContextPath();

    if (order == null) {
        response.sendRedirect(ctx + "/OrderDashboardServlet");
        return;
    }
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Order Details</title>

        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
              rel="stylesheet">

        <style>
            body {
                background:#f3f5fa;
                font-family:Arial,sans-serif;
            }
            .main {
                margin-left:250px;
                padding:30px;
            }
            .sidebar {
                width:250px;
                min-height:100vh;
                position:fixed;
                background:linear-gradient(180deg,#7200d8,#2875ff);
                color:white;
                padding-top:25px;
            }
            .sidebar h2 {
                padding:10px 25px 30px;
            }
            .sidebar a {
                display:block;
                padding:15px 25px;
                color:white;
                text-decoration:none;
            }
            .sidebar a:hover {
                background:rgba(255,255,255,.25);
            }
            .content-box {
                background:white;
                padding:25px;
                border-radius:12px;
                box-shadow:0 2px 10px #ddd;
                margin-bottom:25px;
            }
            .info {
                padding:12px;
                background:#f7f8fc;
                border-radius:8px;
                margin-bottom:12px;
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
            <a href="<%=ctx%>/AdminDashboardServlet">Dashboard</a>
            <a href="<%=ctx%>/ManageProductsServlet">Products</a>
            <a href="<%=ctx%>/OrderDashboardServlet">Orders</a>
            <a href="<%=ctx%>/ManageCustomersServlet">Customers</a>
            <a href="<%=ctx%>/AdminReportsServlet">Reports</a>
            <a href="<%=request.getContextPath()%>/ManagePaymentServlet">Payment</a>
            <a href="<%=request.getContextPath()%>/ManageFeedbackServlet">Feedback</a>
            <a href="<%=ctx%>/LogoutServlet">Logout</a>
        </div>

        <div class="main">

            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h2 class="fw-bold">Order Details</h2>
                    <p class="text-muted">Customer and Product Information</p>
                </div>

                <a href="<%=ctx%>/OrderDashboardServlet"
                   class="btn btn-primary">Back to Dashboard</a>
            </div>

            <div class="content-box">

                <h4 class="fw-bold mb-3">Customer Information</h4>

                <div class="row">
                    <div class="col-md-6">
                        <div class="info">
                            <b>Order ID:</b> #<%=order.get("orderId")%>
                        </div>
                        <div class="info">
                            <b>Customer Name:</b> <%=order.get("name")%>
                        </div>
                        <div class="info">
                            <b>Email:</b> <%=order.get("email")%>
                        </div>
                    </div>

                    <div class="col-md-6">
                        <div class="info">
                            <b>Mobile:</b> <%=order.get("mobile")%>
                        </div>
                        <div class="info">
                            <b>Address:</b> <%=order.get("address")%>
                        </div>
                        <div class="info">
                            <b>Order Date:</b> <%=order.get("date")%>
                        </div>
                    </div>
                </div>

                <div class="info">
                    <b>Order Status:</b>
                    <span class="badge bg-primary">
                        <%=order.get("status")%>
                    </span>
                </div>

            </div>

            <div class="content-box">

                <h4 class="fw-bold mb-4">Product Details</h4>

                <div class="table-responsive">

                    <table class="table table-bordered table-hover text-center">

                        <thead class="table-primary">
                            <tr>
                                <th>Product Name</th>
                                <th>Price</th>
                                <th>Quantity</th>
                                <th>Subtotal</th>
                            </tr>
                        </thead>

                        <tbody>

                            <%
                                if (items != null && !items.isEmpty()) {
                                    for (Map<String, Object> item : items) {
                            %>

                            <tr>
                                <td><%=item.get("productName")%></td>
                                <td>₹<%=item.get("price")%></td>
                                <td><%=item.get("quantity")%></td>
                                <td class="text-success fw-bold">
                                    ₹<%=item.get("subtotal")%>
                                </td>
                            </tr>

                            <%
                                }
                            } else {
                            %>

                            <tr>
                                <td colspan="4" class="text-danger">
                                    No Product Details Available
                                </td>
                            </tr>

                            <% }%>

                        </tbody>

                    </table>

                </div>

                <div class="text-end">
                    <h4 class="fw-bold text-success">
                        Total Amount: ₹<%=order.get("totalAmount")%>
                    </h4>
                </div>

            </div>

        </div>

    </body>
</html>
