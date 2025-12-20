package com.video.bo;

import java.util.List;

import com.video.dao.JobDAO;
import com.video.dao.WorkerDAO;
import com.video.dao.VideoDAO;
import com.video.model.Job;
import com.video.model.Video;
import java.io.File;

/**
 * Business Object for Job operations
 * Contains business logic and validation for job management
 */
public class JobBO {
    private JobDAO jobDAO;

    public JobBO() {
        this.jobDAO = new JobDAO();
    }

    /**
     * Create a new job with validation
     */
    public int createJob(Job job) {
        validateJob(job);
        
        // Set default values
        if (job.getStatus() == null || job.getStatus().isEmpty()) {
            job.setStatus("PENDING");
        }
        
        if (job.getPriority() < 0) {
            job.setPriority(0);
        }
        
        return jobDAO.create(job);
    }

    /**
     * Get next pending job for processing
     */
    public Job getNextPendingJob() {
        return jobDAO.getNextPendingJob();
    }

    /**
     * Get job by ID
     */
    public Job getJob(int jobId) {
        if (jobId <= 0) {
            throw new IllegalArgumentException("Invalid job ID");
        }
        return jobDAO.findById(jobId);
    }

    /**
     * Get job by video ID
     */
    public Job getJobByVideoId(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        return jobDAO.findByVideoId(videoId);
    }

    /**
     * Update job status with validation
     */
    public boolean updateJobStatus(int jobId, String status) {
        if (jobId <= 0) {
            throw new IllegalArgumentException("Invalid job ID");
        }
        
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        
        // Validate status values
        String[] validStatuses = {"PENDING", "RUNNING", "DONE", "FAILED"};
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
        
        // Use specific methods based on status
        if ("DONE".equals(status)) {
            return jobDAO.completeJob(jobId);
        } else if ("FAILED".equals(status)) {
            return jobDAO.failJob(jobId, "Job failed");
        }
        
        // For other statuses, we need to use assignToWorker or other methods
        // This is a limitation - we may need to add updateStatus to DAO later
        return false;
    }

    /**
     * Assign job to worker
     */
    public boolean assignJobToWorker(int jobId, int workerId) {
        if (jobId <= 0) {
            throw new IllegalArgumentException("Invalid job ID");
        }
        
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        
        // Check if job exists and is pending
        Job job = jobDAO.findById(jobId);
        if (job == null) {
            throw new IllegalArgumentException("Job not found");
        }
        
        if (!"PENDING".equals(job.getStatus())) {
            throw new IllegalStateException("Job is not in PENDING status");
        }
        
        return jobDAO.assignToWorker(jobId, workerId);
    }

    /**
     * Get jobs by status
     */
    public List<Job> getJobsByStatus(String status) {
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        return jobDAO.findByStatus(status);
    }

