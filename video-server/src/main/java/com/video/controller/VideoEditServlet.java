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
 * Video Edit Servlet - Edit video metadata and thumbnail
 */
@WebServlet("/edit-video")
@MultipartConfig(
    maxFileSize = 10 * 1024 * 1024,      // 10 MB for thumbnails
    maxRequestSize = 10 * 1024 * 1024
)
public class VideoEditServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String videoIdStr = req.getParameter("id");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Video ID required");
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoBO.getVideo(videoId);

            if (video == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Video not found");
                return;
            }

            // Check ownership or admin
            Integer userId = (Integer) session.getAttribute("userId");
            String userRole = (String) session.getAttribute("role");
            
            if (!"ADMIN".equals(userRole) && video.getOwnerId() != userId) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "You don't have permission to edit this video");
                return;
            }

            req.setAttribute("video", video);
            req.getRequestDispatcher("/WEB-INF/views/edit-video.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid video ID");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String videoIdStr = req.getParameter("id");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Video ID required");
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoBO.getVideo(videoId);

            if (video == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Video not found");
                return;
            }

            // Check ownership or admin
            Integer userId = (Integer) session.getAttribute("userId");
            String userRole = (String) session.getAttribute("role");
            
            if (!"ADMIN".equals(userRole) && video.getOwnerId() != userId) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "You don't have permission to edit this video");
                return;
            }

            // Update metadata
            String title = req.getParameter("title");
            if (title != null && !title.trim().isEmpty()) {
                video.setTitle(title.trim());
            }

            String description = req.getParameter("description");
            if (description != null) {
                video.setDescription(description.trim());
            }

            String category = req.getParameter("category");
            if (category != null && !category.trim().isEmpty()) {
                video.setCategory(category.trim());
            }

            String tags = req.getParameter("tags");
            if (tags != null) {
                video.setTags(tags.trim());
            }

            String privacy = req.getParameter("privacy");
            if (privacy != null && !privacy.trim().isEmpty()) {
                video.setPrivacy(privacy.trim());
            }

            // Handle thumbnail upload
            Part thumbnailPart = req.getPart("thumbnail");
            if (thumbnailPart != null && thumbnailPart.getSize() > 0) {
                String thumbnailFileName = getFileName(thumbnailPart);
                if (thumbnailFileName != null && !thumbnailFileName.isEmpty()) {
                    String thumbnailExt = thumbnailFileName.substring(thumbnailFileName.lastIndexOf('.'));
                    String realPath = getServletContext().getRealPath("");
                    String thumbnailDir = realPath + File.separator + "uploads" + File.separator + "thumbnails";
                    new File(thumbnailDir).mkdirs();
                    
                    String thumbnailUniqueName = "custom_" + System.currentTimeMillis() + "_video_" + videoId + thumbnailExt;
                    String thumbnailFilePath = thumbnailDir + File.separator + thumbnailUniqueName;
                    
                    try (InputStream thumbIs = thumbnailPart.getInputStream();
                         FileOutputStream thumbFos = new FileOutputStream(thumbnailFilePath)) {
                        byte[] buffer = new byte[8192];
                        int length;
                        while ((length = thumbIs.read(buffer)) > 0) {
                            thumbFos.write(buffer, 0, length);
                        }
                    }
                    
                    // Delete old thumbnail if exists and is custom
                    if (video.getThumbnailPath() != null && video.getThumbnailPath().contains("custom_")) {
                        String oldThumbnailPath = realPath + File.separator + video.getThumbnailPath().replace("/", File.separator);
                        File oldThumbnail = new File(oldThumbnailPath);
                        if (oldThumbnail.exists()) {
                            oldThumbnail.delete();
                        }
                    }
                    
                    video.setThumbnailPath("uploads/thumbnails/" + thumbnailUniqueName);
                }
            }

            // Update video in database
            boolean success = videoBO.updateVideo(video);

            if (success) {
                req.setAttribute("success", "Video updated successfully!");
                req.setAttribute("video", video);
            } else {
                req.setAttribute("error", "Failed to update video");
            }

            req.getRequestDispatcher("/WEB-INF/views/edit-video.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid video ID");
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Update failed: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/edit-video.jsp").forward(req, resp);
        }
    }

    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp == null) return "";
        
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                String fileName = token.substring(token.indexOf("=") + 2, token.length() - 1);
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

