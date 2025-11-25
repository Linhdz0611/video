package com.video.servlet;

import java.io.File;
import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.video.dao.JobDAO;
import com.video.dao.VideoDAO;
import com.video.model.Video;

@WebServlet("/delete-video")
public class DeleteVideoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        String userRole = (String) session.getAttribute("userRole");

        // Check if user is logged in
        if (userId == null) {
            response.sendRedirect("login");
            return;
        }

        String videoIdStr = request.getParameter("videoId");
        if (videoIdStr == null || videoIdStr.trim().isEmpty()) {
            response.sendRedirect("video-list");
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            VideoDAO videoDAO = new VideoDAO();
            Video video = videoDAO.findById(videoId);

            if (video == null) {
                response.sendRedirect("video-list?error=not_found");
                return;
            }

            // Check authorization: owner or admin can delete
            if (video.getOwnerId() != userId && !"ADMIN".equals(userRole)) {
                response.sendRedirect("video-list?error=unauthorized");
                return;
            }

            // Delete video files from filesystem
            deleteVideoFiles(video);

            // Delete associated jobs
            JobDAO jobDAO = new JobDAO();
            jobDAO.deleteByVideoId(videoId);

            // Delete video from database
            boolean deleted = videoDAO.delete(videoId);

            if (deleted) {
                response.sendRedirect("video-list?success=deleted");
            } else {
                response.sendRedirect("video-list?error=delete_failed");
            }

        } catch (NumberFormatException e) {
            response.sendRedirect("video-list?error=invalid_id");
        }
    }

    private void deleteVideoFiles(Video video) {
        String webappPath = getServletContext().getRealPath("/");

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

        // Delete processed video files (144p, 360p, 720p)
        String[] qualities = {"144p", "360p", "720p"};
        for (String quality : qualities) {
            String processedPath = "uploads/processed/" + quality + "/video_" + video.getId() + "_" + quality + ".mp4";
            File processedFile = new File(webappPath, processedPath);
            if (processedFile.exists()) {
                processedFile.delete();
            }
        }
    }
}
