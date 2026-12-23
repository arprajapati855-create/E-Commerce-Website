
<%@ page import="java.util.*" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%!
    public String esc(String value) {
        if (value == null) {
            return "-";
        }

        return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    List<Map<String, Object>> feedbackList
            = (List<Map<String, Object>>) request.getAttribute("feedbackList");

    int totalFeedback = request.getAttribute("totalFeedback") == null
            ? 0 : (Integer) request.getAttribute("totalFeedback");

    double averageRating = request.getAttribute("averageRating") == null
            ? 0 : (Double) request.getAttribute("averageRating");

    String msg = request.getParameter("msg");

    String[][] menu = {
        {"Dashboard", "AdminDashboardServlet"},
        {"Products", "ManageProductsServlet"},
        {"Orders", "OrderDashboardServlet"},
        {"Customers", "ManageCustomersServlet"},
        {"Reports", "OrderDashboardServlet"},
        {"Payment", "ManagePaymentServlet"},
        {"Feedback", "ManageFeedbackServlet"},
        {"Logout", "LogoutServlet"}
    };
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Manage Feedback - Admin Panel</title>

        <meta name="viewport" content="width=device-width, initial-scale=1">

        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
              rel="stylesheet">

        <style>
            body {
                margin: 0;
                font-family: Arial, sans-serif;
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
                font-size: 22px;
                margin-bottom: 30px;
            }

            .sidebar a {
                display: block;
                color: rgba(255,255,255,.85);
                padding: 14px 25px;
                text-decoration: none;
                transition: .3s;
            }

            .sidebar a:hover,
            .sidebar a.active {
                background: rgba(255,255,255,.15);
                color: white;
                padding-left: 32px;
            }

            .sidebar a:last-child {
                margin-top: 40px;
                color: #ffb3b3;
            }

            .main {
                margin-left: 220px;
                padding: 30px;
            }

            .page-title {
                color: #172554;
                font-weight: bold;
                font-size: 27px;
            }

            .stat-card {
                background: white;
                padding: 22px;
                border-radius: 12px;
                box-shadow: 0 4px 15px rgba(0,0,0,.06);
                height: 100%;
            }

            .stat-label {
                color: #64748b;
                font-size: 14px;
            }

            .stat-value {
                font-size: 28px;
                font-weight: bold;
                color: #172554;
                margin-top: 8px;
            }

            .content-card {
                background: white;
                padding: 24px;
                border-radius: 12px;
                box-shadow: 0 4px 15px rgba(0,0,0,.06);
            }

            .table thead th {
                background: #1e90ff;
                color: white;
                padding: 14px;
                white-space: nowrap;
                font-size: 13px;
            }

            .table td {
                padding: 13px;
                vertical-align: middle;
                font-size: 14px;
            }

            .stars {
                color: #f5b301;
                font-size: 19px;
                white-space: nowrap;
            }

            .delete-btn {
                background: #dc3545;
                color: white;
                border: none;
                padding: 7px 13px;
                border-radius: 6px;
                font-size: 13px;
            }

            .delete-btn:hover {
                background: #b02a37;
            }

            .message-box {
                padding: 12px;
                border-radius: 7px;
                margin-bottom: 18px;
            }

            @media(max-width: 850px) {
                .sidebar {
                    width: 100%;
                    height: auto;
                    position: relative;
                }

                .main {
                    margin-left: 0;
                    padding: 18px;
                }
            }
        </style>
    </head>

    <body>

        <!-- SIDEBAR -->
        <div class="sidebar">

            <h2>ADMIN PANEL</h2>

            <% for (String[] item : menu) {%>

            <a href="<%=ctx%>/<%=item[1]%>"
               class="<%=item[0].equals("Feedback") ? "active" : ""%>">

                <%=item[0]%>

            </a>

            <% } %>

        </div>


        <!-- MAIN CONTENT -->
        <div class="main">

            <div class="mb-4">
                <h2 class="page-title">Manage Feedback</h2>
                <p class="text-secondary">
                    View and manage customer reviews and ratings.
                </p>
            </div>


            <!-- SUCCESS / ERROR MESSAGE -->
            <% if ("deleted".equals(msg)) { %>

            <div class="alert alert-success">
                Feedback deleted successfully!
            </div>

            <% } else if ("notfound".equals(msg)) { %>

            <div class="alert alert-warning">
                Feedback record not found.
            </div>

            <% } else if ("error".equals(msg)) { %>

            <div class="alert alert-danger">
                Unable to delete feedback. Please try again.
            </div>

            <% }%>


            <!-- SUMMARY CARDS -->
            <div class="row g-3 mb-4">

                <div class="col-md-6">

                    <div class="stat-card">
                        <div class="stat-label">Total Feedback</div>

                        <div class="stat-value">
                            <%=totalFeedback%>
                        </div>
                    </div>

                </div>


                <div class="col-md-6">

                    <div class="stat-card">
                        <div class="stat-label">Average Customer Rating</div>

                        <div class="stat-value text-warning">
                            <%=String.format(Locale.US, "%.1f", averageRating)%> / 5 ⭐
                        </div>
                    </div>

                </div>

            </div>


            <!-- FEEDBACK TABLE -->
            <div class="content-card">

                <h5 class="fw-bold mb-4">
                    All Feedback Records
                </h5>

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>User Name</th>
                                <th>Rating</th>
                                <th>Comment</th>
                                <th>Date</th>
                                <th>Action</th>
                            </tr>
                        </thead>

                        <tbody>

                            <% if (feedbackList != null && !feedbackList.isEmpty()) {

                                    for (Map<String, Object> f : feedbackList) {

                                        int rating = (Integer) f.get("rating");

                                        Timestamp date
                                                = (Timestamp) f.get("date");

                                        String customerName
                                                = (String) f.get("name");

                                        String comment
                                                = (String) f.get("comment");
                            %>

                            <tr>

                                <td>
                                    #<%=f.get("id")%>
                                </td>

                                <td class="fw-semibold">
                                    <%=esc(customerName)%>
                                </td>

                                <td>
                                    <span class="stars">
                                        <%= "★".repeat(rating)%>
                                    </span>

                                    <span style="color:#ccc;">
                                        <%= "★".repeat(5 - rating)%>
                                    </span>
                                </td>

                                <td style="min-width:200px;">
                                    <%=esc(comment)%>
                                </td>

                                <td style="white-space:nowrap;">
                                    <%=date == null ? "-" : date.toString()%>
                                </td>

                                <td>

                                    <form action="<%=ctx%>/ManageFeedbackServlet"
                                          method="post"
                                          onsubmit="return confirm('Are you sure you want to delete this feedback?');">

                                        <input type="hidden"
                                               name="feedbackId"
                                               value="<%=f.get("id")%>">

                                        <button type="submit" class="delete-btn">
                                            Delete
                                        </button>

                                    </form>

                                </td>

                            </tr>

                            <%
                                }

                            } else {
                            %>

                            <tr>
                                <td colspan="6"
                                    class="text-center text-secondary py-5">

                                    <h5>No Feedback Found</h5>

                                    <p class="mb-0">
                                        Customer feedback records will appear here.
                                    </p>

                                </td>
                            </tr>

                            <% }%>

                        </tbody>

                    </table>

                </div>

            </div>

        </div>

    </body>
</html>
