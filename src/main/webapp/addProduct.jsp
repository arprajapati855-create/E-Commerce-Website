
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("userId") == null
            || !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add New Product | E-commerce</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f5f7fb;
        }

        .sidebar {
            width: 250px;
            height: 100vh;
            position: fixed;
            top: 0;
            left: 0;
            background: linear-gradient(180deg, #7014d5, #286cf0);
            padding-top: 30px;
            color: white;
        }

        .logo {
            text-align: center;
            font-size: 25px;
            font-weight: bold;
            margin-bottom: 45px;
        }

        .sidebar a {
            display: block;
            padding: 17px 30px;
            text-decoration: none;
            color: white;
            font-size: 17px;
            transition: 0.3s;
        }

        .sidebar a:hover,
        .sidebar a.active {
            background: rgba(255,255,255,0.18);
            border-left: 5px solid white;
        }

        .logout {
            margin-top: 35px;
            color: #ffb2c1 !important;
        }

        .main {
            margin-left: 250px;
            padding: 35px;
        }

        .form-container {
            max-width: 970px;
            margin: 0 auto;
            background: white;
            padding: 35px 55px;
            border-radius: 12px;
            box-shadow: 0 4px 18px rgba(0,0,0,0.07);
        }

        h2 {
            color: #183153;
            font-size: 30px;
            margin-bottom: 25px;
            padding-bottom: 18px;
            border-bottom: 1px solid #e5e5e5;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 25px;
            margin-bottom: 28px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .full {
            grid-column: 1 / -1;
        }

        label {
            font-size: 15px;
            font-weight: bold;
            color: #586879;
            margin-bottom: 12px;
        }

        input, select, textarea {
            width: 100%;
            padding: 15px;
            font-size: 16px;
            border: 1px solid #d9dfe7;
            border-radius: 13px;
            outline: none;
            font-family: Arial, sans-serif;
            transition: 0.3s;
        }

        input[type="text"],
        input[type="number"] {
            background: #e8f0fe;
        }

        input:focus, select:focus, textarea:focus {
            border-color: #2878ed;
            box-shadow: 0 0 5px rgba(40,120,237,0.25);
        }

        input[type="file"] {
            background: #fff;
            padding: 12px;
            border-style: dashed;
        }

        textarea {
            height: 145px;
            resize: vertical;
            background: #fff;
            line-height: 1.5;
        }

        .save-btn {
            width: 100%;
            padding: 17px;
            border: none;
            border-radius: 13px;
            background: linear-gradient(90deg, #7014d5, #286cf0);
            color: white;
            font-size: 19px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
        }

        .save-btn:hover {
            opacity: 0.9;
            transform: translateY(-2px);
        }

        .back {
            display: inline-block;
            margin-top: 22px;
            text-decoration: none;
            color: #286cf0;
            font-weight: bold;
        }

        .preview-box {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 12px;
        }

        .preview-box img {
            width: 110px;
            height: 100px;
            object-fit: contain;
            border: 1px solid #ddd;
            border-radius: 8px;
            padding: 5px;
        }

        .help-text {
            color: #777;
            font-size: 13px;
            margin-top: 7px;
        }

        @media(max-width: 850px) {
            .sidebar {
                width: 100%;
                height: auto;
                position: relative;
                padding: 15px 0;
            }

            .logo {
                margin-bottom: 10px;
            }

            .sidebar a {
                display: inline-block;
                padding: 12px;
                font-size: 14px;
            }

            .logout {
                margin-top: 0;
            }

            .main {
                margin-left: 0;
                padding: 15px;
            }

            .form-container {
                padding: 25px 18px;
            }

            .form-row {
                grid-template-columns: 1fr;
                gap: 20px;
            }

            .full {
                grid-column: auto;
            }
        }
    </style>
</head>

<body>

    <!-- Sidebar -->

    <div class="sidebar">

    <div class="logo">ADMIN PANEL</div>

    <a href="#" class="active">Dashboard</a>

    <a href="<%=ctx%>/manageProducts.jsp">Products</a>

    <a href="<%=ctx%>/OrderDashboardServlet">Orders</a>

    <a href="<%=ctx%>/ManageCustomersServlet">Customers</a>

    <a href="<%=ctx%>/ReportServlet">Reports</a>

    <a href="<%=ctx%>/ManagePaymentServlet">Payment</a>

    <a href="<%=ctx%>/ManageFeedbackServlet">Feedback</a>

    <a href="<%=ctx%>/index.jsp" class="logout">Logout</a>

</div>

    <!-- Main Content -->

    <div class="main">

        <div class="form-container">

            <h2>Add New Product</h2>

            <form action="<%=ctx%>/AddProductServlet"
                  method="post"
                  enctype="multipart/form-data">

                <!-- Product Title -->

                <div class="form-row">

                    <div class="form-group full">

                        <label>PRODUCT TITLE</label>

                        <input type="text"
                               name="productName"
                               placeholder="Enter Product Name"
                               required>

                    </div>

                </div>

                <!-- Category and Price -->

                <div class="form-row">

                    <div class="form-group">

                        <label>CATEGORY</label>

                        <select name="category" required>

                            <option value="">Select Category</option>

                            <option value="Electronics">Electronics</option>
                            <option value="Mobile">Mobile & Tablets</option>
                            <option value="Computer">Computer & Laptop</option>
                            <option value="Clothing">Clothing & Fashion</option>
                            <option value="Footwear">Shoes & Footwear</option>
                            <option value="Grocery">Grocery & Food</option>
                            <option value="Home">Home & Kitchen</option>
                            <option value="Furniture">Furniture</option>
                            <option value="Beauty">Beauty & Personal Care</option>
                            <option value="Sports">Sports & Fitness</option>
                            <option value="Books">Books & Stationery</option>
                            <option value="Toys">Toys & Games</option>
                            <option value="Accessories">Accessories</option>
                            <option value="Other">Other</option>

                        </select>

                    </div>

                    <div class="form-group">

                        <label>UNIT PRICE (₹)</label>

                        <input type="number"
                               name="price"
                               placeholder="Enter Price"
                               min="0.01"
                               step="0.01"
                               required>

                    </div>

                </div>

                <!-- Stock and Main Image -->

                <div class="form-row">

                    <div class="form-group">

                        <label>INITIAL STOCK</label>

                        <input type="number"
                               name="quantity"
                               placeholder="Enter Quantity"
                               min="0"
                               required>

                    </div>

                    <div class="form-group">

                        <label>MAIN PRODUCT PHOTO</label>

                        <input type="file"
                               name="image"
                               accept="image/jpeg,image/png,image/gif,image/webp"
                               required
                               onchange="previewMainImage(event)">

                        <div class="preview-box" id="mainPreview"></div>

                    </div>

                </div>

                <!-- Multiple Additional Images -->

                <div class="form-row">

                    <div class="form-group full">

                        <label>ADDITIONAL PRODUCT PHOTOS</label>

                        <input type="file"
                               name="additionalImages"
                               accept="image/jpeg,image/png,image/gif,image/webp"
                               multiple
                               onchange="previewAdditionalImages(event)">

                        <p class="help-text">
                            You can select multiple product images.
                        </p>

                        <div class="preview-box"
                             id="additionalPreview"></div>

                    </div>

                </div>

                <!-- Description -->

                <div class="form-row">

                    <div class="form-group full">

                        <label>SPECIFICATIONS / DESCRIPTION</label>

                        <textarea name="description"
                                  placeholder="Enter Product Specifications and Description..."
                                  required></textarea>

                    </div>

                </div>

                <!-- Save Button -->

                <button type="submit" class="save-btn">
                    SAVE PRODUCT
                </button>

            </form>

            <a href="<%=ctx%>/manageProducts.jsp" class="back">
                ← Back to Products
            </a>

        </div>

    </div>

    <script>

        function previewMainImage(event) {

            const file = event.target.files[0];

            const previewBox =
                document.getElementById("mainPreview");

            previewBox.innerHTML = "";

            if (file) {

                const img = document.createElement("img");

                img.src = URL.createObjectURL(file);

                previewBox.appendChild(img);
            }
        }

        function previewAdditionalImages(event) {

            const files = event.target.files;

            const previewBox =
                document.getElementById("additionalPreview");

            previewBox.innerHTML = "";

            for (let i = 0; i < files.length; i++) {

                const img = document.createElement("img");

                img.src = URL.createObjectURL(files[i]);

                previewBox.appendChild(img);
            }
        }

    </script>

</body>
</html>
