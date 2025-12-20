package com.video.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.video.bo.JobBO;
import com.video.bo.WorkerBO;
import com.video.model.WorkerNode;

/**
 * Worker Management Servlet - Manages worker nodes
 */
@WebServlet("/workers")
public class WorkerManagementServlet extends HttpServlet {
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

        String userRole = (String) session.getAttribute("role");
        if (!"ADMIN".equals(userRole)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("Access Denied");
            return;
        }

        String action = req.getParameter("action");

        if ("json".equals(action)) {
            // Return JSON data for AJAX
            resp.setContentType("application/json;charset=UTF-8");
            PrintWriter out = resp.getWriter();

            List<WorkerNode> workers = workerBO.getAllWorkers();

            JsonArray jsonArray = new JsonArray();
            for (WorkerNode worker : workers) {
                JsonObject obj = new JsonObject();
                obj.addProperty("id", worker.getId());
                obj.addProperty("name", worker.getWorkerName());
                obj.addProperty("ip", worker.getIpAddress());
                obj.addProperty("port", worker.getTcpPort());
                obj.addProperty("status", worker.getStatus());
                obj.addProperty("isAlive", worker.isAlive());
                obj.addProperty("totalJobs", worker.getTotalJobsProcessed());
                obj.addProperty("lastPing", worker.getLastPing() != null ? 
                    worker.getLastPing().toString() : "N/A");

                // Count active jobs using BO
                int activeJobs = jobBO.countByWorkerAndStatus(worker.getId(), "RUNNING");
                obj.addProperty("activeJobs", activeJobs);

                jsonArray.add(obj);
            }

            out.println(jsonArray.toString());
            out.flush();
        } else {
            // Show worker management page
            req.getRequestDispatcher("/WEB-INF/views/workers.jsp").forward(req, resp);
        }
    }
}

