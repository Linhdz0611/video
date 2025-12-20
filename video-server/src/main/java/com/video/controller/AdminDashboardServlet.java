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
import com.video.bo.WorkerBO;
import com.video.model.WorkerNode;

/**
 * Admin Dashboard Servlet - Enhanced admin dashboard
 */
@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();
    private JobBO jobBO = new JobBO();
    private WorkerBO workerBO = new WorkerBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String userRole = (String) session.getAttribute("role");
        if (!"ADMIN".equals(userRole)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("Access Denied");
            return;
        }

        // Get statistics using BO
        int totalVideos = videoBO.countAll();
        int completedVideos = videoBO.countByStatus("COMPLETED");
        int pendingVideos = videoBO.countByStatus("PENDING");
        int failedVideos = videoBO.countByStatus("FAILED");
        int processingVideos = videoBO.countByStatus("PROCESSING");

        int totalJobs = jobBO.countAll();
        int completedJobs = jobBO.countByStatus("DONE");
        int processingJobs = jobBO.countByStatus("RUNNING");
        int pendingJobs = jobBO.countByStatus("PENDING");

        List<WorkerNode> workers = workerBO.getAllWorkers();
        int onlineWorkers = (int) workers.stream().filter(WorkerNode::isAlive).count();

        // Set attributes
        req.setAttribute("totalVideos", totalVideos);
        req.setAttribute("completedVideos", completedVideos);
        req.setAttribute("pendingVideos", pendingVideos);
        req.setAttribute("failedVideos", failedVideos);
        req.setAttribute("processingVideos", processingVideos);
        req.setAttribute("totalJobs", totalJobs);
        req.setAttribute("completedJobs", completedJobs);
        req.setAttribute("processingJobs", processingJobs);
        req.setAttribute("pendingJobs", pendingJobs);
        req.setAttribute("totalWorkers", workers.size());
        req.setAttribute("onlineWorkers", onlineWorkers);
        req.setAttribute("workers", workers);

        // Redirect to unified dashboard
        resp.sendRedirect(req.getContextPath() + "/dashboard");
    }
}

