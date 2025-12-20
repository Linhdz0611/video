package com.video.bo;

import java.util.List;

import com.video.dao.WorkerMetricsDAO;
import com.video.model.WorkerMetrics;

/**
 * Business Object for Worker Metrics operations
 */
public class WorkerMetricsBO {
    private WorkerMetricsDAO metricsDAO;

    public WorkerMetricsBO() {
        this.metricsDAO = new WorkerMetricsDAO();
    }

    /**
     * Save worker metrics with validation
     */
    public boolean saveMetrics(WorkerMetrics metrics) {
        if (metrics == null) {
            throw new IllegalArgumentException("Metrics cannot be null");
        }
        
        if (metrics.getWorkerId() <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        
        // Validate metrics values
        if (metrics.getCpuUsage() < 0 || metrics.getCpuUsage() > 100) {
            throw new IllegalArgumentException("CPU usage must be between 0 and 100");
        }
        
        if (metrics.getMemoryUsage() < 0 || metrics.getMemoryUsage() > 100) {
            throw new IllegalArgumentException("Memory usage must be between 0 and 100");
        }
        
        if (metrics.getDiskUsage() < 0 || metrics.getDiskUsage() > 100) {
            throw new IllegalArgumentException("Disk usage must be between 0 and 100");
        }
        
        return metricsDAO.save(metrics);
    }

    /**
     * Get latest metrics for a worker
     */
    public WorkerMetrics getLatestMetrics(int workerId) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        return metricsDAO.getLatestMetrics(workerId);
    }

    /**
     * Get metrics for a worker within time range
     */
    public List<WorkerMetrics> getMetricsByWorker(int workerId, long startTime, long endTime) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        
        if (startTime > endTime) {
            throw new IllegalArgumentException("Start time must be before end time");
        }
        
        return metricsDAO.getMetricsByWorker(workerId, startTime, endTime);
    }

    /**
     * Get latest metrics for all workers
     */
    public List<WorkerMetrics> getLatestMetricsForAllWorkers() {
        return metricsDAO.getLatestMetricsForAllWorkers();
    }

    /**
     * Calculate worker capacity score (0-100, higher is better)
     */
    public double calculateCapacityScore(WorkerMetrics metrics) {
        if (metrics == null) {
            return 0.0;
        }
        
        // Weighted capacity calculation
        // CPU: 40%, Memory: 40%, Disk: 20%
        double cpuScore = 100.0 - metrics.getCpuUsage();
        double memoryScore = 100.0 - metrics.getMemoryUsage();
        double diskScore = 100.0 - metrics.getDiskUsage();
        
        return (cpuScore * 0.4 + memoryScore * 0.4 + diskScore * 0.2);
    }

    /**
     * Check if worker is overloaded
     */
    public boolean isOverloaded(WorkerMetrics metrics) {
        if (metrics == null) {
            return true; // Consider null as overloaded
        }
        
        return metrics.getCpuUsage() > 80 || 
               metrics.getMemoryUsage() > 80 || 
               metrics.getDiskUsage() > 90;
    }

    /**
     * Check if worker is available for new jobs
     */
    public boolean isAvailable(WorkerMetrics metrics) {
        if (metrics == null) {
            return false;
        }
        
        return metrics.getCpuUsage() < 70 && 
               metrics.getMemoryUsage() < 70 && 
               metrics.getDiskUsage() < 85;
    }

    /**
     * Clean old metrics
     */
    public int cleanOldMetrics(int daysToKeep) {
        if (daysToKeep < 1) {
            throw new IllegalArgumentException("Days to keep must be at least 1");
        }
        return metricsDAO.cleanOldMetrics(daysToKeep);
    }
    
    /**
     * Get metrics for last N minutes
     */
    public List<WorkerMetrics> getMetricsForLastMinutes(int workerId, int minutes) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        if (minutes <= 0) {
            throw new IllegalArgumentException("Minutes must be positive");
        }
        
        long endTime = System.currentTimeMillis();
        long startTime = endTime - (minutes * 60 * 1000L);
        
        return metricsDAO.getMetricsByWorker(workerId, startTime, endTime);
    }
}

