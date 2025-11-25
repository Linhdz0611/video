package com.video.service;

import java.util.List;

import com.video.dao.JobDAO;
import com.video.dao.VideoDAO;
import com.video.model.Video;

/**
 * Service for video management
 */
public class VideoService {
    private final VideoDAO videoDAO = new VideoDAO();
    private final JobDAO jobDAO = new JobDAO();

    /**
     * Get all videos for a user
     */
    public List<Video> getUserVideos(int userId) {
        return videoDAO.findByOwnerId(userId);
    }

    /**
     * Get video details
     */
    public Video getVideo(int videoId) {
        return videoDAO.findById(videoId);
    }

    /**
     * Delete video and associated job
     */
    public boolean deleteVideo(int videoId) {
        Video video = videoDAO.findById(videoId);
        if (video == null) {
            return false;
        }
        return videoDAO.updateStatus(videoId, "DELETED");
    }

    /**
     * Get video processing status
     */
    public String getVideoStatus(int videoId) {
        Video video = videoDAO.findById(videoId);
        return video != null ? video.getStatus() : null;
    }

    /**
     * Check if video processing is complete
     */
    public boolean isProcessingComplete(int videoId) {
        String status = getVideoStatus(videoId);
        return "COMPLETED".equals(status) || "FAILED".equals(status);
    }
}
