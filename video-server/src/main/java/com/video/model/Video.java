package com.video.model;

import java.sql.Timestamp;

public class Video {
    private int id;
    private int ownerId;
    private String originalFilename;
    private String originalPath;
    private String thumbnailPath;
    private String status; // PENDING, PROCESSING, COMPLETED, FAILED
    private long fileSize;
    private int duration;
    private Timestamp createdAt;
    private Timestamp updatedAt;
    
    // YouTube-like fields
    private String title;
    private String description;
    private String tags;
    private String category;
    private int views;
    private int likes;
    private int dislikes;
    private String privacy; // PUBLIC, PRIVATE, UNLISTED
    private String hlsMasterPlaylist;
    
    // Additional fields for display
    private String ownerUsername;
    private String ownerDisplayName;
    private String ownerAvatarPath;
    private int subscriberCount;
    private boolean userLiked;
    private boolean userDisliked;
    private boolean userSubscribed;

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public String getOriginalFilename() { return originalFilename; }
    public void setOriginalFilename(String originalFilename) {
        this.originalFilename = originalFilename;
    }

    public String getOriginalPath() { return originalPath; }
    public void setOriginalPath(String originalPath) {
        this.originalPath = originalPath;
    }

    public String getThumbnailPath() { return thumbnailPath; }
    public void setThumbnailPath(String thumbnailPath) {
        this.thumbnailPath = thumbnailPath;
    }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }

    public int getDuration() { return duration; }
    public void setDuration(int duration) { this.duration = duration; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getTags() { return tags; }
    public void setTags(String tags) { this.tags = tags; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public int getViews() { return views; }
    public void setViews(int views) { this.views = views; }

    public int getLikes() { return likes; }
    public void setLikes(int likes) { this.likes = likes; }

    public int getDislikes() { return dislikes; }
    public void setDislikes(int dislikes) { this.dislikes = dislikes; }

    public String getPrivacy() { return privacy; }
    public void setPrivacy(String privacy) { this.privacy = privacy; }

    public String getHlsMasterPlaylist() { return hlsMasterPlaylist; }
    public void setHlsMasterPlaylist(String hlsMasterPlaylist) { this.hlsMasterPlaylist = hlsMasterPlaylist; }

    public String getOwnerUsername() { return ownerUsername; }
    public void setOwnerUsername(String ownerUsername) { this.ownerUsername = ownerUsername; }

    public String getOwnerDisplayName() { return ownerDisplayName; }
    public void setOwnerDisplayName(String ownerDisplayName) { this.ownerDisplayName = ownerDisplayName; }

    public String getOwnerAvatarPath() { return ownerAvatarPath; }
    public void setOwnerAvatarPath(String ownerAvatarPath) { this.ownerAvatarPath = ownerAvatarPath; }

    public int getSubscriberCount() { return subscriberCount; }
    public void setSubscriberCount(int subscriberCount) { this.subscriberCount = subscriberCount; }

    public boolean isUserLiked() { return userLiked; }
    public void setUserLiked(boolean userLiked) { this.userLiked = userLiked; }

    public boolean isUserDisliked() { return userDisliked; }
    public void setUserDisliked(boolean userDisliked) { this.userDisliked = userDisliked; }

    public boolean isUserSubscribed() { return userSubscribed; }
    public void setUserSubscribed(boolean userSubscribed) { this.userSubscribed = userSubscribed; }
}
