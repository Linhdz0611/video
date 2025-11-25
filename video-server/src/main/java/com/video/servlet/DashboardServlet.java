package com.video.servlet;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.video.dao.JobDAO;
import com.video.dao.WorkerDAO;
import com.video.model.WorkerNode;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private WorkerDAO workerDAO = new WorkerDAO();
    private JobDAO jobDAO = new JobDAO();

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

        // Get ALL workers (not just online) so dashboard shows all registered workers
        List<WorkerNode> workers = workerDAO.findAllWorkers();

        System.out.println("=== DASHBOARD DEBUG ===");
        System.out.println("Total workers in database: " + workers.size());
        for (WorkerNode w : workers) {
            System.out.println("  Worker: " + w.getWorkerName() +
                             " | Status: " + w.getStatus() +
                             " | Last Ping: " + w.getLastPing() +
                             " | Alive: " + w.isAlive());
        }
        System.out.println("======================");

        req.setAttribute("workers", workers);
        req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);
    }
}

