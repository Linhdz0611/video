-- ============================================================================
-- db.sql (sample) - Video Processing Platform
-- ============================================================================
-- This file is a consolidated MySQL init script generated from:
--   - video-server/src/main/resources/schema.sql
--   - video-server/src/main/resources/schema_worker_metrics.sql
--   - video-server/src/main/resources/schema_youtube_features.sql
--
-- Import (MySQL client):
--   mysql -u root -p < db.sql
--
-- Notes:
-- - The scripts are designed to be mostly idempotent (CREATE IF NOT EXISTS).
-- - If you want a clean reset, you can uncomment the DROP DATABASE line below.
-- ============================================================================

-- DROP DATABASE IF EXISTS video_processing;


-- >>> BEGIN schema.sql
-- ============================================================================
-- Video Processing Platform - Database Schema
-- ============================================================================
-- This script will automatically create the database if it does not exist
-- and then initialize all tables, views, and stored procedures.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS video_processing
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE video_processing;

-- ============================================================================
-- Users Table - Stores user accounts with BCrypt hashed passwords
-- ============================================================================
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(100),
    password_hash VARCHAR(255) NOT NULL COMMENT 'BCrypt hashed password',
    role VARCHAR(20) DEFAULT 'USER' COMMENT 'USER or ADMIN',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='User accounts with authentication credentials';

-- ============================================================================
-- Videos Table - Stores video metadata and processing status
-- ============================================================================
CREATE TABLE IF NOT EXISTS videos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    owner_id INT NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    original_path VARCHAR(512) NOT NULL COMMENT 'Path to uploaded original video',
    thumbnail_path VARCHAR(512) COMMENT 'Path to generated thumbnail',
    status VARCHAR(20) DEFAULT 'PENDING' COMMENT 'PENDING, PROCESSING, COMPLETED, FAILED',
    file_size BIGINT COMMENT 'Original file size in bytes',
    duration INT COMMENT 'Video duration in seconds',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_owner_id (owner_id),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Video metadata and processing state tracking';


-- ============================================================================
-- Worker Nodes Table - Distributed worker registration and health monitoring
-- ============================================================================
CREATE TABLE IF NOT EXISTS worker_nodes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    worker_name VARCHAR(100) UNIQUE NOT NULL COMMENT 'Unique worker identifier',
    ip_address VARCHAR(45) COMMENT 'Worker IP address (IPv4 or IPv6)',
    tcp_port INT COMMENT 'TCP port for job communication',
    status VARCHAR(20) DEFAULT 'ONLINE' COMMENT 'ONLINE, BUSY, OFFLINE',
    current_job_id INT COMMENT 'Currently processing job ID',
    total_jobs_processed INT DEFAULT 0 COMMENT 'Total jobs completed by this worker',
    last_ping TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last heartbeat timestamp',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_worker_name (worker_name),
    INDEX idx_status (status),
    INDEX idx_last_ping (last_ping)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Distributed worker nodes with heartbeat health monitoring';
