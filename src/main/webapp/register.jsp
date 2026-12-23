
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>E-comerce - Registration</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 30px 15px;
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #dcecff, #a8d0ff);
        }

        .container {
            width: 100%;
            max-width: 650px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 5px 25px rgba(0,0,0,0.15);
        }

        .header {
            text-align: center;
            color: #123c78;
            border-bottom: 3px solid #2878df;
            padding-bottom: 20px;
            margin-bottom: 25px;
        }

        .header h1 {
            margin: 0;
            font-size: 35px;
        }

        .header p {
            margin: 8px 0 0;
            font-size: 18px;
            color: #555;
        }

        h2 {
            background: #164b91;
            color: white;
            text-align: center;
            padding: 15px;
            border-radius: 8px;
            margin-top: 0;
        }

        .form-group {
            margin-bottom: 18px;
        }

        label {
            display: block;
            font-weight: bold;
            margin-bottom: 8px;
            color: #222;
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
            background: #0750b5;
            color: white;
            border: none;
            border-radius: 7px;
            font-size: 19px;
            cursor: pointer;
        }

        button:hover {
            background: #003b8c;
        }

        .login {
            text-align: center;
            margin-top: 22px;
        }

        .login a {
            color: #0645ad;
            font-weight: bold;
        }

        @media(max-width: 500px) {
            .container {
                padding: 18px;
            }

            .header h1 {
                font-size: 27px;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <div class="header">
        <h1>🛒 E-comerce</h1>
        <p>Create Your Account</p>
    </div>

    <h2>User Registration</h2>

    <form action="RegisterServlet" method="post">

        <div class="form-group">
            <label>Name:</label>
            <input type="text" name="name"
                   placeholder="Enter your name" required>
        </div>

        <div class="form-group">
            <label>Mobile:</label>
            <input type="tel" name="mobile"
                   placeholder="Enter mobile number"
                   pattern="[0-9]{10}" maxlength="10" required>
        </div>

        <div class="form-group">
            <label>Address:</label>
            <input type="text" name="address"
                   placeholder="Enter your address" required>
        </div>

        <div class="form-group">
            <label>Email:</label>
            <input type="email" name="email"
                   placeholder="Enter your email address" required>
        </div>

        <div class="form-group">
            <label>Password:</label>
            <input type="password" name="password"
                   placeholder="Enter password" required>
        </div>

        <button type="submit">Register</button>

    </form>

    <div class="login">
        Already have an account?
        <a href="login.jsp">Login Here</a>
    </div>

</div>

</body>
</html>
