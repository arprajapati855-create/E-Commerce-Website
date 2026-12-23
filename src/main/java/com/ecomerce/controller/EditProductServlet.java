
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/EditProductServlet")

@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 30 * 1024 * 1024
)

public class EditProductServlet extends HttpServlet {

    private static final String PROJECT_IMAGE_FOLDER =
        "C:\\Users\\pc\\OneDrive\\Documents\\NetBeansProjects\\E-comerce\\src\\main\\webapp\\images";

    private static final long MAX_IMAGE_SIZE = 5 * 1024 * 1024;

    private String saveImage(
            Part part,
            List<File> folders,
            List<File> savedFiles) throws Exception {

        if (part == null || part.getSize() == 0) {
            return null;
        }

        if (part.getSize() > MAX_IMAGE_SIZE) {
            throw new Exception("Image size must be below 5 MB");
        }

        String contentType = part.getContentType();

        if (contentType == null) {
            throw new Exception("Invalid image type");
        }

        String extension;

        switch (contentType.toLowerCase()) {
            case "image/jpeg":
            case "image/jpg":
                extension = ".jpg";
                break;
            case "image/png":
                extension = ".png";
                break;
            case "image/gif":
                extension = ".gif";
                break;
            case "image/webp":
                extension = ".webp";
                break;
            default:
                throw new Exception("Invalid image type");
        }

        String fileName = UUID.randomUUID().toString() + extension;

        for (File folder : folders) {

            File destination = new File(folder, fileName);

            try (InputStream input = part.getInputStream()) {
                Files.copy(
                    input,
                    destination.toPath(),
                    StandardCopyOption.REPLACE_EXISTING
                );
            }

            savedFiles.add(destination);
        }

        return fileName;
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String context = request.getContextPath();

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(context + "/login.jsp");
            return;
        }

        String id = request.getParameter("productId");

        if (id == null || !id.matches("\\d+")) {
            response.sendRedirect(context + "/manageProducts.jsp");
            return;
        }

        List<File> savedFiles = new ArrayList<>();

        try {

            int productId = Integer.parseInt(id);

            String productName = request.getParameter("productName");
            String category = request.getParameter("category");
            String priceText = request.getParameter("price");
            String quantityText = request.getParameter("quantity");
            String description = request.getParameter("description");

            if (productName == null || productName.trim().isEmpty() ||
                category == null || category.trim().isEmpty() ||
                priceText == null || quantityText == null ||
                description == null || description.trim().isEmpty()) {

                response.sendRedirect(context + "/editProduct.jsp?id=" + id);
                return;
            }

            BigDecimal price = new BigDecimal(priceText);
            int quantity = Integer.parseInt(quantityText);

            if (price.compareTo(BigDecimal.ZERO) <= 0 || quantity < 0) {
                response.sendRedirect(context + "/editProduct.jsp?id=" + id);
                return;
            }

            // CREATE IMAGE FOLDERS

            List<File> imageFolders = new ArrayList<>();

            File projectFolder = new File(PROJECT_IMAGE_FOLDER);

            if (!projectFolder.exists() && !projectFolder.mkdirs()) {
                throw new IOException("Cannot create project images folder");
            }

            imageFolders.add(projectFolder);

            String deployedPath = getServletContext().getRealPath("/images");

            if (deployedPath != null) {

                File deployedFolder = new File(deployedPath);

                if (!deployedFolder.exists() && !deployedFolder.mkdirs()) {
                    throw new IOException("Cannot create deployed images folder");
                }

                if (!deployedFolder.getCanonicalPath()
                        .equals(projectFolder.getCanonicalPath())) {
                    imageFolders.add(deployedFolder);
                }
            }

            // MAIN IMAGE

            String newMainImage = null;

            Part mainImagePart = request.getPart("image");

            if (mainImagePart != null && mainImagePart.getSize() > 0) {

                newMainImage = saveImage(
                    mainImagePart, imageFolders, savedFiles
                );
            }

            // ADDITIONAL IMAGES

            List<String> additionalImages = new ArrayList<>();

            for (Part part : request.getParts()) {

                if ("additionalImages".equals(part.getName())
                        && part.getSize() > 0) {

                    String imageName = saveImage(
                        part, imageFolders, savedFiles
                    );

                    if (imageName != null) {
                        additionalImages.add(imageName);
                    }
                }
            }

            // DATABASE UPDATE

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    throw new Exception("Database connection failed");
                }

                con.setAutoCommit(false);

                try {

                    String oldImage;

                    try (PreparedStatement check = con.prepareStatement(
                            "SELECT image FROM products WHERE Product_id=?")) {

                        check.setInt(1, productId);

                        try (ResultSet rs = check.executeQuery()) {

                            if (!rs.next()) {
                                throw new Exception("Product not found");
                            }

                            oldImage = rs.getString("image");
                        }
                    }

                    String sql;

                    if (newMainImage != null) {

                        sql = "UPDATE products SET Product_name=?, category=?, "
                            + "Price=?, quantity=?, image=?, description=? "
                            + "WHERE Product_id=?";

                    } else {

                        sql = "UPDATE products SET Product_name=?, category=?, "
                            + "Price=?, quantity=?, description=? "
                            + "WHERE Product_id=?";
                    }

                    try (PreparedStatement ps = con.prepareStatement(sql)) {

                        ps.setString(1, productName.trim());
                        ps.setString(2, category.trim());
                        ps.setBigDecimal(3, price);
                        ps.setInt(4, quantity);

                        if (newMainImage != null) {

                            ps.setString(5, newMainImage);
                            ps.setString(6, description.trim());
                            ps.setInt(7, productId);

                        } else {

                            ps.setString(5, description.trim());
                            ps.setInt(6, productId);
                        }

                        ps.executeUpdate();
                    }

                    String imageSql =
                        "INSERT INTO products_images (product_id, Image_name) "
                        + "VALUES (?, ?)";

                    try (PreparedStatement ps = con.prepareStatement(imageSql)) {

                        for (String imageName : additionalImages) {

                            ps.setInt(1, productId);
                            ps.setString(2, imageName);
                            ps.addBatch();
                        }

                        if (!additionalImages.isEmpty()) {
                            ps.executeBatch();
                        }
                    }

                    con.commit();

                } catch (Exception e) {
                    con.rollback();
                    throw e;
                }
            }

            response.sendRedirect(context + "/manageProducts.jsp?updated=1");

        } catch (Exception e) {

            for (File file : savedFiles) {
                try {
                    Files.deleteIfExists(file.toPath());
                } catch (IOException ex) {
                    ex.printStackTrace();
                }
            }

            log("Edit Product Servlet Error", e);

            response.sendRedirect(
                context + "/editProduct.jsp?id=" + id + "&error=failed"
            );
        }
    }
}