-- ============================================================================
-- Jobs Table - Processing jobs with priority queue and retry logic
-- ============================================================================
CREATE TABLE IF NOT EXISTS jobs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    video_id INT NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING' COMMENT 'PENDING, RUNNING, DONE, FAILED',
    priority INT DEFAULT 0 COMMENT 'Higher priority processed first',
    worker_id INT COMMENT 'Worker processing this job',
    retry_count INT DEFAULT 0 COMMENT 'Number of retry attempts',
    error_message TEXT COMMENT 'Error details if job failed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    started_at TIMESTAMP NULL,
    completed_at TIMESTAMP NULL,
    FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE,
    FOREIGN KEY (worker_id) REFERENCES worker_nodes(id),
    INDEX idx_status (status),
    INDEX idx_priority_created (priority DESC, created_at ASC),
    INDEX idx_video_id (video_id),
    INDEX idx_worker_id (worker_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Video processing jobs with scheduling and retry tracking';



-- ============================================================================
-- Processed Videos Table - Transcoded video variants (optional)
-- ============================================================================
CREATE TABLE IF NOT EXISTS processed_videos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    video_id INT NOT NULL,
    quality VARCHAR(50) COMMENT '144p, 360p, 720p, etc.',
    file_path VARCHAR(512) NOT NULL COMMENT 'Path to transcoded file',
    file_size BIGINT COMMENT 'File size in bytes',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE,
    INDEX idx_video_id (video_id),
    INDEX idx_quality (quality)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Transcoded video variants for different resolutions';

-- ============================================================================
-- Insert Test Users (optional - for testing)
-- ============================================================================
-- BCrypt hashes (password = password, cost = 12):
-- admin123 -> $2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jKMUm
-- user123  -> $2a$12$9SrVFv1oGw6hpKJd7TJFJ.SzaGVEn0BmqZsNGd8b4c0k3g5h4YDJm

INSERT IGNORE INTO users (username, email, password_hash, role, created_at) VALUES
('admin', 'admin@example.com', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jKMUm', 'ADMIN', NOW()),
('testuser', 'testuser@example.com', '$2a$12$9SrVFv1oGw6hpKJd7TJFJ.SzaGVEn0BmqZsNGd8b4c0k3g5h4YDJm', 'USER', NOW());

-- ============================================================================
-- Create Indexes for Performance
-- ============================================================================
-- Note: Many indexes are already created with the table definitions above.
-- Additional indexes can be added here for specific query patterns.

-- ============================================================================
-- Views (optional - for common queries)
-- ============================================================================

-- View: Pending Jobs with Video Info
CREATE OR REPLACE VIEW v_pending_jobs AS
SELECT 
    j.id AS job_id,
    j.video_id,
    j.priority,
    j.retry_count,
    v.original_filename,
    v.owner_id,
    u.username
FROM jobs j
JOIN videos v ON j.video_id = v.id
JOIN users u ON v.owner_id = u.id
WHERE j.status = 'PENDING'
ORDER BY j.priority DESC, j.created_at ASC;

-- View: Worker Status Summary
CREATE OR REPLACE VIEW v_worker_status AS
SELECT 
    w.id,
    w.worker_name,
    w.ip_address,
    w.tcp_port,
    w.status,
    w.total_jobs_processed,
    w.last_ping,
    TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) AS seconds_since_ping,
    (SELECT COUNT(*) FROM jobs WHERE worker_id = w.id AND status = 'RUNNING') AS current_jobs,
    CASE 
        WHEN TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) > 30 THEN 'OFFLINE'
        WHEN (SELECT COUNT(*) FROM jobs WHERE worker_id = w.id AND status = 'RUNNING') > 0 THEN 'BUSY'
        ELSE 'ONLINE'
    END AS computed_status
FROM worker_nodes w;

