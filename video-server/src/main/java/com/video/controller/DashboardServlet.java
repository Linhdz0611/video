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
import com.video.bo.WorkerBO;
import com.video.model.WorkerNode;

/**
 * Dashboard Servlet - Admin dashboard with statistics
 */
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private WorkerBO workerBO = new WorkerBO();
    private JobBO jobBO = new JobBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"ADMIN".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }

        // Get all workers using BO
        List<WorkerNode> workers = workerBO.getAllWorkers();
        
        // Get video statistics using VideoBO
        com.video.bo.VideoBO videoBO = new com.video.bo.VideoBO();
        int totalVideos = videoBO.countAll();
        int completedVideos = videoBO.countByStatus("COMPLETED");
        int pendingVideos = videoBO.countByStatus("PENDING");
        int failedVideos = videoBO.countByStatus("FAILED");
        int processingVideos = videoBO.countByStatus("PROCESSING");
        
        // Get job statistics using BO
        int totalJobs = jobBO.countAll();
        int pendingJobs = jobBO.countByStatus("PENDING");
        int completedJobs = jobBO.countByStatus("DONE");
        int runningJobs = jobBO.countByStatus("RUNNING");
        int failedJobs = jobBO.countByStatus("FAILED");

        req.setAttribute("workers", workers);
        req.setAttribute("totalVideos", totalVideos);
        req.setAttribute("completedVideos", completedVideos);
        req.setAttribute("pendingVideos", pendingVideos);
        req.setAttribute("failedVideos", failedVideos);
        req.setAttribute("processingVideos", processingVideos);
        req.setAttribute("totalJobs", totalJobs);
        req.setAttribute("pendingJobs", pendingJobs);
        req.setAttribute("completedJobs", completedJobs);
        req.setAttribute("runningJobs", runningJobs);
        req.setAttribute("failedJobs", failedJobs);
        
        // Use admin-dashboard.jsp (unified dashboard)
        req.getRequestDispatcher("/WEB-INF/views/admin-dashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}

