
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="java.text.NumberFormat"%>

<%!
    public String safe(Object value) {
        if (value == null) {
            return "-";
        }

        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String ctx = request.getContextPath();

    List<Map<String, Object>> payments
            = (List<Map<String, Object>>) request.getAttribute("payments");

    if (payments == null) {
        payments = new ArrayList<>();
    }

    NumberFormat currency
            = NumberFormat.getNumberInstance(new Locale("en", "IN"));

    currency.setMinimumFractionDigits(2);
    currency.setMaximumFractionDigits(2);

    String msg = request.getParameter("msg");
%>

<!DOCTYPE html>
<html lang="en">

    <head>
        <meta charset="UTF-8">
        <title>Manage Payments | Admin</title>

        <style>
            * {
                box-sizing: border-box;
            }

            body {
                margin: 0;
                font-family: 'Segoe UI', Arial, sans-serif;
                background: #f4f6f9;
            }

            .sidebar {
                width: 220px;
                height: 100vh;
                background: linear-gradient(#6a11cb, #2575fc);
                position: fixed;
                top: 0;
                left: 0;
                color: white;
                padding-top: 20px;
            }

            .sidebar h2 {
                text-align: center;
                font-size: 1.2rem;
                margin-bottom: 30px;
                text-transform: uppercase;
            }

            .sidebar a {
                display: block;
                color: rgba(255,255,255,0.8);
                padding: 15px 25px;
                text-decoration: none;
                transition: 0.3s;
            }

            .sidebar a:hover,
            .sidebar a.active {
                background: rgba(255,255,255,0.2);
                color: white;
                padding-left: 35px;
            }

            .main {
                margin-left: 220px;
                padding: 30px;
            }

            .card {
                background: white;
                padding: 25px;
                border-radius: 12px;
                box-shadow: 0 5px 15px rgba(0,0,0,0.1);
                overflow-x: auto;
            }

            .card h2 {
                margin-top: 0;
                color: #333;
            }

            .description {
                color: #666;
                font-size: 14px;
            }

            table {
                width: 100%;
                border-collapse: collapse;
                margin-top: 20px;
                min-width: 1050px;
            }

            th, td {
                padding: 15px;
                border-bottom: 1px solid #eee;
                text-align: center;
                font-size: 14px;
            }

            th {
                background: #f8f9fa;
                color: #333;
            }

            .badge {
                display: inline-block;
                padding: 5px 12px;
                border-radius: 20px;
                font-size: 11px;
                font-weight: bold;
                text-transform: uppercase;
            }

            .paid {
                background: #2ed573;
                color: white;
            }

            .pending {
                background: #ffa502;
                color: white;
            }

            .other {
                background: #2575fc;
                color: white;
            }

            .btn {
                background: #2575fc;
                color: white;
                border: none;
                padding: 8px 15px;
                border-radius: 6px;
                cursor: pointer;
                font-weight: bold;
            }

            .btn:hover {
                background: #6a11cb;
            }

            select {
                padding: 7px;
                border-radius: 5px;
                border: 1px solid #ddd;
                outline: none;
                font-size: 13px;
                background: #fff;
            }

            .action-cell {
                display: flex;
                gap: 8px;
                justify-content: center;
                align-items: center;
            }

            code {
                background: #eef1f7;
                padding: 4px 8px;
                border-radius: 4px;
                color: #d63384;
            }

            .success-message {
                background: #d4edda;
                color: #155724;
                padding: 12px;
                border-radius: 6px;
                margin-bottom: 15px;
            }

            .empty {
                padding: 25px;
                color: #777;
            }

            @media(max-width: 768px) {
                .sidebar {
                    width: 170px;
                }

                .main {
                    margin-left: 170px;
                    padding: 15px;
                }
            }
        </style>
    </head>

    <body>

        <div class="sidebar">
            <h2>Admin Panel</h2>

            <a href="<%=ctx%>/adminDashboard.jsp">Dashboard</a>
            <a href="<%=ctx%>/manageProducts.jsp">Products</a>
            <a href="<%=ctx%>/OrderDashboardServlet" class="active">Orders</a>
            <a href="<%=ctx%>/ManageCustomersServlet">Customers</a>
            <a href="<%=ctx%>/ReportServlet">Reports</a>
            <a href="<%=request.getContextPath()%>/ManagePaymentServlet">Payment</a>
            <a href="<%=request.getContextPath()%>/ManageFeedbackServlet">Feedback</a>
            <a href="<%=ctx%>/LogoutServlet">Logout</a>
        </div>

        <div class="main">

            <div class="card">

                <h2>Manage Payments</h2>

                <p class="description">
                    Update transaction and order statuses simultaneously.
                </p>

                <% if ("success".equals(msg)) { %>
                <div class="success-message">
                    Status Updated Successfully!
                </div>
                <% } %>

                <table>

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Order</th>
                            <th>UPI ID</th>
                            <th>Amount</th>
                            <th>Payment</th>
                            <th>Order Status</th>
                            <th>Date</th>
                            <th>Update Action</th>
                        </tr>
                    </thead>

                    <tbody>

                        <% if (payments.isEmpty()) { %>

                        <tr>
                            <td colspan="8" class="empty">
                                No Payment Records Found
                            </td>
                        </tr>

                        <% } else {
                            for (Map<String, Object> p : payments) {

                                String currentPayment
                                        = String.valueOf(p.get("paymentStatus"));

                                String currentOrder
                                        = String.valueOf(p.get("orderStatus"));

                                String paymentClass
                                        = "Paid".equalsIgnoreCase(currentPayment)
                                        ? "paid" : "pending";
                        %>

                        <tr>

                            <td><%=p.get("paymentId")%></td>

                            <td>
                                <b>#<%=p.get("orderId")%></b>
                            </td>

                            <td>
                                <code><%=safe(p.get("upiId"))%></code>
                            </td>

                            <td>
                                &#8377;<%=currency.format(
                                    ((Number) p.get("amount")).doubleValue())%>
                            </td>

                            <td>
                                <span class="badge <%=paymentClass%>">
                                    <%=safe(currentPayment)%>
                                </span>
                            </td>

                            <td>
                                <b><%=safe(currentOrder)%></b>
                            </td>

                            <td>
                                <%=safe(p.get("paymentDate"))%>
                            </td>

                            <td>

                                <form method="POST"
                                      action="<%=ctx%>/ManagePaymentServlet"
                                      class="action-cell">

                                    <input type="hidden"
                                           name="payment_id"
                                           value="<%=p.get("paymentId")%>">

                                    <select name="p_status" required>

                                        <option value="Pending"
                                                <%= "Pending".equalsIgnoreCase(currentPayment)
                                                ? "selected" : ""%>>
                                            Pending
                                        </option>

                                        <option value="Paid"
                                                <%= "Paid".equalsIgnoreCase(currentPayment)
                                                ? "selected" : ""%>>
                                            Paid
                                        </option>

                                    </select>

                                    <select name="o_status" required>

                                        <option value="Pending"
                                                <%= "Pending".equalsIgnoreCase(currentOrder)
                                                ? "selected" : ""%>>
                                            Pending
                                        </option>

                                        <option value="Confirmed"
                                                <%= "Confirmed".equalsIgnoreCase(currentOrder)
                                                ? "selected" : ""%>>
                                            Confirmed
                                        </option>

                                        <option value="Shipped"
                                                <%= "Shipped".equalsIgnoreCase(currentOrder)
                                                ? "selected" : ""%>>
                                            Shipped
                                        </option>

                                        <option value="Delivered"
                                                <%= "Delivered".equalsIgnoreCase(currentOrder)
                                                ? "selected" : ""%>>
                                            Delivered
                                        </option>

                                    </select>

                                    <button type="submit" class="btn">
                                        Save
                                    </button>

                                </form>

                            </td>

                        </tr>

                        <%  }
                    }%>

                    </tbody>

                </table>

            </div>

        </div>

    </body>
</html>
