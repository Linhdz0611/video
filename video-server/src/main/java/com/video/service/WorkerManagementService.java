package com.video.service;

import java.util.List;

import com.video.dao.WorkerDAO;
import com.video.model.WorkerNode;

/**
 * Service for worker management
 */
public class WorkerManagementService {
    private final WorkerDAO workerDAO = new WorkerDAO();

    /**
     * Get all online workers
     */
    public List<WorkerNode> getOnlineWorkers() {
        return workerDAO.findOnlineWorkers();
    }

    /**
     * Get all workers (online and offline)
     */
    public List<WorkerNode> getAllWorkers() {
        return workerDAO.findAllWorkers();
    }

    /**
     * Get worker details
     */
    public WorkerNode getWorker(int workerId) {
        return workerDAO.findById(workerId);
    }

    /**
     * Check if worker is alive
     */
    public boolean isWorkerAlive(int workerId) {
        WorkerNode worker = workerDAO.findById(workerId);
        return worker != null && worker.isAlive();
    }
}
