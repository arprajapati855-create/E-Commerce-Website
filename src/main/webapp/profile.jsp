
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="com.ecomerce.config.DBConnection"%>

<%!
    public String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    int userId = (Integer) session.getAttribute("userId");

    String name = "";
    String mobile = "";
    String address = "";
    String email = "";

    try (Connection con = DBConnection.getConnection()) {

        if (con == null) {
            throw new Exception("Database connection failed");
        }

        String sql = "SELECT name, mobile, address, email FROM users WHERE user_id=?";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    name = rs.getString("name");
                    mobile = rs.getString("mobile");
                    address = rs.getString("address");
                    email = rs.getString("email");
                } else {
                    response.sendRedirect(ctx + "/LogoutServlet");
                    return;
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
    }

    String msg = request.getParameter("msg");
%>

<!DOCTYPE html>
<html>
<head>

    <title>User Profile</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(rgba(0,0,0,0.6), rgba(0,0,0,0.6));
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .profile-box {
            background: #fff;
            width: 420px;
            max-width: 100%;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.2);
        }

        .profile-box h2 {
            text-align: center;
            margin-bottom: 20px;
            color: #333;
        }

        .form-group {
            margin-bottom: 14px;
        }

        label {
            font-size: 14px;
            font-weight: 600;
            display: block;
            margin-bottom: 5px;
            color: #555;
        }

        input, textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 6px;
            font-size: 14px;
        }

        input:focus, textarea:focus {
            border-color: #007bff;
            outline: none;
        }

        textarea {
            resize: none;
            height: 70px;
        }

        button {
            width: 100%;
            padding: 12px;
            background: #007bff;
            color: white;
            font-size: 16px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            margin-top: 10px;
        }

        button:hover {
            background: #0056b3;
        }

        .msg {
            text-align: center;
            padding: 10px;
            background: #e8f5e9;
            color: #2e7d32;
            border-radius: 6px;
            margin-bottom: 15px;
            font-weight: 600;
        }

        .error {
            color: red;
            font-size: 13px;
        }

    </style>

</head>

<body>

<div class="profile-box">

    <h2>My Profile</h2>

    <% if ("updated".equals(msg)) { %>
        <div class="msg">Profile Updated Successfully!</div>
    <% } else if ("error".equals(msg)) { %>
        <div class="error">Unable to update profile. Please try again.</div>
    <% } else if ("invalid".equals(msg)) { %>
        <div class="error">Please enter valid profile details.</div>
    <% } %>

    <form method="POST"
          action="<%=ctx%>/UpdateProfileServlet"
          onsubmit="return validateForm()">

        <div class="form-group">
            <label>User Name</label>
            <input type="text" name="name" id="name"
                   value="<%=esc(name)%>" required>
            <span class="error"></span>
        </div>

        <div class="form-group">
            <label>Mobile</label>
            <input type="text" name="mobile" id="mobile"
                   value="<%=esc(mobile)%>" maxlength="10" required>
            <span class="error"></span>
        </div>

        <div class="form-group">
            <label>Address</label>
            <textarea name="address" id="address" required><%=esc(address)%></textarea>
            <span class="error"></span>
        </div>

        <div class="form-group">
            <label>Email</label>
            <input type="email" name="email" id="email"
                   value="<%=esc(email)%>" required>
            <span class="error"></span>
        </div>

        <div class="form-group">
            <label>New Password</label>
            <input type="password" name="password" id="password"
                   placeholder="Leave blank to keep old password">
            <span class="error"></span>
        </div>

        <button type="submit">Update Profile</button>

    </form>

</div>

<script>

function validateForm() {

    let name = document.getElementById("name");
    let mobile = document.getElementById("mobile");
    let email = document.getElementById("email");
    let pass = document.getElementById("password");

    let valid = true;

    document.querySelectorAll(".error").forEach(function(document) {
        document.innerHTML = "";
    });

    let emailPattern = /^[^ ]+@[^ ]+\.[a-zA-Z]{2,}$/;
    let mobilePattern = /^[0-9]{10}$/;

    if (name.value.trim() === "") {
        name.nextElementSibling.innerHTML = "Name is required";
        valid = false;
    }

    if (!mobilePattern.test(mobile.value)) {
        mobile.nextElementSibling.innerHTML = "Enter valid 10 digit mobile";
        valid = false;
    }

    if (!emailPattern.test(email.value)) {
        email.nextElementSibling.innerHTML = "Invalid email";
        valid = false;
    }

    if (pass.value !== "" && pass.value.length < 6) {
        pass.nextElementSibling.innerHTML = "Password must be 6+ characters";
        valid = false;
    }

    return valid;
}

</script>

</body>
</html>
