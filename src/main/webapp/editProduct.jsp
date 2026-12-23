
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="com.ecomerce.config.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("userId") == null ||
        !Integer.valueOf(0).equals(session.getAttribute("userType"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    String ctx = request.getContextPath();
    String id = request.getParameter("id");

    if (id == null || !id.matches("\\d+")) {
        response.sendRedirect(ctx + "/manageProducts.jsp");
        return;
    }

    String productName = "";
    String category = "";
    String price = "";
    String quantity = "";
    String image = "";
    String description = "";

    boolean found = false;

    List<String> additionalImages = new ArrayList<>();

    try (Connection con = DBConnection.getConnection()) {

        if (con == null) {
            throw new Exception("Database connection failed");
        }

        try (PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM products WHERE Product_id=?")) {

            ps.setInt(1, Integer.parseInt(id));

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    found = true;
                    productName = rs.getString("Product_name");
                    category = rs.getString("category");
                    price = rs.getString("Price");
                    quantity = rs.getString("quantity");
                    image = rs.getString("image");
                    description = rs.getString("description");
                }
            }
        }

        if (found) {
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT Image_name FROM products_images WHERE product_id=?")) {

                ps.setInt(1, Integer.parseInt(id));

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        additionalImages.add(rs.getString("Image_name"));
                    }
                }
            }
        }

    } catch(Exception e) {
        application.log("Edit Product Error", e);
    }

    if (!found) {
        response.sendRedirect(ctx + "/manageProducts.jsp");
        return;
    }

    String[] categories = {
        "Electronics",
        "Mobile & Tablets",
        "Computer & Laptop",
        "Clothing & Fashion",
        "Shoes & Footwear",
        "Grocery & Food",
        "Home & Kitchen",
        "Furniture",
        "Beauty & Personal Care",
        "Sports & Fitness",
        "Books & Stationery",
        "Toys & Games",
        "Accessories",
        "Other"
    };

    String safeName = productName == null ? "" :
        productName.replace("&","&amp;")
                   .replace("<","&lt;")
                   .replace(">","&gt;")
                   .replace("\"","&quot;");

    String safeDescription = description == null ? "" :
        description.replace("&","&amp;")
                   .replace("<","&lt;")
                   .replace(">","&gt;");

    String safeImage = image == null ? "" :
        image.replace("&","&amp;")
             .replace("\"","&quot;")
             .replace("<","&lt;")
             .replace(">","&gt;");
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>Edit Product | E-comerce</title>
<meta name="viewport" content="width=device-width, initial-scale=1">

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, sans-serif;
    background: #f2f4f9;
}

.container {
    width: 100%;
    max-width: 680px;
    margin: 30px auto;
    background: white;
    padding: 40px;
    border-radius: 18px;
    box-shadow: 0 5px 20px rgba(0,0,0,0.08);
}

h2 {
    text-align: center;
    color: #222;
    font-size: 30px;
    margin-bottom: 35px;
}

.form-group {
    margin-bottom: 27px;
}

label {
    display: block;
    font-size: 16px;
    font-weight: bold;
    color: #555;
    margin-bottom: 12px;
}

input, select, textarea {
    width: 100%;
    padding: 16px;
    border: 1px solid #ddd;
    border-radius: 12px;
    font-size: 16px;
    outline: none;
    font-family: Arial;
}

input:focus, select:focus, textarea:focus {
    border-color: #2878ed;
    box-shadow: 0 0 5px rgba(40,120,237,0.2);
}

textarea {
    height: 130px;
    resize: vertical;
}

.image-preview {
    display: flex;
    flex-wrap: wrap;
    gap: 12px;
    margin-top: 12px;
}

.image-preview img {
    width: 110px;
    height: 110px;
    object-fit: contain;
    border: 1px solid #ddd;
    border-radius: 10px;
    padding: 5px;
}

