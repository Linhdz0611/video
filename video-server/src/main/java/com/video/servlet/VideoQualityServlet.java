package com.video.servlet;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.video.dao.VideoDAO;
import com.video.model.Video;

/**
 * Check available video qualities
 */
@WebServlet("/api/video-qualities")
public class VideoQualityServlet extends HttpServlet {
    private VideoDAO videoDAO = new VideoDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        String videoIdStr = req.getParameter("videoId");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoDAO.findById(videoId);

            if (video == null) {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            // Check which qualities are available
            List<QualityInfo> availableQualities = new ArrayList<>();
            String[] qualities = {"720p", "360p", "144p"};
            String webappPath = getServletContext().getRealPath("");

            for (String quality : qualities) {
                String filePath = "uploads/processed/" + quality + "/video_" + videoId + "_" + quality + ".mp4";
                File file = new File(webappPath, filePath);
                
                QualityInfo info = new QualityInfo();
                info.quality = quality;
                info.available = file.exists();
                info.fileSize = file.exists() ? file.length() : 0;
                
                availableQualities.add(info);
            }

            // Return JSON response
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");
            resp.getWriter().write(gson.toJson(availableQualities));

        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
    }

    private static class QualityInfo {
        String quality;
        boolean available;
        long fileSize;
    }
}
