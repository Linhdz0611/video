package com.video.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.JsonObject;
import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Video Details Servlet - Returns video details as JSON
 */
@WebServlet("/api/video-details")
public class VideoDetailsServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        
        String videoIdStr = req.getParameter("id");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Video ID required");
            resp.getWriter().write(error.toString());
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoBO.getVideo(videoId);

            if (video == null) {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                JsonObject error = new JsonObject();
                error.addProperty("error", "Video not found");
                resp.getWriter().write(error.toString());
                return;
            }

            // Get owner info from database if not already loaded
            if (video.getOwnerUsername() == null) {
                com.video.dao.VideoDAO videoDAO = new com.video.dao.VideoDAO();
                // Try to get video with owner info
                java.util.List<Video> videosWithOwner = videoDAO.findPublicVideos(1000);
                for (Video v : videosWithOwner) {
                    if (v.getId() == videoId) {
                        video = v;
                        break;
                    }
                }
                
                // If still no owner info, get from users table
                if (video.getOwnerUsername() == null) {
                    try {
                        java.sql.Connection conn = com.video.util.DatabaseUtil.getConnection();
                        java.sql.PreparedStatement ps = conn.prepareStatement(
                            "SELECT username, display_name, avatar_path FROM users WHERE id = ?");
                        ps.setInt(1, video.getOwnerId());
                        java.sql.ResultSet rs = ps.executeQuery();
                        if (rs.next()) {
                            video.setOwnerUsername(rs.getString("username"));
                            video.setOwnerDisplayName(rs.getString("display_name"));
                            video.setOwnerAvatarPath(rs.getString("avatar_path"));
                        }
                        rs.close();
                        ps.close();
                        conn.close();
                    } catch (Exception e) {
                        // Ignore, use defaults
                    }
                }
            }

            JsonObject json = new JsonObject();
            json.addProperty("id", video.getId());
            json.addProperty("title", video.getTitle() != null ? video.getTitle() : "");
            json.addProperty("originalFilename", video.getOriginalFilename() != null ? video.getOriginalFilename() : "");
            json.addProperty("description", video.getDescription() != null ? video.getDescription() : "");
            json.addProperty("category", video.getCategory() != null ? video.getCategory() : "");
            json.addProperty("tags", video.getTags() != null ? video.getTags() : "");
            json.addProperty("views", video.getViews());
            json.addProperty("likes", video.getLikes());
            json.addProperty("dislikes", video.getDislikes());
            json.addProperty("status", video.getStatus() != null ? video.getStatus() : "");
            json.addProperty("ownerId", video.getOwnerId());
            json.addProperty("ownerUsername", video.getOwnerUsername() != null ? video.getOwnerUsername() : "Unknown");
            json.addProperty("ownerDisplayName", video.getOwnerDisplayName() != null ? video.getOwnerDisplayName() : video.getOwnerUsername() != null ? video.getOwnerUsername() : "Unknown");
            json.addProperty("ownerAvatarPath", video.getOwnerAvatarPath() != null ? video.getOwnerAvatarPath() : "");
            json.addProperty("createdAt", video.getCreatedAt() != null ? video.getCreatedAt().toString() : "");
            
            resp.getWriter().write(json.toString());

        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Invalid video ID");
            resp.getWriter().write(error.toString());
        }
    }
}
