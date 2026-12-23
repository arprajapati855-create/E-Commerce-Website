
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String ctx = request.getContextPath();

    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(1).equals(session.getAttribute("userType"))) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    Map<String, Object> user =
        (Map<String, Object>) request.getAttribute("user");

    Map<String, Object> product =
        (Map<String, Object>) request.getAttribute("product");

    Integer productId =
        (Integer) request.getAttribute("productId");

    Integer qty =
        (Integer) request.getAttribute("qty");

    if (user == null || product == null ||
        productId == null || qty == null) {
        response.sendRedirect(ctx + "/UserDashboardServlet");
        return;
    }

    String productName = (String) product.get("productName");
    String image = (String) product.get("image");

    double price = (Double) product.get("price");
    int stock = (Integer) product.get("stock");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Checkout</title>

    <style>
        body {
            font-family: Arial;
            background: #f5f7fa;
            margin: 0;
        }

        .container {
            display: flex;
            max-width: 1100px;
            margin: 30px auto;
            background: #fff;
            border-radius: 10px;
            box-shadow: 0 0 15px rgba(0,0,0,0.1);
            overflow: hidden;
        }

        .left {
            width: 40%;
            background: #f8fafc;
            padding: 25px;
            box-sizing: border-box;
        }

        .right {
            width: 60%;
            padding: 25px;
            box-sizing: border-box;
        }

        h2 {
            margin-top: 0;
            color: #0d6efd;
        }

        .product-box {
            text-align: center;
        }

        .product-box img {
            width: 200px;
            max-width: 100%;
            border-radius: 10px;
        }

        .price {
            font-size: 20px;
            color: #b12704;
            font-weight: bold;
        }

        label {
            font-weight: bold;
        }

        input:not([type=radio]), textarea {
            width: 100%;
            padding: 10px;
            margin: 6px 0 15px;
            border: 1px solid #ccc;
            border-radius: 5px;
            box-sizing: border-box;
        }

        .qty-box {
            width: 80px !important;
        }

        .summary {
            background: #f1f5f9;
            padding: 15px;
            border-radius: 8px;
        }

        .summary div {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
            align-items: center;
        }

        .total {
            font-size: 18px;
            font-weight: bold;
        }

        .btn {
            width: 100%;
            padding: 12px;
            background: #0d6efd;
            color: #fff;
            border: none;
            font-size: 16px;
            border-radius: 6px;
            cursor: pointer;
        }

        .payment {
            margin-top: 10px;
        }

        .pay-title {
            font-weight: bold;
            display: block;
            margin-bottom: 10px;
        }

        .pay-option {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 6px;
            font-weight: normal;
        }

        .pay-option input {
            width: auto;
            margin: 0;
        }

        @media(max-width:900px) {
            .container {
                flex-direction: column;
            }

            .left, .right {
                width: 100%;
            }
        }
    </style>

    <script>
        function updateTotal() {
            let qty = parseInt(document.getElementById("qty").value) || 1;
            let price = parseFloat(document.getElementById("price").value);

            let total = qty * price;

            document.getElementById("total").innerHTML =
                total.toFixed(2);

            document.getElementById("final_qty").value = qty;
        }
    </script>
</head>

<body onload="updateTotal()">

    <div class="container">

        <!-- PRODUCT -->
        <div class="left">

            <div class="product-box">

                <img src="<%=ctx%>/images/<%=image == null ? "" : image%>"
                     alt="Product">

                <h3><%=productName%></h3>

                <div class="price">
                    ₹<%=String.format("%.2f", price)%>
                </div>

            </div>

            <br>

            <div class="summary">

                <div>
                    <span>Quantity</span>

                    <span>
                        <input type="number"
                               id="qty"
                               name="quantity"
                               value="<%=qty%>"
                               min="1"
                               max="<%=stock%>"
                               class="qty-box"
                               oninput="updateTotal()"/>
                    </span>
                </div>

                <div class="total">
                    <span>Total</span>
                    <span>₹<span id="total"></span></span>
                </div>

            </div>

        </div>

        <!-- CUSTOMER -->
        <div class="right">

            <h2>Shipping Details</h2>

            <form method="POST"
                  action="<%=ctx%>/PlaceOrderServlet"
                  onsubmit="updateTotal()">

                <input type="hidden"
                       name="product_id"
                       value="<%=productId%>">

                <input type="hidden"
                       id="price"
                       value="<%=price%>">

                <input type="hidden"
                       name="qty"
                       id="final_qty"
                       value="<%=qty%>">

                <label>Name</label>
                <input type="text"
                       name="name"
                       value="<%=user.get("name")%>"
                       required>

                <label>Email</label>
                <input type="email"
                       name="email"
                       value="<%=user.get("email")%>"
                       required>

                <label>Mobile</label>
                <input type="text"
                       name="mobile"
                       value="<%=user.get("mobile")%>"
                       required>

                <label>Address</label>
                <textarea name="address" required><%=user.get("address")%></textarea>

                <div class="payment">

                    <label class="pay-title">Payment Method</label>

                    <div class="pay-option">
                        <input type="radio"
                               name="payment"
                               value="COD"
                               checked>
                        <span>Cash on Delivery</span>
                    </div>

                    <div class="pay-option">
                        <input type="radio"
                               name="payment"
                               value="UPI">
                        <span>UPI</span>
                    </div>

                </div>

                <br>

                <button type="submit" class="btn">
                    Place Order
                </button>

            </form>

        </div>

    </div>

</body>
</html>
