package com.video.service;

import java.util.List;

import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Service for video management
 * Uses VideoBO for business logic
 */
public class VideoService {
    private final VideoBO videoBO;

    public VideoService() {
        this.videoBO = new VideoBO();
    }

    /**
     * Get all videos for a user
     */
    public List<Video> getUserVideos(int userId) {
        return videoBO.getUserVideos(userId);
    }

    /**
     * Get video details
     */
    public Video getVideo(int videoId) {
        return videoBO.getVideo(videoId);
    }

    /**
     * Create a new video
     */
    public int createVideo(Video video) {
        return videoBO.createVideo(video);
    }

    /**
     * Delete video and associated job
     */
    public boolean deleteVideo(int videoId, int userId, String userRole) {
        return videoBO.deleteVideo(videoId, userId, userRole);
    }

    /**
     * Update video status
     */
    public boolean updateVideoStatus(int videoId, String status) {
        return videoBO.updateVideoStatus(videoId, status);
    }

    /**
     * Get video processing status
     */
    public String getVideoStatus(int videoId) {
        return videoBO.getVideoStatus(videoId);
    }

    /**
     * Check if video processing is complete
     */
    public boolean isProcessingComplete(int videoId) {
        return videoBO.isProcessingComplete(videoId);
    }

    /**
     * Check if user can access video
     */
    public boolean canUserAccessVideo(int videoId, int userId, String userRole) {
        return videoBO.canUserAccessVideo(videoId, userId, userRole);
    }
}
