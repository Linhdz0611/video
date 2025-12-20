package com.video.bo;

import java.util.List;

import com.video.dao.JobDAO;
import com.video.dao.VideoDAO;
import com.video.model.Job;
import com.video.model.Video;

/**
 * Business Object for Video operations
 * Contains business logic and validation for video management
 */
public class VideoBO {
    private VideoDAO videoDAO;
    private JobDAO jobDAO;

    public VideoBO() {
        this.videoDAO = new VideoDAO();
        this.jobDAO = new JobDAO();
    }

    /**
     * Get all videos for a user with validation
     */
    public List<Video> getUserVideos(int userId) {
        if (userId <= 0) {
            throw new IllegalArgumentException("Invalid user ID");
        }
        return videoDAO.findByOwnerId(userId);
    }

    /**
     * Get video by ID with validation
     */
    public Video getVideo(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        return videoDAO.findById(videoId);
    }

    /**
     * Create a new video record with validation
     */
    public int createVideo(Video video) {
        validateVideo(video);
        
        // Set default status if not provided
        if (video.getStatus() == null || video.getStatus().isEmpty()) {
            video.setStatus("PENDING");
        }
        
        int videoId = videoDAO.create(video);
        
        if (videoId > 0) {
            // Automatically create a job for processing
            Job job = new Job();
            job.setVideoId(videoId);
            job.setStatus("PENDING");
            job.setPriority(0);
            jobDAO.create(job);
        }
        
        return videoId;
    }

    /**
     * Delete video with business rules
     */
    public boolean deleteVideo(int videoId, int userId, String userRole) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        
        Video video = videoDAO.findById(videoId);
        if (video == null) {
            return false;
        }
        
        // Check authorization: owner or admin can delete
        if (video.getOwnerId() != userId && !"ADMIN".equals(userRole)) {
            throw new SecurityException("Unauthorized to delete this video");
        }
        
        // Delete associated jobs first
        jobDAO.deleteByVideoId(videoId);
        
        // Update video status to DELETED
        return videoDAO.updateStatus(videoId, "DELETED");
    }

    /**
     * Update video status with validation
     */
    public boolean updateVideoStatus(int videoId, String status) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        
        // Validate status values
        String[] validStatuses = {"PENDING", "PROCESSING", "COMPLETED", "FAILED", "DELETED"};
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
        
        return videoDAO.updateStatus(videoId, status);
    }

    /**
     * Update video metadata
     */
    public boolean updateVideo(Video video) {
        if (video == null || video.getId() <= 0) {
            throw new IllegalArgumentException("Invalid video or video ID");
        }
        
        // Validate required fields
        if (video.getTitle() == null || video.getTitle().trim().isEmpty()) {
            throw new IllegalArgumentException("Title cannot be empty");
        }
        
        return videoDAO.updateVideo(video);
    }

    /**
     * Check if video processing is complete
     */
    public boolean isProcessingComplete(int videoId) {
        Video video = getVideo(videoId);
        if (video == null) {
            return false;
        }
        String status = video.getStatus();
        return "COMPLETED".equals(status) || "FAILED".equals(status);
    }

    /**
     * Get video status
     */
    public String getVideoStatus(int videoId) {
        Video video = getVideo(videoId);
        return video != null ? video.getStatus() : null;
    }

    /**
     * Validate video before creation/update
     */
    private void validateVideo(Video video) {
        if (video == null) {
            throw new IllegalArgumentException("Video cannot be null");
        }
        
        if (video.getOwnerId() <= 0) {
            throw new IllegalArgumentException("Invalid owner ID");
        }
        
        if (video.getOriginalFilename() == null || video.getOriginalFilename().trim().isEmpty()) {
            throw new IllegalArgumentException("Filename cannot be empty");
        }
        
        if (video.getFileSize() < 0) {
            throw new IllegalArgumentException("File size cannot be negative");
        }
    }

    /**
     * Check if user can access video
     */
    public boolean canUserAccessVideo(int videoId, int userId, String userRole) {
        Video video = getVideo(videoId);
        if (video == null) {
            return false;
        }
        
        // Admin can access all videos
        if ("ADMIN".equals(userRole)) {
            return true;
        }
        
        // Owner can access their videos
        return video.getOwnerId() == userId;
    }

    /**
     * Count all videos
     */
    public int countAll() {
        return videoDAO.countAll();
    }

    /**
     * Count videos by status
     */
    public int countByStatus(String status) {
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be empty");
        }
        return videoDAO.countByStatus(status);
    }

    /**
     * Get public videos for homepage
     */
    public List<Video> getPublicVideos(int limit) {
        if (limit <= 0) {
            limit = 50; // Default limit
        }
        return videoDAO.findPublicVideos(limit);
    }

    /**
     * Search videos
     */
    public List<Video> searchVideos(String query) {
        if (query == null || query.trim().isEmpty()) {
            return getPublicVideos(50);
        }
        return videoDAO.searchByTitleOrDescription(query.trim());
    }

    /**
     * Get videos by category
     */
    public List<Video> getVideosByCategory(String category) {
        if (category == null || category.trim().isEmpty()) {
            return getPublicVideos(50);
        }
        return videoDAO.findByCategory(category.trim());
    }

    /**
     * Get trending videos
     */
    public List<Video> getTrendingVideos(int limit) {
        if (limit <= 0) {
            limit = 20;
        }
        return videoDAO.findTrending(limit);
    }

    /**
     * Get popular videos
     */
    public List<Video> getPopularVideos(int limit) {
        if (limit <= 0) {
            limit = 20;
        }
        return videoDAO.findPopular(limit);
    }

    /**
     * Increment view count
     */
    public void incrementViews(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        videoDAO.incrementViews(videoId);
    }

    /**
     * Increment likes
     */
    public void incrementLikes(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        videoDAO.incrementLikes(videoId);
    }

    /**
     * Increment dislikes
     */
    public void incrementDislikes(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        videoDAO.incrementDislikes(videoId);
    }

    /**
     * Decrement likes
     */
    public void decrementLikes(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        videoDAO.decrementLikes(videoId);
    }

    /**
     * Decrement dislikes
     */
    public void decrementDislikes(int videoId) {
        if (videoId <= 0) {
            throw new IllegalArgumentException("Invalid video ID");
        }
        videoDAO.decrementDislikes(videoId);
    }
}

