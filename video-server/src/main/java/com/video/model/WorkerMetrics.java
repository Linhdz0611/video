package com.video.model;

import java.sql.Timestamp;

/**
 * Worker Metrics Model - System metrics from workers
 */
public class WorkerMetrics {
    private long id;
    private int workerId;
    private double cpuUsage;
    private long memoryTotal;
    private long memoryUsed;
    private double memoryUsage;
    private long diskTotal;
    private long diskUsed;
    private double diskUsage;
    private long networkInBytes;
    private long networkOutBytes;
    private long timestamp;
    private Timestamp createdAt;

    // Getters and Setters
    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public int getWorkerId() { return workerId; }
    public void setWorkerId(int workerId) { this.workerId = workerId; }

    public double getCpuUsage() { return cpuUsage; }
    public void setCpuUsage(double cpuUsage) { this.cpuUsage = cpuUsage; }

    public long getMemoryTotal() { return memoryTotal; }
    public void setMemoryTotal(long memoryTotal) { this.memoryTotal = memoryTotal; }

    public long getMemoryUsed() { return memoryUsed; }
    public void setMemoryUsed(long memoryUsed) { this.memoryUsed = memoryUsed; }

    public double getMemoryUsage() { return memoryUsage; }
    public void setMemoryUsage(double memoryUsage) { this.memoryUsage = memoryUsage; }

    public long getDiskTotal() { return diskTotal; }
    public void setDiskTotal(long diskTotal) { this.diskTotal = diskTotal; }

    public long getDiskUsed() { return diskUsed; }
    public void setDiskUsed(long diskUsed) { this.diskUsed = diskUsed; }

    public double getDiskUsage() { return diskUsage; }
    public void setDiskUsage(double diskUsage) { this.diskUsage = diskUsage; }

    public long getNetworkInBytes() { return networkInBytes; }
    public void setNetworkInBytes(long networkInBytes) { this.networkInBytes = networkInBytes; }

    public long getNetworkOutBytes() { return networkOutBytes; }
    public void setNetworkOutBytes(long networkOutBytes) { this.networkOutBytes = networkOutBytes; }

    public long getTimestamp() { return timestamp; }
    public void setTimestamp(long timestamp) { this.timestamp = timestamp; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}

