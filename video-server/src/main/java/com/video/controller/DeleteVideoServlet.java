package com.video.controller;

import java.io.File;
import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Delete Video Servlet - Handles video deletion
 */
@WebServlet("/delete-video")
public class DeleteVideoServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        Integer userId = (Integer) session.getAttribute("userId");
        String userRole = (String) session.getAttribute("role");

        String videoIdStr = req.getParameter("videoId");
        if (videoIdStr == null || videoIdStr.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/videos");
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            
            // Get video to delete files
            Video video = videoBO.getVideo(videoId);
            if (video == null) {
                resp.sendRedirect(req.getContextPath() + "/videos?error=not_found");
                return;
            }

            // Delete video files from filesystem
            deleteVideoFiles(video);

            // Delete video using BO (handles authorization and job deletion)
            boolean deleted = videoBO.deleteVideo(videoId, userId, userRole);

            if (deleted) {
                resp.sendRedirect(req.getContextPath() + "/videos?success=deleted");
            } else {
                resp.sendRedirect(req.getContextPath() + "/videos?error=delete_failed");
            }

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/videos?error=invalid_id");
        }
    }

    private void deleteVideoFiles(Video video) {
        String webappPath = getServletContext().getRealPath("");

        // Delete original file
        if (video.getOriginalPath() != null && !video.getOriginalPath().isEmpty()) {
            File origFile = new File(webappPath, video.getOriginalPath());
            if (origFile.exists()) {
                origFile.delete();
            }
        }

        // Delete thumbnail
        if (video.getThumbnailPath() != null && !video.getThumbnailPath().isEmpty()) {
            File thumbFile = new File(webappPath, video.getThumbnailPath());
            if (thumbFile.exists()) {
                thumbFile.delete();
            }
        }

        // Delete processed video files (all qualities)
        String[] qualities = {"144p", "240p", "360p", "480p", "720p", "1080p"};
        for (String quality : qualities) {
            String processedPath = "uploads/processed/" + quality + "/video_" + video.getId() + "_" + quality + ".mp4";
            File processedFile = new File(webappPath, processedPath);
            if (processedFile.exists()) {
                processedFile.delete();
            }
        }

        // Delete HLS files if exist
        String hlsPath = "uploads/hls/video_" + video.getId();
        File hlsDir = new File(webappPath, hlsPath);
        if (hlsDir.exists() && hlsDir.isDirectory()) {
            deleteDirectory(hlsDir);
        }
    }

    private void deleteDirectory(File directory) {
        File[] files = directory.listFiles();
        if (files != null) {
            for (File file : files) {
                if (file.isDirectory()) {
                    deleteDirectory(file);
                } else {
                    file.delete();
                }
            }
        }
        directory.delete();
    }
}

