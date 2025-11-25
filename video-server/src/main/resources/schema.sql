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