    /**
     * Get jobs by worker
     */
    public List<Job> getJobsByWorker(int workerId) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        return jobDAO.findByWorkerId(workerId);
    }

    /**
     * Get all jobs
     */
    public List<Job> getAllJobs() {
        return jobDAO.findAll();
    }

    /**
     * Get active jobs count for a worker
     */
    public int getActiveJobsCount(int workerId) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        return jobDAO.countByWorkerAndStatus(workerId, "RUNNING") + 
               jobDAO.countByWorkerAndStatus(workerId, "PENDING");
    }

    /**
     * Retry failed job
     * If no workers are available, server will process the job immediately
     */
    public boolean retryJob(int jobId) {
        if (jobId <= 0) {
            throw new IllegalArgumentException("Invalid job ID");
        }
        
        Job job = jobDAO.findById(jobId);
        if (job == null) {
            throw new IllegalArgumentException("Job not found");
        }
        
        if (!"FAILED".equals(job.getStatus())) {
            throw new IllegalStateException("Only failed jobs can be retried");
        }
        
        // Check if any workers are available
        WorkerDAO workerDAO = new WorkerDAO();
        List<com.video.model.WorkerNode> onlineWorkers = workerDAO.findOnlineWorkers();
        
        // Create a new job with same video ID but reset status
        Job newJob = new Job();
        newJob.setVideoId(job.getVideoId());
        newJob.setStatus("PENDING");
        newJob.setPriority(job.getPriority());
        newJob.setRetryCount(job.getRetryCount() + 1);
        
        int newJobId = createJob(newJob);
        if (newJobId <= 0) {
            return false;
        }
        
        // If no workers available, process immediately on server
        if (onlineWorkers == null || onlineWorkers.isEmpty()) {
            System.out.println("⚠ No workers available for retry job #" + newJobId + 
                             ", processing on server immediately");
            processJobOnServer(newJobId, job.getVideoId());
        }
        // Otherwise, let JobDispatcher handle it (will assign to worker or process on server)
        
        return true;
    }
    
    /**
     * Process job immediately on server (fallback when no workers available)
     */
    private void processJobOnServer(int jobId, int videoId) {
        new Thread(() -> {
            try {
                // Mark job as running
                java.sql.Connection conn = com.video.util.DatabaseUtil.getConnection();
                java.sql.PreparedStatement ps = conn.prepareStatement(
                    "UPDATE jobs SET status = 'RUNNING', started_at = NOW() WHERE id = ?");
                ps.setInt(1, jobId);
                ps.executeUpdate();
                ps.close();
                conn.close();
                
                VideoDAO videoDAO = new VideoDAO();
                videoDAO.updateStatus(videoId, "PROCESSING");
                
                Video video = videoDAO.findById(videoId);
                String uploadBase = System.getProperty("user.dir") +
                                  File.separator + "src" +
                                  File.separator + "main" +
                                  File.separator + "webapp";
                String originalPath = uploadBase + File.separator + video.getOriginalPath();
                
                System.out.println("🖥️ Server processing retry Job #" + jobId + " (Video #" + videoId + ")");
                
                // Use simplified server processor (same logic as TCPServer)
                SimpleServerProcessor processor = new SimpleServerProcessor();
                
                // Generate thumbnail
                String thumbnailPath = uploadBase + File.separator + "uploads" +
                                     File.separator + "thumbnails" +
                                     File.separator + "video_" + videoId + ".jpg";
                processor.generateThumbnail(originalPath, thumbnailPath);
                videoDAO.updateThumbnail(videoId, "uploads/thumbnails/video_" + videoId + ".jpg");
                
                // Transcode to multiple qualities
                String[] qualities = {"144p", "240p", "360p", "480p", "720p", "1080p"};
                int[][] resolutions = {{256, 144}, {426, 240}, {640, 360}, {854, 480}, {1280, 720}, {1920, 1080}};
                String[] bitrates = {"300k", "500k", "800k", "1500k", "2500k", "5000k"};
                
                for (int i = 0; i < qualities.length; i++) {
                    String outputPath = uploadBase + File.separator + "uploads" +
                                      File.separator + "processed" +
                                      File.separator + qualities[i] +
                                      File.separator + "video_" + videoId +
                                      "_" + qualities[i] + ".mp4";
                    processor.transcode(originalPath, outputPath,
                                      resolutions[i][0], resolutions[i][1],
                                      bitrates[i]);
                }
                
                // Mark as completed
                jobDAO.completeJob(jobId);
                videoDAO.updateStatus(videoId, "COMPLETED");
                
                System.out.println("✅ Retry Job #" + jobId + " completed by server");
                
            } catch (Exception e) {
                System.err.println("❌ Server processing failed for retry Job #" + jobId + ": " + e.getMessage());
                e.printStackTrace();
                jobDAO.failJob(jobId, e.getMessage());
                VideoDAO videoDAO = new VideoDAO();
                videoDAO.updateStatus(videoId, "FAILED");
            }
        }, "ServerRetryProcessor-Job" + jobId).start();
    }
    
    /**
     * Simple server-side video processor (for retry jobs when no workers available)
     */
    private static class SimpleServerProcessor {
        public void generateThumbnail(String inputPath, String outputPath) throws Exception {
            File outputFile = new File(outputPath);
            outputFile.getParentFile().mkdirs();
            
            String[] command = {"ffmpeg", "-i", inputPath, "-ss", "00:00:03",
                              "-vframes", "1", "-vf", "scale=320:180", "-y", outputPath};
            executeCommand(command);
            
            if (!outputFile.exists()) {
                throw new Exception("Thumbnail generation failed");
            }
        }
        
        public void transcode(String inputPath, String outputPath, int width, int height, String bitrate) throws Exception {
            File outputFile = new File(outputPath);
            outputFile.getParentFile().mkdirs();
            
            String[] command = {"ffmpeg", "-i", inputPath, "-vf", "scale=" + width + ":" + height,
                              "-c:v", "libx264", "-preset", "veryfast", "-b:v", bitrate,
                              "-c:a", "aac", "-b:a", "128k", "-movflags", "+faststart", "-y", outputPath};
            executeCommand(command);
            
            if (!outputFile.exists()) {
                throw new Exception("Transcoding failed");
            }
        }
        
        private void executeCommand(String[] command) throws Exception {
            ProcessBuilder pb = new ProcessBuilder(command);
            pb.redirectErrorStream(true);
            Process process = pb.start();
            
            int exitCode = process.waitFor();
            if (exitCode != 0) {
                throw new Exception("FFmpeg command failed with exit code: " + exitCode);
            }
        }
    }

    /**
     * Delete job by video ID
     */
    public boolean deleteJobsByVideoId(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        return jobDAO.deleteByVideoId(videoId);
    }

    /**
     * Validate job before creation/update
     */
    private void validateJob(Job job) {
        if (job == null) {
            throw new IllegalArgumentException("Job cannot be null");
        }
        
        if (job.getVideoId() <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
    }

    /**
     * Get job statistics
     */
    public JobStatistics getJobStatistics() {
        JobStatistics stats = new JobStatistics();
        stats.setTotal(jobDAO.countAll());
        stats.setPending(jobDAO.countByStatus("PENDING"));
        stats.setRunning(jobDAO.countByStatus("RUNNING"));
        stats.setCompleted(jobDAO.countByStatus("DONE"));
        stats.setFailed(jobDAO.countByStatus("FAILED"));
        return stats;
    }

    /**
     * Count all jobs
     */
    public int countAll() {
        return jobDAO.countAll();
    }

    /**
     * Count jobs by status
     */
    public int countByStatus(String status) {
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        return jobDAO.countByStatus(status);
    }

    /**
     * Count jobs by worker and status
     */
    public int countByWorkerAndStatus(int workerId, String status) {
        if (workerId <= 0) {
            throw new IllegalArgumentException("Invalid worker ID");
        }
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        return jobDAO.countByWorkerAndStatus(workerId, status);
    }

    /**
     * Job statistics DTO
     */
    public static class JobStatistics {
        private int total;
        private int pending;
        private int running;
        private int completed;
        private int failed;

        public int getTotal() { return total; }
        public void setTotal(int total) { this.total = total; }

        public int getPending() { return pending; }
        public void setPending(int pending) { this.pending = pending; }

        public int getRunning() { return running; }
        public void setRunning(int running) { this.running = running; }

        public int getCompleted() { return completed; }
        public void setCompleted(int completed) { this.completed = completed; }

        public int getFailed() { return failed; }
        public void setFailed(int failed) { this.failed = failed; }
    }
}

