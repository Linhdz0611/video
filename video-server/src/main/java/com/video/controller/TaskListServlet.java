package com.video.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.video.bo.JobBO;
import com.video.bo.VideoBO;
import com.video.model.Job;
import com.video.model.Video;

/**
 * Task List Servlet - Display all processing jobs/tasks
 */
@WebServlet("/tasks")
public class TaskListServlet extends HttpServlet {
    private JobBO jobBO = new JobBO();
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String userRole = (String) session.getAttribute("role");
        Integer userId = (Integer) session.getAttribute("userId");

        try {
            String statusFilter = req.getParameter("status");
            if (statusFilter == null || statusFilter.isEmpty()) {
                statusFilter = "all";
            }

            List<Job> jobs;
            
            if ("ADMIN".equals(userRole)) {
                // Admin sees all jobs
                if ("all".equals(statusFilter)) {
                    jobs = jobBO.getAllJobs();
                } else {
                    jobs = jobBO.getJobsByStatus(statusFilter);
                }
            } else {
                // User sees only their jobs
                List<Video> userVideos = videoBO.getUserVideos(userId);
                jobs = new java.util.ArrayList<>();
                
                for (Video video : userVideos) {
                    Job job = jobBO.getJobByVideoId(video.getId());
                    if (job != null) {
                        if ("all".equals(statusFilter) || statusFilter.equals(job.getStatus())) {
                            jobs.add(job);
                        }
                    }
                }
            }

            // Sort by created_at DESC (newest first)
            jobs.sort((j1, j2) -> {
                if (j1.getCreatedAt() == null) return 1;
                if (j2.getCreatedAt() == null) return -1;
                return j2.getCreatedAt().compareTo(j1.getCreatedAt());
            });

            req.setAttribute("jobs", jobs);
            req.setAttribute("statusFilter", statusFilter);
            req.setAttribute("isAdmin", "ADMIN".equals(userRole));

            // Statistics
            int totalJobs = jobs.size();
            int pendingJobs = (int) jobs.stream().filter(j -> "PENDING".equals(j.getStatus())).count();
            int runningJobs = (int) jobs.stream().filter(j -> "RUNNING".equals(j.getStatus())).count();
            int doneJobs = (int) jobs.stream().filter(j -> "DONE".equals(j.getStatus())).count();
            int failedJobs = (int) jobs.stream().filter(j -> "FAILED".equals(j.getStatus())).count();

            req.setAttribute("totalJobs", totalJobs);
            req.setAttribute("pendingJobs", pendingJobs);
            req.setAttribute("runningJobs", runningJobs);
            req.setAttribute("doneJobs", doneJobs);
            req.setAttribute("failedJobs", failedJobs);

            req.getRequestDispatcher("/WEB-INF/views/task-list.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Error loading tasks: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/task-list.jsp").forward(req, resp);
        }
    }
}

