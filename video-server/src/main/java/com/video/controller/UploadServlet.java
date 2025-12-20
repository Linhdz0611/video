package com.video.controller;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Upload Servlet - Handles video file uploads
 */
@WebServlet("/upload")
@MultipartConfig(
    maxFileSize = 500 * 1024 * 1024,      // 500 MB
    maxRequestSize = 500 * 1024 * 1024,
    fileSizeThreshold = 10 * 1024 * 1024  // 10 MB
)
public class UploadServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    private static final String UPLOAD_DIR = "uploads/originals";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            System.out.println("[UploadServlet] Starting upload for user: " + userId);
            
            Part filePart = req.getPart("video");
            if (filePart == null) {
                System.err.println("[UploadServlet] No file part found");
                req.setAttribute("error", "No file uploaded");
                req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                return;
            }

            String fileName = getFileName(filePart);
            System.out.println("[UploadServlet] Filename: " + fileName);
            
            // Validate file type
            if (fileName == null || fileName.isEmpty() || !fileName.toLowerCase().endsWith(".mp4")) {
                System.err.println("[UploadServlet] Invalid file type: " + fileName);
                req.setAttribute("error", "Only MP4 files are allowed");
                req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                return;
            }

            // Create upload directory
            String realPath = getServletContext().getRealPath("");
            if (realPath == null || realPath.isEmpty()) {
                System.err.println("[UploadServlet] Cannot get real path - using default location");
                realPath = System.getProperty("user.dir") + File.separator + "webapp";
            }
            
            String uploadPath = realPath + File.separator + UPLOAD_DIR;
            System.out.println("[UploadServlet] Upload path: " + uploadPath);
            
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                System.out.println("[UploadServlet] Creating upload directory...");
                boolean created = uploadDir.mkdirs();
                if (!created && !uploadDir.exists()) {
                    System.err.println("[UploadServlet] Failed to create upload directory: " + uploadPath);
                    req.setAttribute("error", "Failed to initialize upload directory. Please contact administrator.");
                    req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                    return;
                }
                System.out.println("[UploadServlet] Upload directory created successfully");
            }

            // Generate unique filename
            String uniqueFileName = System.currentTimeMillis() + "_" + fileName;
            String filePath = uploadPath + File.separator + uniqueFileName;
            System.out.println("[UploadServlet] Saving file to: " + filePath);

            // Save file
            try (InputStream is = filePart.getInputStream();
                 FileOutputStream fos = new FileOutputStream(filePath)) {
                byte[] buffer = new byte[8192]; // 8KB buffer for better performance
                int length;
                long totalBytes = 0;
                while ((length = is.read(buffer)) > 0) {
                    fos.write(buffer, 0, length);
                    totalBytes += length;
                }
                System.out.println("[UploadServlet] File saved successfully, size: " + totalBytes + " bytes");
            } catch (IOException e) {
                System.err.println("[UploadServlet] Failed to save file: " + e.getMessage());
                e.printStackTrace();
                req.setAttribute("error", "Failed to save file: " + e.getMessage());
                req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                return;
            }

            // Get file size
            File file = new File(filePath);
            long fileSize = file.length();
            System.out.println("[UploadServlet] File size: " + fileSize + " bytes");

            // Create video record using BO (automatically creates job)
            Video video = new Video();
            video.setOwnerId(userId);
            video.setOriginalFilename(fileName);
            video.setOriginalPath(UPLOAD_DIR + "/" + uniqueFileName);
            video.setStatus("PENDING");
            video.setFileSize(fileSize);

            System.out.println("[UploadServlet] Creating video record in database...");
            int videoId = videoBO.createVideo(video);

            if (videoId > 0) {
                System.out.println("[UploadServlet] Video created successfully with ID: " + videoId);
                req.setAttribute("success", "Video uploaded successfully! Processing will begin shortly.");
            } else {
                System.err.println("[UploadServlet] Failed to create video record");
                req.setAttribute("error", "Failed to save video information");
            }

        } catch (ServletException e) {
            System.err.println("[UploadServlet] Servlet exception: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("error", "Upload failed: " + e.getMessage());
        } catch (IOException e) {
            System.err.println("[UploadServlet] IO exception: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("error", "Upload failed: " + e.getMessage());
        } catch (Exception e) {
            System.err.println("[UploadServlet] Unexpected error: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("error", "Upload failed: " + e.getMessage());
        }

        req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
    }

    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp == null) return "";
        
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                String fileName = token.substring(token.indexOf("=") + 2, token.length() - 1);
                // Handle filename with path
                if (fileName.contains("\\")) {
                    fileName = fileName.substring(fileName.lastIndexOf("\\") + 1);
                }
                if (fileName.contains("/")) {
                    fileName = fileName.substring(fileName.lastIndexOf("/") + 1);
                }
                return fileName;
            }
        }
        return "";
    }
}

