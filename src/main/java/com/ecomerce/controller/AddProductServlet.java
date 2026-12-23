
package com.ecomerce.controller;

import com.ecomerce.config.DBConnection;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AddProductServlet")

@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 30 * 1024 * 1024
)

public class AddProductServlet extends HttpServlet {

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
                throw new Exception("Only JPG, PNG, GIF and WEBP allowed");
        }

        String fileName = UUID.randomUUID().toString() + extension;

        for (File folder : folders) {

            File imageFile = new File(folder, fileName);

            try (InputStream input = part.getInputStream()) {
                Files.copy(
                    input,
                    imageFile.toPath(),
                    StandardCopyOption.REPLACE_EXISTING
                );
            }

            savedFiles.add(imageFile);
        }

        return fileName;
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            !Integer.valueOf(0).equals(session.getAttribute("userType"))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        List<File> savedFiles = new ArrayList<>();

        try {

            String productName = request.getParameter("productName");
            String category = request.getParameter("category");
            String priceText = request.getParameter("price");
            String quantityText = request.getParameter("quantity");
            String description = request.getParameter("description");

            if (productName == null || productName.trim().isEmpty() ||
                category == null || category.trim().isEmpty() ||
                description == null || description.trim().isEmpty() ||
                priceText == null || quantityText == null) {

                response.sendRedirect(request.getContextPath() +
                        "/addProduct.jsp?error=empty");
                return;
            }

            BigDecimal price = new BigDecimal(priceText);
            int quantity = Integer.parseInt(quantityText);

            if (price.compareTo(BigDecimal.ZERO) <= 0 || quantity < 0) {
                response.sendRedirect(request.getContextPath() +
                        "/addProduct.jsp?error=invalid");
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

            Part mainImagePart = request.getPart("image");

            if (mainImagePart == null || mainImagePart.getSize() == 0) {
                response.sendRedirect(request.getContextPath() +
                        "/addProduct.jsp?error=image");
                return;
            }

            String mainImage = saveImage(
                mainImagePart, imageFolders, savedFiles
            );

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

            // DATABASE INSERT

            String productSql =
                "INSERT INTO products " +
                "(Product_name, category, Price, quantity, image, description) " +
                "VALUES (?, ?, ?, ?, ?, ?)";

            String imageSql =
                "INSERT INTO products_images (product_id, Image_name) " +
                "VALUES (?, ?)";

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    throw new Exception("Database connection failed");
                }

                con.setAutoCommit(false);

                try {

                    int productId;

                    try (PreparedStatement ps = con.prepareStatement(
                            productSql, Statement.RETURN_GENERATED_KEYS)) {

                        ps.setString(1, productName.trim());
                        ps.setString(2, category.trim());
                        ps.setBigDecimal(3, price);
                        ps.setInt(4, quantity);
                        ps.setString(5, mainImage);
                        ps.setString(6, description.trim());

                        ps.executeUpdate();

                        try (ResultSet rs = ps.getGeneratedKeys()) {

                            if (!rs.next()) {
                                throw new Exception("Product ID not generated");
                            }

                            productId = rs.getInt(1);
                        }
                    }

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

            response.sendRedirect(request.getContextPath() +
                    "/manageProducts.jsp?msg=added");

        } catch (Exception e) {

            for (File file : savedFiles) {
                try {
                    Files.deleteIfExists(file.toPath());
                } catch (IOException ex) {
                    ex.printStackTrace();
                }
            }

            e.printStackTrace();

            response.sendRedirect(request.getContextPath() +
                    "/addProduct.jsp?error=failed");
        }
    }
}
