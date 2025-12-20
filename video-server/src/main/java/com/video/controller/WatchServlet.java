package com.video.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Watch Servlet - Public video viewing page
 */
@WebServlet("/watch")
public class WatchServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Support both 'v' and 'id' parameters
        String videoIdStr = req.getParameter("v");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            videoIdStr = req.getParameter("id");
        }
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Video ID required (use ?v=X or ?id=X)");
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoBO.getVideo(videoId);

            if (video == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Video not found");
                return;
            }
            
            // Get owner info if not already loaded
            if (video.getOwnerUsername() == null) {
                try {
                    java.sql.Connection conn = com.video.util.DatabaseUtil.getConnection();
                    java.sql.PreparedStatement ps = conn.prepareStatement(
                        "SELECT username, email FROM users WHERE id = ?");
                    ps.setInt(1, video.getOwnerId());
                    java.sql.ResultSet rs = ps.executeQuery();
                    if (rs.next()) {
                        video.setOwnerUsername(rs.getString("username"));
                        try {
                            video.setOwnerDisplayName(rs.getString("username")); // Use username as display name
                        } catch (Exception e) {
                            // Ignore
                        }
                    }
                    rs.close();
                    ps.close();
                    conn.close();
                } catch (Exception e) {
                    // Ignore, use defaults
                    System.err.println("Failed to load owner info: " + e.getMessage());
                }
            }

            // Only show completed videos publicly (or allow processing videos for owner)
            String userRole = (String) (req.getSession(false) != null ? 
                req.getSession(false).getAttribute("role") : null);
            Integer userId = req.getSession(false) != null ? 
                (Integer) req.getSession(false).getAttribute("userId") : null;
            
            if (!"COMPLETED".equals(video.getStatus())) {
                // Allow owner or admin to view processing videos
                if (!"ADMIN".equals(userRole) && (userId == null || video.getOwnerId() != userId)) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Video is still processing");
                    return;
                }
            }
            
            // Increment view count (only for completed videos)
            if ("COMPLETED".equals(video.getStatus())) {
                try {
                    videoBO.incrementViews(videoId);
                } catch (Exception e) {
                    // Log but don't fail
                    System.err.println("Failed to increment views: " + e.getMessage());
                }
            }

            req.setAttribute("video", video);
            req.getRequestDispatcher("/WEB-INF/views/watch.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid video ID");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}

