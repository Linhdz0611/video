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
import com.video.bo.WorkerMetricsBO;
import com.video.model.WorkerMetrics;

/**
 * Worker Metrics Servlet - API for worker metrics
 */
@WebServlet("/api/worker-metrics")
public class WorkerMetricsServlet extends HttpServlet {
    private WorkerMetricsBO metricsBO = new WorkerMetricsBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Unauthorized");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"ADMIN".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        String action = req.getParameter("action");
        String workerIdStr = req.getParameter("workerId");

        try {
            if ("latest".equals(action)) {
                // Get latest metrics for all workers
                List<WorkerMetrics> metrics = metricsBO.getLatestMetricsForAllWorkers();
                JsonArray jsonArray = new JsonArray();
                
                for (WorkerMetrics m : metrics) {
                    JsonObject obj = new JsonObject();
                    obj.addProperty("workerId", m.getWorkerId());
                    obj.addProperty("cpuUsage", m.getCpuUsage());
                    obj.addProperty("memoryTotal", m.getMemoryTotal());
                    obj.addProperty("memoryUsed", m.getMemoryUsed());
                    obj.addProperty("memoryUsage", m.getMemoryUsage());
                    obj.addProperty("diskTotal", m.getDiskTotal());
                    obj.addProperty("diskUsed", m.getDiskUsed());
                    obj.addProperty("diskUsage", m.getDiskUsage());
                    obj.addProperty("capacityScore", metricsBO.calculateCapacityScore(m));
                    obj.addProperty("isOverloaded", metricsBO.isOverloaded(m));
                    obj.addProperty("isAvailable", metricsBO.isAvailable(m));
                    obj.addProperty("timestamp", m.getTimestamp());
                    jsonArray.add(obj);
                }
                
                out.println(jsonArray.toString());
            } else if (workerIdStr != null) {
                // Get metrics for specific worker
                int workerId = Integer.parseInt(workerIdStr);
                WorkerMetrics metrics = metricsBO.getLatestMetrics(workerId);
                
                if (metrics != null) {
                    JsonObject obj = new JsonObject();
                    obj.addProperty("workerId", metrics.getWorkerId());
                    obj.addProperty("cpuUsage", metrics.getCpuUsage());
                    obj.addProperty("memoryTotal", metrics.getMemoryTotal());
                    obj.addProperty("memoryUsed", metrics.getMemoryUsed());
                    obj.addProperty("memoryUsage", metrics.getMemoryUsage());
                    obj.addProperty("diskTotal", metrics.getDiskTotal());
                    obj.addProperty("diskUsed", metrics.getDiskUsed());
                    obj.addProperty("diskUsage", metrics.getDiskUsage());
                    obj.addProperty("capacityScore", metricsBO.calculateCapacityScore(metrics));
                    obj.addProperty("isOverloaded", metricsBO.isOverloaded(metrics));
                    obj.addProperty("isAvailable", metricsBO.isAvailable(metrics));
                    obj.addProperty("timestamp", metrics.getTimestamp());
                    out.println(obj.toString());
                } else {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    out.println("{\"error\": \"No metrics found for worker\"}");
                }
            } else {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.println("{\"error\": \"Invalid request\"}");
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.println("{\"error\": \"" + e.getMessage() + "\"}");
        }
        
        out.flush();
    }
}