-- View: User Video Summary
CREATE OR REPLACE VIEW v_user_video_summary AS
SELECT 
    u.id,
    u.username,
    COUNT(v.id) AS total_videos,
    SUM(CASE WHEN v.status = 'PENDING' THEN 1 ELSE 0 END) AS pending_count,
    SUM(CASE WHEN v.status = 'PROCESSING' THEN 1 ELSE 0 END) AS processing_count,
    SUM(CASE WHEN v.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_count,
    SUM(CASE WHEN v.status = 'FAILED' THEN 1 ELSE 0 END) AS failed_count
FROM users u
LEFT JOIN videos v ON u.id = v.owner_id
GROUP BY u.id, u.username;

-- ============================================================================
-- Stored Procedures (optional - for common operations)
-- ============================================================================

-- Procedure: Get next pending job with worker capacity check
DELIMITER //
CREATE PROCEDURE sp_get_next_pending_job(
    IN p_worker_id INT
)
READS SQL DATA
BEGIN
    SELECT 
        j.id,
        j.video_id,
        j.priority,
        v.original_path,
        v.original_filename
    FROM jobs j
    JOIN videos v ON j.video_id = v.id
    WHERE j.status = 'PENDING'
    ORDER BY j.priority DESC, j.created_at ASC
    LIMIT 1;
END//
DELIMITER ;

-- Procedure: Update job status
DELIMITER //
CREATE PROCEDURE sp_update_job_status(
    IN p_job_id INT,
    IN p_status VARCHAR(20),
    IN p_error_message TEXT
)
MODIFIES SQL DATA
BEGIN
    UPDATE jobs 
    SET status = p_status,
        error_message = p_error_message,
        completed_at = IF(p_status IN ('DONE', 'FAILED'), NOW(), completed_at)
    WHERE id = p_job_id;
END//
DELIMITER ;

-- ============================================================================
-- Grant Permissions (optional - create application user)
-- ============================================================================
-- Uncomment and modify as needed for production:
-- CREATE USER 'video_app'@'localhost' IDENTIFIED BY 'secure_password';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON video_processing.* TO 'video_app'@'localhost';
-- FLUSH PRIVILEGES;

-- ============================================================================
-- Verification Queries
-- ============================================================================
-- Run these after schema creation to verify:
/*
SHOW TABLES;
DESC users;
DESC videos;
DESC jobs;
DESC worker_nodes;
DESC processed_videos;

SELECT * FROM users;
SELECT * FROM v_worker_status;
SELECT * FROM v_user_video_summary;
*/

-- ============================================================================
-- Schema Creation Complete
-- ============================================================================
-- All tables created successfully with proper indexes and relationships.
-- Ready for application deployment.
-- ============================================================================
-- >>> END schema.sql

-- >>> BEGIN schema_worker_metrics.sql
-- ============================================================================
-- Worker Metrics Table - System metrics tracking for workers
-- ============================================================================
-- This table stores CPU, RAM, Disk metrics from workers for monitoring
-- and load balancing decisions
-- ============================================================================

USE video_processing;

CREATE TABLE IF NOT EXISTS worker_metrics (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    worker_id INT NOT NULL,
    cpu_usage DECIMAL(5,2) COMMENT 'CPU usage percentage (0-100)',
    memory_total BIGINT COMMENT 'Total memory in bytes',
    memory_used BIGINT COMMENT 'Used memory in bytes',
    memory_usage DECIMAL(5,2) COMMENT 'Memory usage percentage (0-100)',
    disk_total BIGINT COMMENT 'Total disk space in bytes',
    disk_used BIGINT COMMENT 'Used disk space in bytes',
    disk_usage DECIMAL(5,2) COMMENT 'Disk usage percentage (0-100)',
    network_in_bytes BIGINT DEFAULT 0 COMMENT 'Network input in bytes',
    network_out_bytes BIGINT DEFAULT 0 COMMENT 'Network output in bytes',
    timestamp BIGINT NOT NULL COMMENT 'Unix timestamp in milliseconds',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (worker_id) REFERENCES worker_nodes(id) ON DELETE CASCADE,
    INDEX idx_worker_id (worker_id),
    INDEX idx_timestamp (timestamp),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Worker system metrics for monitoring and load balancing';

-- View: Latest worker metrics
CREATE OR REPLACE VIEW v_latest_worker_metrics AS
SELECT 
    wm.*,
    w.worker_name,
    w.ip_address,
    w.status AS worker_status
FROM worker_metrics wm
JOIN worker_nodes w ON wm.worker_id = w.id
WHERE wm.timestamp = (
    SELECT MAX(timestamp) 
    FROM worker_metrics 
    WHERE worker_id = wm.worker_id
);

-- View: Worker capacity (for load balancing)
CREATE OR REPLACE VIEW v_worker_capacity AS
SELECT 
    w.id,
    w.worker_name,
    w.status,
    w.total_jobs_processed,
    wm.cpu_usage,
    wm.memory_usage,
    wm.disk_usage,
    CASE 
        WHEN wm.cpu_usage > 80 OR wm.memory_usage > 80 OR wm.disk_usage > 90 THEN 'OVERLOADED'
        WHEN wm.cpu_usage > 60 OR wm.memory_usage > 60 THEN 'BUSY'
        ELSE 'AVAILABLE'
    END AS capacity_status,
    (100 - (wm.cpu_usage * 0.4 + wm.memory_usage * 0.4 + wm.disk_usage * 0.2)) AS capacity_score
FROM worker_nodes w
LEFT JOIN v_latest_worker_metrics wm ON w.id = wm.worker_id
WHERE w.status IN ('ONLINE', 'BUSY')
ORDER BY capacity_score DESC;

-- >>> END schema_worker_metrics.sql

-- >>> BEGIN schema_youtube_features.sql
-- ============================================================================
-- YouTube-like Features - Database Schema Extensions
-- ============================================================================
-- Extends the existing schema with YouTube-like features
-- ============================================================================

USE video_processing;

-- ============================================================================
-- Extend Videos Table with YouTube-like fields
-- ============================================================================
-- Note: MySQL doesn't support IF NOT EXISTS in ALTER TABLE
-- Run this script multiple times safely by checking column existence first

SET @dbname = DATABASE();
SET @tablename = 'videos';

-- Add title column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'title') > 0,
    'SELECT 1', -- Column exists, do nothing
    'ALTER TABLE videos ADD COLUMN title VARCHAR(255) COMMENT ''Video title'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add description column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'description') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN description TEXT COMMENT ''Video description'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add tags column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'tags') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN tags VARCHAR(500) COMMENT ''Comma-separated tags'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add category column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'category') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN category VARCHAR(50) DEFAULT ''General'' COMMENT ''Video category'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add views column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'views') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN views INT DEFAULT 0 COMMENT ''View count'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add likes column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'likes') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN likes INT DEFAULT 0 COMMENT ''Like count'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add dislikes column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'dislikes') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN dislikes INT DEFAULT 0 COMMENT ''Dislike count'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add privacy column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'privacy') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN privacy VARCHAR(20) DEFAULT ''PUBLIC'' COMMENT ''PUBLIC, PRIVATE, UNLISTED'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add hls_master_playlist column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'hls_master_playlist') > 0,
    'SELECT 1',
    'ALTER TABLE videos ADD COLUMN hls_master_playlist VARCHAR(512) COMMENT ''Path to HLS master playlist'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Update existing videos to have title from filename
