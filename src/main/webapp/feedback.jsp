
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
    <title>Feedback</title>

    <style>
        body {
            font-family: Arial;
            background: #f1f3f6;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }

        .card {
            background: white;
            padding: 30px;
            width: 420px;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
            text-align: center;
        }

        h2 {
            margin-bottom: 10px;
        }

        .stars {
            display: flex;
            flex-direction: row-reverse;
            justify-content: center;
            margin: 15px 0;
        }

        .stars input {
            display: none;
        }

        .stars label {
            font-size: 32px;
            color: #ccc;
            cursor: pointer;
            transition: 0.2s;
        }

        .stars input:checked ~ label,
        .stars label:hover,
        .stars label:hover ~ label {
            color: gold;
        }

        textarea {
            width: 100%;
            height: 100px;
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 6px;
            resize: none;
            box-sizing: border-box;
        }

        button {
            margin-top: 15px;
            width: 100%;
            padding: 12px;
            border: none;
            background: #28a745;
            color: white;
            font-size: 16px;
            border-radius: 6px;
            cursor: pointer;
        }

        button:hover {
            background: #218838;
        }
    </style>
</head>

<body>

<div class="card">

    <h2>⭐ Give Your Feedback</h2>

    <form method="POST" action="<%= ctx %>/FeedbackServlet">

        <div class="stars">

            <input type="radio" name="rating" value="5" id="star5" required>
            <label for="star5">★</label>

            <input type="radio" name="rating" value="4" id="star4">
            <label for="star4">★</label>

            <input type="radio" name="rating" value="3" id="star3">
            <label for="star3">★</label>

            <input type="radio" name="rating" value="2" id="star2">
            <label for="star2">★</label>

            <input type="radio" name="rating" value="1" id="star1">
            <label for="star1">★</label>

        </div>

        <textarea name="message"
                  placeholder="Write your feedback..."
                  required></textarea>

        <button type="submit">Submit Feedback</button>

    </form>

</div>

</body>
</html>
