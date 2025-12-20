package com.video.bo;

import java.util.List;

import com.video.dao.WorkerDAO;
import com.video.model.WorkerNode;

/**
 * Business Object for Worker operations
 * Contains business logic and validation for worker management
 */
public class WorkerBO {
    private WorkerDAO workerDAO;

    public WorkerBO() {
        this.workerDAO = new WorkerDAO();
    }

    /**
     * Register or update worker with validation
     */
    public WorkerNode registerWorker(String workerName, String ipAddress, int tcpPort) {
        validateWorkerInfo(workerName, ipAddress, tcpPort);
        
        WorkerNode worker = new WorkerNode();
        worker.setWorkerName(workerName);
        worker.setIpAddress(ipAddress);
        worker.setTcpPort(tcpPort);
        worker.setStatus("ONLINE");
        
        // Use register method which handles both create and update
        int workerId = workerDAO.register(worker);
        if (workerId > 0) {
            worker.setId(workerId);
            return worker;
        }
        
        return null;
    }

    /**
     * Update worker status
     */
    public boolean updateWorkerStatus(int workerId, String status) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        
        // Validate status values
        String[] validStatuses = {"ONLINE", "OFFLINE", "BUSY", "ERROR"};
        boolean isValid = false;
        for (String validStatus : validStatuses) {
            if (validStatus.equals(status)) {
                isValid = true;
                break;
            }
        }
        
        if (!isValid) {
            throw new IllegalArgumentException("Invalid status: " + status);
        }
        
        // Use updateHeartbeat which also updates status
        return workerDAO.updateHeartbeat(workerId, status);
    }

    /**
     * Get all workers
     */
    public List<WorkerNode> getAllWorkers() {
        return workerDAO.findAllWorkers();
    }

    /**
     * Get online workers only
     */
    public List<WorkerNode> getOnlineWorkers() {
        return workerDAO.findOnlineWorkers();
    }

    /**
     * Get worker by ID
     */
    public WorkerNode getWorker(int workerId) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        return workerDAO.findById(workerId);
    }

    /**
     * Get worker by name
     * Note: WorkerDAO doesn't have findByWorkerName, so we search through all workers
     */
    public WorkerNode getWorkerByName(String workerName) {
        if (workerName == null || workerName.trim().isEmpty()) {
            throw new IllegalArgumentException("Worker name cannot be empty");
        }
        
        // Search through all workers
        List<WorkerNode> workers = getAllWorkers();
        for (WorkerNode worker : workers) {
            if (workerName.equals(worker.getWorkerName())) {
                return worker;
            }
        }
        return null;
    }

    /**
     * Check if worker is alive (ping within last 60 seconds)
     */
    public boolean isWorkerAlive(int workerId) {
        WorkerNode worker = getWorker(workerId);
        return worker != null && worker.isAlive();
    }

    /**
     * Get worker statistics
     */
    public WorkerStatistics getWorkerStatistics() {
        List<WorkerNode> allWorkers = getAllWorkers();
        List<WorkerNode> onlineWorkers = getOnlineWorkers();
        
        WorkerStatistics stats = new WorkerStatistics();
        stats.setTotal(allWorkers.size());
        stats.setOnline(onlineWorkers.size());
        stats.setOffline(allWorkers.size() - onlineWorkers.size());
        
        int totalJobsProcessed = 0;
        for (WorkerNode worker : allWorkers) {
            totalJobsProcessed += worker.getTotalJobsProcessed();
        }
        stats.setTotalJobsProcessed(totalJobsProcessed);
        
        return stats;
    }

    /**
     * Mark worker as offline if no ping received
     */
    public void markInactiveWorkersOffline() {
        List<WorkerNode> workers = getAllWorkers();
        long currentTime = System.currentTimeMillis();
        long timeout = 60 * 1000; // 60 seconds
        
        for (WorkerNode worker : workers) {
            if (worker.getLastPing() != null) {
                long timeSinceLastPing = currentTime - worker.getLastPing().getTime();
                if (timeSinceLastPing > timeout && ("ONLINE".equals(worker.getStatus()) || "BUSY".equals(worker.getStatus()))) {
                    updateWorkerStatus(worker.getId(), "OFFLINE");
                }
            } else if ("ONLINE".equals(worker.getStatus()) || "BUSY".equals(worker.getStatus())) {
                // Worker has never pinged but is marked online - mark as offline
                updateWorkerStatus(worker.getId(), "OFFLINE");
            }
        }
    }

    /**
     * Validate worker information
     */
    private void validateWorkerInfo(String workerName, String ipAddress, int tcpPort) {
        if (workerName == null || workerName.trim().isEmpty()) {
            throw new IllegalArgumentException("Worker name cannot be empty");
        }
        
        if (ipAddress == null || ipAddress.trim().isEmpty()) {
            throw new IllegalArgumentException("IP address cannot be empty");
        }
        
        // Basic IP validation
        if (!isValidIP(ipAddress)) {
            throw new IllegalArgumentException("Invalid IP address format");
        }
        
        if (tcpPort <= 0 || tcpPort > 65535) {
            throw new IllegalArgumentException("Invalid TCP port (must be 1-65535)");
        }
    }

    /**
     * Basic IP address validation
     */
    private boolean isValidIP(String ip) {
        if (ip == null || ip.isEmpty()) {
            return false;
        }
        
        String[] parts = ip.split("\\.");
        if (parts.length != 4) {
            return false;
        }
        
        try {
            for (String part : parts) {
                int num = Integer.parseInt(part);
                if (num < 0 || num > 255) {
                    return false;
                }
            }
            return true;
        } catch (NumberFormatException e) {
            return false;
        }
    }

    /**
     * Worker statistics DTO
     */
    public static class WorkerStatistics {
        private int total;
        private int online;
        private int offline;
        private int totalJobsProcessed;

        public int getTotal() { return total; }
        public void setTotal(int total) { this.total = total; }

        public int getOnline() { return online; }
        public void setOnline(int online) { this.online = online; }

        public int getOffline() { return offline; }
        public void setOffline(int offline) { this.offline = offline; }

        public int getTotalJobsProcessed() { return totalJobsProcessed; }
        public void setTotalJobsProcessed(int totalJobsProcessed) { this.totalJobsProcessed = totalJobsProcessed; }
    }
}

