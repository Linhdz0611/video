package com.video.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Video Status API - Get video status for AJAX updates
 */
@WebServlet("/api/video-status")
public class VideoStatusServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String videoIdStr = req.getParameter("id");
        
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Video ID required");
            resp.getWriter().write(gson.toJson(error));
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoBO.getVideo(videoId);

            if (video == null) {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                JsonObject error = new JsonObject();
                error.addProperty("error", "Video not found");
                resp.getWriter().write(gson.toJson(error));
                return;
            }

            JsonObject response = new JsonObject();
            response.addProperty("id", video.getId());
            response.addProperty("status", video.getStatus());
            
            // Get job progress if processing
            if ("PENDING".equals(video.getStatus()) || "PROCESSING".equals(video.getStatus())) {
                com.video.bo.JobBO jobBO = new com.video.bo.JobBO();
                com.video.model.Job job = jobBO.getJobByVideoId(videoId);
                if (job != null) {
                    response.addProperty("jobId", job.getId());
                    response.addProperty("jobStatus", job.getStatus());
                }
            }

            resp.getWriter().write(gson.toJson(response));

        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Invalid video ID format");
            resp.getWriter().write(gson.toJson(error));
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            JsonObject error = new JsonObject();
            error.addProperty("error", e.getMessage());
            resp.getWriter().write(gson.toJson(error));
        }
    }
}

