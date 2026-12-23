
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
    <title>E-Comerce - Login</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 20px;
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #dcecff, #a8d0ff);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .login-box {
            width: 100%;
            max-width: 420px;
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 5px 25px rgba(0,0,0,0.15);
        }

        .header {
            text-align: center;
            color: #164b91;
            margin-bottom: 25px;
        }

        .header h1 {
            margin-bottom: 8px;
        }

        h2 {
            text-align: center;
            background: #164b91;
            color: white;
            padding: 13px;
            border-radius: 7px;
        }

        label {
            display: block;
            font-weight: bold;
            margin: 18px 0 8px;
        }

        input {
            width: 100%;
            padding: 13px;
            border: 1px solid #bbb;
            border-radius: 6px;
            font-size: 16px;
        }

        input:focus {
            outline: none;
            border: 2px solid #2878df;
        }

        button {
            width: 100%;
            padding: 14px;
            margin-top: 25px;
            background: #0750b5;
            color: white;
            border: none;
            border-radius: 7px;
            font-size: 18px;
            cursor: pointer;
        }

        button:hover {
            background: #003b8c;
        }

        .links {
            text-align: center;
            margin-top: 22px;
        }

        a {
            color: #0645ad;
            font-weight: bold;
            text-decoration: none;
        }

        a:hover {
            text-decoration: underline;
        }
    </style>
</head>

<body>

    <div class="login-box">

        <div class="header">
            <h1>🛒 E-Comerce</h1>
            <p>Welcome Back!</p>
        </div>

        <h2>User Login</h2>

        <form action="<%=ctx%>/LoginServlet" method="post">

            <label>Email:</label>
            <input type="email" name="email"
                   placeholder="Enter your email" required>

            <label>Password:</label>
            <input type="password" name="password"
                   placeholder="Enter your password" required>

            <button type="submit">Login</button>

        </form>

        <div class="links">
            <p>
                New User?
                <a href="<%=ctx%>/register.jsp">Register Here</a>
            </p>

            <p>
                <a href="<%=ctx%>/index.jsp">Back to Home</a>
            </p>
        </div>

    </div>

</body>
</html>
