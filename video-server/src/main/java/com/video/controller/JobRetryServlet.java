package com.video.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.bo.JobBO;

/**
 * Job Retry API - Retry failed jobs
 */
@WebServlet("/api/job-retry")
public class JobRetryServlet extends HttpServlet {
    private JobBO jobBO = new JobBO();
    private Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("error", "Unauthorized");
            resp.setContentType("application/json");
            resp.getWriter().write(gson.toJson(error));
            return;
        }

        String userRole = (String) session.getAttribute("role");
        if (!"ADMIN".equals(userRole)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("error", "Admin access required");
            resp.setContentType("application/json");
            resp.getWriter().write(gson.toJson(error));
            return;
        }

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String jobIdStr = req.getParameter("jobId");
        
        if (jobIdStr == null || jobIdStr.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("error", "Job ID required");
            resp.getWriter().write(gson.toJson(error));
            return;
        }

        try {
            int jobId = Integer.parseInt(jobIdStr);
            boolean success = jobBO.retryJob(jobId);

            JsonObject response = new JsonObject();
            if (success) {
                response.addProperty("success", true);
                response.addProperty("message", "Job retried successfully");
            } else {
                response.addProperty("success", false);
                response.addProperty("error", "Failed to retry job");
            }
            
            resp.getWriter().write(gson.toJson(response));

        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("error", "Invalid job ID format");
            resp.getWriter().write(gson.toJson(error));
        } catch (IllegalArgumentException | IllegalStateException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("error", e.getMessage());
            resp.getWriter().write(gson.toJson(error));
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("error", "Internal server error: " + e.getMessage());
            resp.getWriter().write(gson.toJson(error));
        }
    }
}