.update-btn {
    width: 100%;
    padding: 17px;
    border: none;
    border-radius: 12px;
    background: linear-gradient(90deg, #7014d5, #286cf0);
    color: white;
    font-size: 19px;
    font-weight: bold;
    cursor: pointer;
    transition: 0.3s;
}

.update-btn:hover {
    opacity: 0.9;
    transform: translateY(-2px);
}

.back {
    display: block;
    margin-top: 22px;
    text-decoration: none;
    color: #286cf0;
    font-weight: bold;
}

.help-text {
    color: #777;
    font-size: 13px;
    margin-top: 7px;
}

@media(max-width: 750px) {
    .container {
        margin: 15px;
        width: auto;
        padding: 25px;
    }
}

</style>
</head>

<body>

<div class="container">

    <h2>Edit Product</h2>

    <form action="<%=ctx%>/EditProductServlet"
          method="post"
          enctype="multipart/form-data">

        <input type="hidden" name="productId" value="<%=id%>">

        <!-- Product Name -->

        <div class="form-group">

            <label>Product Name</label>

            <input type="text"
                   name="productName"
                   value="<%=safeName%>"
                   required>

        </div>

        <!-- Category -->

        <div class="form-group">

            <label>Category</label>

            <select name="category" required>

                <option value="">Select Category</option>

                <% for (String cat : categories) { %>

                    <option value="<%=cat%>"
                        <%=cat.equals(category) ? "selected" : ""%>>
                        <%=cat%>
                    </option>

                <% } %>

            </select>

        </div>

        <!-- Price -->

        <div class="form-group">

            <label>Price (₹)</label>

            <input type="number"
                   name="price"
                   value="<%=price == null ? "" : price%>"
                   min="0.01"
                   step="0.01"
                   required>

        </div>

        <!-- Quantity -->

        <div class="form-group">

            <label>Quantity</label>

            <input type="number"
                   name="quantity"
                   value="<%=quantity == null ? "" : quantity%>"
                   min="0"
                   required>

        </div>

        <!-- Current Main Image -->

        <div class="form-group">

            <label>Current Main Image</label>

            <% if (image != null && !image.trim().isEmpty()) { %>

                <div class="image-preview">

                    <img src="<%=ctx%>/images/<%=java.net.URLEncoder.encode(image, "UTF-8").replace("+", "%20")%>"
                         alt="Current Product Image">

                </div>

            <% } else { %>

                <p>No Image Available</p>

            <% } %>

        </div>

        <!-- New Main Image -->

        <div class="form-group">

            <label>Upload New Main Image (Optional)</label>

            <input type="file"
                   name="image"
                   accept="image/jpeg,image/png,image/gif,image/webp"
                   onchange="previewMainImage(event)">

            <div class="image-preview" id="mainPreview"></div>

        </div>

        <!-- Existing Additional Images -->

        <div class="form-group">

            <label>Existing Additional Images</label>

            <div class="image-preview">

                <% if (additionalImages.isEmpty()) { %>

                    <p>No Additional Images Available</p>

                <% } else { %>

                    <% for (String img : additionalImages) { %>

                        <% if (img != null && !img.trim().isEmpty()) { %>

                            <img src="<%=ctx%>/images/<%=java.net.URLEncoder.encode(img, "UTF-8").replace("+", "%20")%>"
                                 alt="Additional Product Image">

                        <% } %>

                    <% } %>

                <% } %>

            </div>

        </div>

        <!-- New Additional Images -->

        <div class="form-group">

            <label>Add More Product Images</label>

            <input type="file"
                   name="additionalImages"
                   accept="image/jpeg,image/png,image/gif,image/webp"
                   multiple
                   onchange="previewAdditionalImages(event)">

            <p class="help-text">
                You can select multiple additional images.
            </p>

            <div class="image-preview"
                 id="additionalPreview"></div>

        </div>

        <!-- Description -->

        <div class="form-group">

            <label>Specifications / Description</label>

            <textarea name="description"
                      required><%=safeDescription%></textarea>

        </div>

        <button type="submit" class="update-btn">
            UPDATE PRODUCT
        </button>

    </form>

    <a href="<%=ctx%>/manageProducts.jsp" class="back">
        ← Back to Products
    </a>

</div>

<script>

function previewMainImage(event) {

    const file = event.target.files[0];

    const previewBox = document.getElementById("mainPreview");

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