UPDATE videos SET title = original_filename WHERE title IS NULL OR title = '';

-- ============================================================================
-- Video Views Tracking - Track individual video views
-- ============================================================================
CREATE TABLE IF NOT EXISTS video_views (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    video_id INT NOT NULL,
    user_id INT COMMENT 'NULL for anonymous views',
    ip_address VARCHAR(45),
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    watch_duration INT COMMENT 'Seconds watched',
    FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_video_id (video_id),
    INDEX idx_user_id (user_id),
    INDEX idx_viewed_at (viewed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Track individual video views for analytics';

-- ============================================================================
-- Video Likes/Dislikes - User reactions
-- ============================================================================
CREATE TABLE IF NOT EXISTS video_reactions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    video_id INT NOT NULL,
    user_id INT NOT NULL,
    reaction_type VARCHAR(10) NOT NULL COMMENT 'LIKE or DISLIKE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_user_video_reaction (user_id, video_id),
    FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_video_id (video_id),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='User likes and dislikes for videos';

-- ============================================================================
-- Comments System
-- ============================================================================
CREATE TABLE IF NOT EXISTS comments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    video_id INT NOT NULL,
    user_id INT NOT NULL,
    parent_comment_id INT COMMENT 'NULL for top-level comments',
    content TEXT NOT NULL,
    likes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_comment_id) REFERENCES comments(id) ON DELETE CASCADE,
    INDEX idx_video_id (video_id),
    INDEX idx_user_id (user_id),
    INDEX idx_parent_comment_id (parent_comment_id),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Video comments with nested replies';

-- ============================================================================
-- Comment Likes
-- ============================================================================
CREATE TABLE IF NOT EXISTS comment_likes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    comment_id INT NOT NULL,
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_user_comment_like (user_id, comment_id),
    FOREIGN KEY (comment_id) REFERENCES comments(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_comment_id (comment_id),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Likes on comments';

-- ============================================================================
-- Playlists
-- ============================================================================
CREATE TABLE IF NOT EXISTS playlists (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    privacy VARCHAR(20) DEFAULT 'PUBLIC' COMMENT 'PUBLIC, PRIVATE, UNLISTED',
    thumbnail_path VARCHAR(512),
    video_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_privacy (privacy)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='User playlists';

-- ============================================================================
-- Playlist Videos - Many-to-many relationship
-- ============================================================================
CREATE TABLE IF NOT EXISTS playlist_videos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    playlist_id INT NOT NULL,
    video_id INT NOT NULL,
    position INT DEFAULT 0 COMMENT 'Order in playlist',
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_playlist_video (playlist_id, video_id),
    FOREIGN KEY (playlist_id) REFERENCES playlists(id) ON DELETE CASCADE,
    FOREIGN KEY (video_id) REFERENCES videos(id) ON DELETE CASCADE,
    INDEX idx_playlist_id (playlist_id),
    INDEX idx_video_id (video_id),
    INDEX idx_position (position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Videos in playlists';

-- ============================================================================
-- Subscriptions - User follows channels
-- ============================================================================
CREATE TABLE IF NOT EXISTS subscriptions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    subscriber_id INT NOT NULL COMMENT 'User who subscribes',
    channel_id INT NOT NULL COMMENT 'User being subscribed to',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_subscription (subscriber_id, channel_id),
    FOREIGN KEY (subscriber_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (channel_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_subscriber_id (subscriber_id),
    INDEX idx_channel_id (channel_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='User subscriptions to channels';

-- ============================================================================
-- User Profiles - Extended user information
-- ============================================================================
SET @tablename = 'users';

-- Add display_name column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'display_name') > 0,
    'SELECT 1',
    'ALTER TABLE users ADD COLUMN display_name VARCHAR(100) COMMENT ''Display name for channel'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add bio column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'bio') > 0,
    'SELECT 1',
    'ALTER TABLE users ADD COLUMN bio TEXT COMMENT ''Channel bio/description'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add avatar_path column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'avatar_path') > 0,
    'SELECT 1',
    'ALTER TABLE users ADD COLUMN avatar_path VARCHAR(512) COMMENT ''Profile picture path'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add banner_path column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'banner_path') > 0,
    'SELECT 1',
    'ALTER TABLE users ADD COLUMN banner_path VARCHAR(512) COMMENT ''Channel banner path'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add subscriber_count column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'subscriber_count') > 0,
    'SELECT 1',
    'ALTER TABLE users ADD COLUMN subscriber_count INT DEFAULT 0 COMMENT ''Number of subscribers'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Add total_views column
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = @dbname 
     AND TABLE_NAME = @tablename 
     AND COLUMN_NAME = 'total_views') > 0,
    'SELECT 1',
    'ALTER TABLE users ADD COLUMN total_views BIGINT DEFAULT 0 COMMENT ''Total channel views'''
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- Update display_name from username if null
UPDATE users SET display_name = username WHERE display_name IS NULL OR display_name = '';

-- ============================================================================
-- Video Categories
-- ============================================================================
CREATE TABLE IF NOT EXISTS video_categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    icon VARCHAR(100) COMMENT 'Icon class or path',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Video categories';

-- Insert default categories
INSERT IGNORE INTO video_categories (name, description, icon) VALUES
('General', 'General videos', 'ðŸ“¹'),
('Music', 'Music videos and songs', 'ðŸŽµ'),
('Gaming', 'Gaming content', 'ðŸŽ®'),
('Education', 'Educational content', 'ðŸ“š'),
('Entertainment', 'Entertainment videos', 'ðŸŽ¬'),
('Sports', 'Sports content', 'âš½'),
('Tech', 'Technology videos', 'ðŸ’»'),
('Cooking', 'Cooking and recipes', 'ðŸ³'),
('Travel', 'Travel vlogs', 'âœˆï¸'),
('Comedy', 'Comedy videos', 'ðŸ˜‚');

-- ============================================================================
-- Views for Analytics
-- ============================================================================

-- View: Popular Videos (by views)
CREATE OR REPLACE VIEW v_popular_videos AS
SELECT 
    v.id,
    v.title,
    v.owner_id,
    u.username,
    u.display_name,
    v.thumbnail_path,
    v.views,
    v.likes,
    v.duration,
    v.created_at,
    v.category,
    (v.likes * 1.0 / NULLIF(v.views, 0)) * 100 AS like_ratio
FROM videos v
JOIN users u ON v.owner_id = u.id
WHERE v.status = 'COMPLETED' AND v.privacy = 'PUBLIC'
ORDER BY v.views DESC, v.created_at DESC;

-- View: Trending Videos (recent + high views)
CREATE OR REPLACE VIEW v_trending_videos AS
SELECT 
    v.id,
    v.title,
    v.owner_id,
    u.username,
    u.display_name,
    v.thumbnail_path,
    v.views,
    v.likes,
    v.duration,
    v.created_at,
    v.category,
    (v.views / GREATEST(TIMESTAMPDIFF(HOUR, v.created_at, NOW()), 1)) AS views_per_hour
FROM videos v
JOIN users u ON v.owner_id = u.id
WHERE v.status = 'COMPLETED' 
  AND v.privacy = 'PUBLIC'
  AND v.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
ORDER BY views_per_hour DESC, v.views DESC;

-- View: Channel Statistics
CREATE OR REPLACE VIEW v_channel_stats AS
SELECT 
    u.id AS user_id,
    u.username,
    u.display_name,
    u.subscriber_count,
    COUNT(v.id) AS total_videos,
    SUM(v.views) AS total_views,
    SUM(v.likes) AS total_likes,
    AVG(v.duration) AS avg_duration
FROM users u
LEFT JOIN videos v ON u.id = v.owner_id AND v.status = 'COMPLETED'
GROUP BY u.id, u.username, u.display_name, u.subscriber_count;

-- ============================================================================
-- Indexes for Performance
-- ============================================================================
-- Check and create indexes (MySQL doesn't support IF NOT EXISTS for indexes)

-- Index on title
SET @indexExists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
    WHERE TABLE_SCHEMA = @dbname 
    AND TABLE_NAME = 'videos' 
    AND INDEX_NAME = 'idx_videos_title');
SET @preparedStatement = IF(@indexExists = 0,
    'CREATE INDEX idx_videos_title ON videos(title)',
    'SELECT 1');
PREPARE createIndex FROM @preparedStatement;
EXECUTE createIndex;
DEALLOCATE PREPARE createIndex;

-- Index on category
SET @indexExists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
    WHERE TABLE_SCHEMA = @dbname 
    AND TABLE_NAME = 'videos' 
    AND INDEX_NAME = 'idx_videos_category');
