package com.video.model;

import java.sql.Timestamp;

public class WorkerNode {
    private int id;
    private String workerName;
    private String ipAddress;
    private int tcpPort;
    private String status; // ONLINE, BUSY, OFFLINE
    private Integer currentJobId;
    private Timestamp lastPing;
    private int totalJobsProcessed;
    private Timestamp createdAt;

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getWorkerName() { return workerName; }
    public void setWorkerName(String workerName) { this.workerName = workerName; }

    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }

    public int getTcpPort() { return tcpPort; }
    public void setTcpPort(int tcpPort) { this.tcpPort = tcpPort; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Integer getCurrentJobId() { return currentJobId; }
    public void setCurrentJobId(Integer currentJobId) {
        this.currentJobId = currentJobId;
    }

    public Timestamp getLastPing() { return lastPing; }
    public void setLastPing(Timestamp lastPing) { this.lastPing = lastPing; }

    public int getTotalJobsProcessed() { return totalJobsProcessed; }
    public void setTotalJobsProcessed(int total) {
        this.totalJobsProcessed = total;
    }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public boolean isAlive() {
        if (lastPing == null) return false;
        long diff = System.currentTimeMillis() - lastPing.getTime();
        return diff < 30000; // 30 seconds timeout
    }
}