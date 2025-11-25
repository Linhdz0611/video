package com.video.servlet;

import com.video.dao.JobDAO;
import com.video.dao.VideoDAO;
import com.video.dao.WorkerDAO;
import com.video.model.WorkerNode;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private VideoDAO videoDAO = new VideoDAO();
    private JobDAO jobDAO = new JobDAO();
    private WorkerDAO workerDAO = new WorkerDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Check authentication
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Check if user is admin
        String userRole = (String) session.getAttribute("userRole");
        if (!"ADMIN".equals(userRole)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("Access Denied");
            return;
        }

        // Get statistics
        int totalVideos = videoDAO.countAll();
        int completedVideos = videoDAO.countByStatus("COMPLETED");
        int pendingVideos = videoDAO.countByStatus("PENDING");
        int failedVideos = videoDAO.countByStatus("FAILED");
        int processingVideos = videoDAO.countByStatus("PROCESSING");

        int totalJobs = jobDAO.countAll();
        int completedJobs = jobDAO.countByStatus("DONE");
        int processingJobs = jobDAO.countByStatus("RUNNING");

        List<WorkerNode> workers = workerDAO.findAllWorkers();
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
        req.setAttribute("totalWorkers", workers.size());
        req.setAttribute("onlineWorkers", onlineWorkers);

        req.getRequestDispatcher("/WEB-INF/views/admin-dashboard.jsp").forward(req, resp);
    }
}
