package com.video.admin;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.video.bo.WorkerMetricsBO;
import com.video.dao.JobDAO;
import com.video.dao.WorkerDAO;
import com.video.model.Job;
import com.video.model.WorkerMetrics;
import com.video.model.WorkerNode;
import com.video.service.WorkerManagementService;

/**
 * REST API for worker management
 */
@WebServlet(name = "WorkerApiServlet", urlPatterns = {"/api/workers", "/api/workers/*"})
public class WorkerApiServlet extends HttpServlet {
    private WorkerManagementService workerService = new WorkerManagementService();
    private WorkerDAO workerDAO = new WorkerDAO();
    private WorkerMetricsBO metricsBO = new WorkerMetricsBO();
    private JobDAO jobDAO = new JobDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String pathInfo = req.getPathInfo();

        try {
            if (pathInfo == null || pathInfo.equals("/")) {
                // GET /api/workers - list all workers
                handleListWorkers(req, resp);
            } else {
                // GET /api/workers/{id} or /api/workers/{id}/metrics or /api/workers/{id}/jobs
                String[] parts = pathInfo.split("/");
                if (parts.length >= 2) {
                    int workerId = Integer.parseInt(parts[1]);
                    
                    if (parts.length == 2) {
                        // GET /api/workers/{id} - worker detail
                        handleWorkerDetail(workerId, resp);
                    } else if (parts[2].equals("metrics")) {
                        // GET /api/workers/{id}/metrics
                        handleWorkerMetrics(workerId, req, resp);
                    } else if (parts[2].equals("jobs")) {
                        // GET /api/workers/{id}/jobs
                        handleWorkerJobs(workerId, resp);
                    }
                }
            }
        } catch (Exception e) {
            JsonObject error = new JsonObject();
            error.addProperty("error", e.getMessage());
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().println(error.toString());
        }
    }

    private void handleListWorkers(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String status = req.getParameter("status");
        String search = req.getParameter("search");

        List<WorkerNode> workers;
        if ("online".equalsIgnoreCase(status)) {
            workers = workerService.getOnlineWorkers();
        } else {
            workers = workerService.getAllWorkers();
        }

        // Filter by search if provided
        if (search != null && !search.trim().isEmpty()) {
            String searchLower = search.toLowerCase();
            workers = workers.stream()
                .filter(w -> w.getWorkerName().toLowerCase().contains(searchLower) ||
                           w.getIpAddress().toLowerCase().contains(searchLower))
                .collect(java.util.stream.Collectors.toList());
        }

        JsonArray array = new JsonArray();
        for (WorkerNode w : workers) {
            JsonObject obj = workerToJson(w);
            
            // Add active jobs count
            int activeJobs = jobDAO.countActiveJobsByWorker(w.getId());
            obj.addProperty("activeJobs", activeJobs);
            
            // Add latest metrics if available
            WorkerMetrics metrics = metricsBO.getLatestMetrics(w.getId());
            if (metrics != null) {
                obj.addProperty("cpuUsage", metrics.getCpuUsage());
                obj.addProperty("ramUsage", metrics.getMemoryUsage());
                obj.addProperty("diskUsage", metrics.getDiskUsage());
            }
            
            array.add(obj);
        }

        resp.getWriter().println(array.toString());
    }

    private void handleWorkerDetail(int workerId, HttpServletResponse resp) throws IOException {
        WorkerNode worker = workerService.getWorker(workerId);
        
        if (worker == null) {
            JsonObject error = new JsonObject();
            error.addProperty("error", "Worker not found");
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().println(error.toString());
            return;
        }

        JsonObject obj = workerToJson(worker);
        
        // Add active jobs count
        int activeJobs = jobDAO.countActiveJobsByWorker(workerId);
        obj.addProperty("activeJobs", activeJobs);
        
        // Add latest metrics
        WorkerMetrics metrics = metricsBO.getLatestMetrics(workerId);
        if (metrics != null) {
            JsonObject metricsObj = new JsonObject();
            metricsObj.addProperty("cpuUsage", metrics.getCpuUsage());
            metricsObj.addProperty("ramUsage", metrics.getMemoryUsage());
            metricsObj.addProperty("diskUsage", metrics.getDiskUsage());
            metricsObj.addProperty("timestamp", metrics.getCreatedAt().getTime());
            obj.add("latestMetrics", metricsObj);
        }

        resp.getWriter().println(obj.toString());
    }

    private void handleWorkerMetrics(int workerId, HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String period = req.getParameter("period"); // "1m", "5m", "1h", "24h"
        
        List<WorkerMetrics> metricsList;
        if (period != null) {
            // Get metrics for specific period
            switch (period) {
                case "1m":
                    metricsList = metricsBO.getMetricsForLastMinutes(workerId, 1);
                    break;
                case "5m":
                    metricsList = metricsBO.getMetricsForLastMinutes(workerId, 5);
                    break;
                case "1h":
                    metricsList = metricsBO.getMetricsForLastMinutes(workerId, 60);
                    break;
                case "24h":
                    metricsList = metricsBO.getMetricsForLastMinutes(workerId, 1440);
                    break;
                default:
                    metricsList = metricsBO.getMetricsForLastMinutes(workerId, 5);
            }
        } else {
            metricsList = metricsBO.getMetricsForLastMinutes(workerId, 5);
        }

        JsonArray array = new JsonArray();
        for (WorkerMetrics m : metricsList) {
            JsonObject obj = new JsonObject();
            obj.addProperty("timestamp", m.getCreatedAt().getTime());
            obj.addProperty("cpuUsage", m.getCpuUsage());
            obj.addProperty("ramUsage", m.getMemoryUsage());
            obj.addProperty("diskUsage", m.getDiskUsage());
            array.add(obj);
        }

        resp.getWriter().println(array.toString());
    }

    private void handleWorkerJobs(int workerId, HttpServletResponse resp) throws IOException {
        // Get active jobs for this worker
        List<Job> jobs = jobDAO.findActiveJobsByWorker(workerId);

        JsonArray array = new JsonArray();
        for (Job job : jobs) {
            JsonObject obj = new JsonObject();
            obj.addProperty("jobId", job.getId());
            obj.addProperty("videoId", job.getVideoId());
            obj.addProperty("status", job.getStatus());
            obj.addProperty("createdAt", job.getCreatedAt() != null ? job.getCreatedAt().getTime() : 0);
            obj.addProperty("startedAt", job.getStartedAt() != null ? job.getStartedAt().getTime() : 0);
            array.add(obj);
        }

        resp.getWriter().println(array.toString());
    }

    private JsonObject workerToJson(WorkerNode w) {
        JsonObject obj = new JsonObject();
        obj.addProperty("id", w.getId());
        obj.addProperty("name", w.getWorkerName());
        obj.addProperty("ipAddress", w.getIpAddress());
        obj.addProperty("tcpPort", w.getTcpPort());
        obj.addProperty("status", w.getStatus());
        obj.addProperty("lastPing", w.getLastPing() != null ? w.getLastPing().getTime() : 0);
        obj.addProperty("totalJobsProcessed", w.getTotalJobsProcessed());
        obj.addProperty("createdAt", w.getCreatedAt() != null ? w.getCreatedAt().getTime() : 0);
        obj.addProperty("isAlive", w.isAlive());
        return obj;
    }
}
