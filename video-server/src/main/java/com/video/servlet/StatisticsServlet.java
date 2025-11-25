package com.video.servlet;

import com.google.gson.Gson;
import com.video.dao.*;
import com.video.util.DatabaseUtil;
import com.video.util.LogUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

/**
 * API endpoint for system statistics and metrics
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
            
            // Send JSON response
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");
            resp.getWriter().write(gson.toJson(stats));
            
        } catch (Exception e) {
            LogUtil.error("StatisticsServlet", "Error fetching statistics", e);
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"" + e.getMessage() + "\"}");
        }
    }
    
    /**
     * Get overview statistics
     */
    private Map<String, Object> getOverviewStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Total counts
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
            
            // Storage usage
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
    
    /**
     * Get job statistics
     */
    private Map<String, Object> getJobStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Job status breakdown
            ResultSet rs = stmt.executeQuery(
                "SELECT status, COUNT(*) as count FROM jobs GROUP BY status"
            );
            
            Map<String, Integer> statusCounts = new HashMap<>();
            while (rs.next()) {
                statusCounts.put(rs.getString("status"), rs.getInt("count"));
            }
            stats.put("byStatus", statusCounts);
            rs.close();
            
            // Average processing time
            rs = stmt.executeQuery(
                "SELECT AVG(TIMESTAMPDIFF(SECOND, started_at, completed_at)) as avg_time " +
                "FROM jobs WHERE status = 'DONE' AND started_at IS NOT NULL"
            );
            if (rs.next()) {
                stats.put("avgProcessingTimeSeconds", rs.getDouble("avg_time"));
            }
            rs.close();
            
            // Jobs in last 24 hours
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
    
    /**
     * Get worker statistics
     */
    private Map<String, Object> getWorkerStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Worker status breakdown
            ResultSet rs = stmt.executeQuery(
                "SELECT status, COUNT(*) as count FROM worker_nodes GROUP BY status"
            );
            
            Map<String, Integer> statusCounts = new HashMap<>();
            while (rs.next()) {
                statusCounts.put(rs.getString("status"), rs.getInt("count"));
            }
            stats.put("byStatus", statusCounts);
            rs.close();
            
            // Total jobs processed by all workers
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
    
    /**
     * Get performance metrics
     */
    private Map<String, Object> getPerformanceStats() throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        
        // Database connection pool stats
        stats.put("connectionPool", DatabaseUtil.getPoolStats());
        
        // System metrics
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

