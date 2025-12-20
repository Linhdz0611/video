package com.video.controller;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Download Servlet - Download videos in different qualities
 */
@WebServlet("/download")
public class DownloadServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String videoIdStr = req.getParameter("id");
        String quality = req.getParameter("quality");
        
        if (videoIdStr == null) {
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
            
            // Check privacy
            if (!"PUBLIC".equals(video.getPrivacy()) && 
                req.getSession(false) == null) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Video is not public");
                return;
            }
            
            // Get file path based on quality
            String filePath = getVideoFilePath(video, quality);
            
            if (filePath == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Quality not available");
                return;
            }
            
            File file = new File(getServletContext().getRealPath("/"), filePath);
            
            if (!file.exists() || !file.isFile()) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
                return;
            }
            
            // Set response headers
            String filename = getDownloadFilename(video, quality);
            resp.setContentType("video/mp4");
            resp.setHeader("Content-Disposition", 
                "attachment; filename=\"" + filename + "\"");
            resp.setContentLengthLong(file.length());
            
            // Stream file
            try (FileInputStream fis = new FileInputStream(file);
                 OutputStream os = resp.getOutputStream()) {
                
                byte[] buffer = new byte[8192];
                int bytesRead;
                while ((bytesRead = fis.read(buffer)) != -1) {
                    os.write(buffer, 0, bytesRead);
                }
                os.flush();
            }
            
            // Increment download count (optional)
            // videoBO.incrementDownloadCount(videoId);
            
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid video ID");
        }
    }
    
    private String getVideoFilePath(Video video, String quality) {
        if (quality == null || quality.isEmpty() || "original".equals(quality)) {
            return video.getOriginalPath();
        }
        
        // Check if quality exists in processed videos
        // For now, construct path based on expected structure
        String basePath = "uploads/processed/" + quality + "/video_" + video.getId() + "_" + quality + ".mp4";
        return basePath;
    }
    
    private String getDownloadFilename(Video video, String quality) {
        String title = video.getTitle() != null ? video.getTitle() : video.getOriginalFilename();
        // Remove extension and special characters
        title = title.replaceAll("\\.[^.]+$", "").replaceAll("[^a-zA-Z0-9\\s-]", "");
        title = title.replaceAll("\\s+", "_");
        
        if (quality != null && !quality.isEmpty() && !"original".equals(quality)) {
            return title + "_" + quality + ".mp4";
        }
        return title + ".mp4";
    }
}