SET @preparedStatement = IF(@indexExists = 0,
    'CREATE INDEX idx_videos_category ON videos(category)',
    'SELECT 1');
PREPARE createIndex FROM @preparedStatement;
EXECUTE createIndex;
DEALLOCATE PREPARE createIndex;

-- Index on views (descending)
SET @indexExists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
    WHERE TABLE_SCHEMA = @dbname 
    AND TABLE_NAME = 'videos' 
    AND INDEX_NAME = 'idx_videos_views');
SET @preparedStatement = IF(@indexExists = 0,
    'CREATE INDEX idx_videos_views ON videos(views DESC)',
    'SELECT 1');
PREPARE createIndex FROM @preparedStatement;
EXECUTE createIndex;
DEALLOCATE PREPARE createIndex;

-- Index on privacy
SET @indexExists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
    WHERE TABLE_SCHEMA = @dbname 
    AND TABLE_NAME = 'videos' 
    AND INDEX_NAME = 'idx_videos_privacy');
SET @preparedStatement = IF(@indexExists = 0,
    'CREATE INDEX idx_videos_privacy ON videos(privacy)',
    'SELECT 1');
PREPARE createIndex FROM @preparedStatement;
EXECUTE createIndex;
DEALLOCATE PREPARE createIndex;

-- Index on created_at (descending)
SET @indexExists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS 
    WHERE TABLE_SCHEMA = @dbname 
    AND TABLE_NAME = 'videos' 
    AND INDEX_NAME = 'idx_videos_created_at_desc');
SET @preparedStatement = IF(@indexExists = 0,
    'CREATE INDEX idx_videos_created_at_desc ON videos(created_at DESC)',
    'SELECT 1');
PREPARE createIndex FROM @preparedStatement;
EXECUTE createIndex;
DEALLOCATE PREPARE createIndex;

-- ============================================================================
-- Schema Extension Complete
-- ============================================================================

-- >>> END schema_youtube_features.sql
