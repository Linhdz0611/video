package com.video.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.Gson;
import com.video.util.DatabaseUtil;
import com.video.util.LogUtil;

/**
 * Statistics Servlet - API endpoint for system statistics
 */
@WebServlet("/api/statistics")
public class StatisticsServlet extends HttpServlet {
    private final Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String type = req.getParameter("type");
        
        try {
            Map<String, Object> stats = new HashMap<>();
            
            if ("overview".equals(type) || type == null) {
                stats.put("overview", getOverviewStats());
            }
            
            if ("jobs".equals(type) || type == null) {
                stats.put("jobs", getJobStats());
            }
            
            if ("workers".equals(type) || type == null) {
                stats.put("workers", getWorkerStats());
            }
            
            if ("performance".equals(type) || type == null) {
                stats.put("performance", getPerformanceStats());
            }
            
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");
            resp.getWriter().write(gson.toJson(stats));
            
        } catch (Exception e) {
            LogUtil.error("StatisticsServlet", "Error fetching statistics", e);
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"" + e.getMessage() + "\"}");
        }
    }
    
    private Map<String, Object> getOverviewStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {
            
            ResultSet rs = stmt.executeQuery(
                "SELECT " +
                "(SELECT COUNT(*) FROM users) as total_users, " +
                "(SELECT COUNT(*) FROM videos) as total_videos, " +
                "(SELECT COUNT(*) FROM jobs) as total_jobs, " +
                "(SELECT COUNT(*) FROM worker_nodes) as total_workers"
            );
            
            if (rs.next()) {
                stats.put("totalUsers", rs.getInt("total_users"));
                stats.put("totalVideos", rs.getInt("total_videos"));
                stats.put("totalJobs", rs.getInt("total_jobs"));
                stats.put("totalWorkers", rs.getInt("total_workers"));
            }
            rs.close();
            
            rs = stmt.executeQuery(
                "SELECT COALESCE(SUM(file_size), 0) as total_storage FROM videos"
            );
            if (rs.next()) {
                stats.put("totalStorageBytes", rs.getLong("total_storage"));
            }
            rs.close();
        }
        
        return stats;
    }
    
    private Map<String, Object> getJobStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {
            
            ResultSet rs = stmt.executeQuery(
                "SELECT status, COUNT(*) as count FROM jobs GROUP BY status"
            );
            
            Map<String, Integer> statusCounts = new HashMap<>();
            while (rs.next()) {
                statusCounts.put(rs.getString("status"), rs.getInt("count"));
            }
            stats.put("byStatus", statusCounts);
            rs.close();
            
            rs = stmt.executeQuery(
                "SELECT AVG(TIMESTAMPDIFF(SECOND, started_at, completed_at)) as avg_time " +
                "FROM jobs WHERE status = 'DONE' AND started_at IS NOT NULL"
            );
            if (rs.next()) {
                stats.put("avgProcessingTimeSeconds", rs.getDouble("avg_time"));
            }
            rs.close();
            
            rs = stmt.executeQuery(
                "SELECT COUNT(*) as count FROM jobs " +
                "WHERE created_at > DATE_SUB(NOW(), INTERVAL 24 HOUR)"
            );
            if (rs.next()) {
                stats.put("last24Hours", rs.getInt("count"));
            }
            rs.close();
        }
        
        return stats;
    }
    
    private Map<String, Object> getWorkerStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {
            
            ResultSet rs = stmt.executeQuery(
                "SELECT status, COUNT(*) as count FROM worker_nodes GROUP BY status"
            );
            
            Map<String, Integer> statusCounts = new HashMap<>();
            while (rs.next()) {
                statusCounts.put(rs.getString("status"), rs.getInt("count"));
            }
            stats.put("byStatus", statusCounts);
            rs.close();
            
            rs = stmt.executeQuery(
                "SELECT SUM(total_jobs_processed) as total FROM worker_nodes"
            );
            if (rs.next()) {
                stats.put("totalJobsProcessed", rs.getInt("total"));
            }
            rs.close();
        }
        
        return stats;
    }
    
    private Map<String, Object> getPerformanceStats() {
        Map<String, Object> stats = new HashMap<>();
        stats.put("connectionPool", DatabaseUtil.getPoolStats());
        
        Runtime runtime = Runtime.getRuntime();
        Map<String, Object> memory = new HashMap<>();
        memory.put("totalMB", runtime.totalMemory() / 1024 / 1024);
        memory.put("freeMB", runtime.freeMemory() / 1024 / 1024);
        memory.put("usedMB", (runtime.totalMemory() - runtime.freeMemory()) / 1024 / 1024);
        memory.put("maxMB", runtime.maxMemory() / 1024 / 1024);
        stats.put("memory", memory);
        
        return stats;
    }
}

