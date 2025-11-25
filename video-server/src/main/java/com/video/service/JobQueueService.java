package com.video.service;

import java.util.List;

import com.video.dao.JobDAO;
import com.video.model.Job;

/**
 * Service for job queue management
 */
public class JobQueueService {
    private final JobDAO jobDAO = new JobDAO();

    /**
     * Get next pending job from queue
     */
    public Job getNextPendingJob() {
        return jobDAO.getNextPendingJob();
    }

    /**
     * Get job details
     */
    public Job getJob(int jobId) {
        return jobDAO.findById(jobId);
    }

    /**
     * Get jobs for a worker
     */
    public List<Job> getWorkerJobs(int workerId) {
        return jobDAO.findByWorkerId(workerId);
    }
}
