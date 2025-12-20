package com.video.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.bo.JobBO;
import com.video.bo.VideoBO;
import com.video.model.Job;
import com.video.model.Video;

/**
 * Job Progress API - Get encoding progress for a video/job
 */
@WebServlet("/api/job-progress")
public class JobProgressServlet extends HttpServlet {
    private JobBO jobBO = new JobBO();
    private VideoBO videoBO = new VideoBO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String videoIdStr = req.getParameter("videoId");
        String jobIdStr = req.getParameter("jobId");

        try {
            JsonObject response = new JsonObject();

            if (jobIdStr != null && !jobIdStr.isEmpty()) {
                // Get progress by job ID
                int jobId = Integer.parseInt(jobIdStr);
                Job job = jobBO.getJob(jobId);
                
                if (job == null) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    response.addProperty("error", "Job not found");
                    resp.getWriter().write(gson.toJson(response));
                    return;
                }

                response = buildProgressResponse(job);

            } else if (videoIdStr != null && !videoIdStr.isEmpty()) {
                // Get progress by video ID
                int videoId = Integer.parseInt(videoIdStr);
                Video video = videoBO.getVideo(videoId);
                
                if (video == null) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    response.addProperty("error", "Video not found");
                    resp.getWriter().write(gson.toJson(response));
                    return;
                }

                Job job = jobBO.getJobByVideoId(videoId);
                if (job != null) {
                    response = buildProgressResponse(job);
                } else {
                    // No job found, return video status
                    response.addProperty("status", video.getStatus());
                    response.addProperty("progress", video.getStatus().equals("COMPLETED") ? 100 : 
                                       video.getStatus().equals("PROCESSING") ? 50 : 0);
                    response.addProperty("message", "No active job found");
                }

            } else {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.addProperty("error", "videoId or jobId parameter required");
                resp.getWriter().write(gson.toJson(response));
                return;
            }

            resp.getWriter().write(gson.toJson(response));

        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Invalid ID format");
            resp.getWriter().write(gson.toJson(error));
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            JsonObject error = new JsonObject();
            error.addProperty("error", e.getMessage());
            resp.getWriter().write(gson.toJson(error));
        }
    }

    private JsonObject buildProgressResponse(Job job) {
        JsonObject response = new JsonObject();
        response.addProperty("jobId", job.getId());
        response.addProperty("videoId", job.getVideoId());
        response.addProperty("status", job.getStatus());
        
        // Calculate progress percentage based on status
        int progress = 0;
        String message = "";
        
        switch (job.getStatus()) {
            case "PENDING":
                progress = 0;
                message = "Waiting to start processing";
                break;
            case "RUNNING":
                progress = 50; // Can be enhanced with actual task progress
                message = "Processing in progress";
                break;
            case "DONE":
                progress = 100;
                message = "Processing completed successfully";
                break;
            case "FAILED":
                progress = 0;
                message = job.getErrorMessage() != null ? job.getErrorMessage() : "Processing failed";
                break;
            default:
                progress = 0;
                message = "Unknown status";
        }
        
        response.addProperty("progress", progress);
        response.addProperty("message", message);
        
        if (job.getStartedAt() != null) {
            response.addProperty("startedAt", job.getStartedAt().toString());
        }
        if (job.getCompletedAt() != null) {
            response.addProperty("completedAt", job.getCompletedAt().toString());
        }
        if (job.getErrorMessage() != null && !job.getErrorMessage().isEmpty()) {
            response.addProperty("error", job.getErrorMessage());
        }
        
        return response;
    }
}

