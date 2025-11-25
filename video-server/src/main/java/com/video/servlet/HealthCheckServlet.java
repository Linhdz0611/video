package com.video.servlet;

import com.google.gson.Gson;
import com.video.util.DatabaseUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.*;

/**
 * Health check endpoint for monitoring system status
 * Returns JSON with health status of all components
 */
@WebServlet("/health")
public class HealthCheckServlet extends HttpServlet {
    
    private final Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        
        Map<String, Object> health = new HashMap<>();
        boolean allHealthy = true;
        
        // Check database connectivity
        Map<String, Object> dbHealth = checkDatabase();
        health.put("database", dbHealth);
        if (!"UP".equals(dbHealth.get("status"))) {
            allHealthy = false;
        }
        
        // Check system resources
        Map<String, Object> systemHealth = checkSystem();
        health.put("system", systemHealth);
        if (!"UP".equals(systemHealth.get("status"))) {
            allHealthy = false;
        }
        
        // Check disk space
        Map<String, Object> diskHealth = checkDiskSpace();
        health.put("disk", diskHealth);
        if (!"UP".equals(diskHealth.get("status"))) {
            allHealthy = false;
        }
        
        // Overall status
        health.put("status", allHealthy ? "UP" : "DOWN");
        health.put("timestamp", new Date().toString());
        
        // Set response
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        
        if (allHealthy) {
            resp.setStatus(HttpServletResponse.SC_OK);
        } else {
            resp.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
        }
        
        resp.getWriter().write(gson.toJson(health));
    }
    
    /**
     * Check database connectivity
     */
    private Map<String, Object> checkDatabase() {
        Map<String, Object> result = new HashMap<>();
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                result.put("status", "UP");
                result.put("message", "Database connection successful");
                
                // Get connection pool stats
                result.put("poolStats", DatabaseUtil.getPoolStats());
            } else {
                result.put("status", "DOWN");
                result.put("message", "Database connection is closed");
            }
        } catch (SQLException e) {
            result.put("status", "DOWN");
            result.put("message", "Database connection failed: " + e.getMessage());
        }
        
        return result;
    }
    
    /**
     * Check system resources (memory, CPU)
     */
    private Map<String, Object> checkSystem() {
        Map<String, Object> result = new HashMap<>();
        Runtime runtime = Runtime.getRuntime();
        
        long maxMemory = runtime.maxMemory();
        long totalMemory = runtime.totalMemory();
        long freeMemory = runtime.freeMemory();
        long usedMemory = totalMemory - freeMemory;
        
        double memoryUsagePercent = (double) usedMemory / maxMemory * 100;
        
        Map<String, Object> memory = new HashMap<>();
        memory.put("maxMB", maxMemory / 1024 / 1024);
        memory.put("totalMB", totalMemory / 1024 / 1024);
        memory.put("usedMB", usedMemory / 1024 / 1024);
        memory.put("freeMB", freeMemory / 1024 / 1024);
        memory.put("usagePercent", String.format("%.2f", memoryUsagePercent));
        
        result.put("memory", memory);
        result.put("availableProcessors", runtime.availableProcessors());
        
        // Status based on memory usage
        if (memoryUsagePercent < 80) {
            result.put("status", "UP");
            result.put("message", "System resources healthy");
        } else if (memoryUsagePercent < 90) {
            result.put("status", "WARNING");
            result.put("message", "High memory usage");
        } else {
            result.put("status", "DOWN");
            result.put("message", "Critical memory usage");
        }
        
        return result;
    }
    
    /**
     * Check disk space
     */
    private Map<String, Object> checkDiskSpace() {
        Map<String, Object> result = new HashMap<>();
        
        try {
            java.io.File root = new java.io.File("/");
            long totalSpace = root.getTotalSpace();
            long freeSpace = root.getFreeSpace();
            long usedSpace = totalSpace - freeSpace;
            
            double usagePercent = (double) usedSpace / totalSpace * 100;
            
            result.put("totalGB", totalSpace / 1024 / 1024 / 1024);
            result.put("usedGB", usedSpace / 1024 / 1024 / 1024);
            result.put("freeGB", freeSpace / 1024 / 1024 / 1024);
            result.put("usagePercent", String.format("%.2f", usagePercent));
            
            if (usagePercent < 80) {
                result.put("status", "UP");
                result.put("message", "Disk space healthy");
            } else if (usagePercent < 90) {
                result.put("status", "WARNING");
                result.put("message", "Low disk space");
            } else {
                result.put("status", "DOWN");
                result.put("message", "Critical disk space");
            }
            
        } catch (Exception e) {
            result.put("status", "UNKNOWN");
            result.put("message", "Could not check disk space: " + e.getMessage());
        }
        
        return result;
    }
}

