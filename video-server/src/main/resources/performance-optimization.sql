-- ============================================================================
-- Performance Optimization Script
-- Run this after initial schema setup to add performance improvements
-- ============================================================================

USE video_processing;

-- ============================================================================
-- 1. ADD COMPOSITE INDEXES FOR COMMON QUERIES
-- ============================================================================

-- Job queue optimization: status + priority + created_at
-- Used by JobDAO.getNextPendingJob()
ALTER TABLE jobs 
ADD INDEX idx_job_queue (status, priority DESC, created_at ASC);

-- Worker status monitoring: status + last_ping
-- Used by dashboard to show active workers
ALTER TABLE worker_nodes 
ADD INDEX idx_worker_health (status, last_ping DESC);

-- Video listing by user: owner_id + status + created_at
-- Used by video-list.jsp
ALTER TABLE videos 
ADD INDEX idx_user_videos (owner_id, status, created_at DESC);

-- Job history by video: video_id + status + completed_at
-- Used to show processing history
ALTER TABLE jobs 
ADD INDEX idx_video_jobs (video_id, status, completed_at DESC);

-- ============================================================================
-- 2. ADD VIEWS FOR COMMON QUERIES
-- ============================================================================

-- Worker status with job count
CREATE OR REPLACE VIEW v_worker_dashboard AS
SELECT 
    w.id,
    w.worker_name,
    w.ip_address,
    w.status,
    w.total_jobs_processed,
    w.last_ping,
    TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) as seconds_since_ping,
    COUNT(j.id) as active_jobs
FROM worker_nodes w
LEFT JOIN jobs j ON w.id = j.worker_id AND j.status = 'RUNNING'
GROUP BY w.id, w.worker_name, w.ip_address, w.status, w.total_jobs_processed, w.last_ping;

-- Job queue statistics
CREATE OR REPLACE VIEW v_job_statistics AS
SELECT 
    status,
    COUNT(*) as count,
    AVG(retry_count) as avg_retries,
    MAX(created_at) as latest_created,
    MIN(created_at) as oldest_created
FROM jobs
GROUP BY status;

-- User video statistics
CREATE OR REPLACE VIEW v_user_statistics AS
SELECT 
    u.id,
    u.username,
    COUNT(v.id) as total_videos,
    SUM(CASE WHEN v.status = 'COMPLETED' THEN 1 ELSE 0 END) as completed_videos,
    SUM(CASE WHEN v.status = 'PENDING' THEN 1 ELSE 0 END) as pending_videos,
    SUM(CASE WHEN v.status = 'FAILED' THEN 1 ELSE 0 END) as failed_videos,
    SUM(v.file_size) as total_storage_bytes
FROM users u
LEFT JOIN videos v ON u.id = v.owner_id
GROUP BY u.id, u.username;

-- ============================================================================
-- 3. ADD STORED PROCEDURES FOR COMMON OPERATIONS
-- ============================================================================

DELIMITER //

-- Assign job to worker atomically
CREATE PROCEDURE sp_assign_job_to_worker(
    IN p_job_id INT,
    IN p_worker_id INT
)
BEGIN
    START TRANSACTION;
    
    UPDATE jobs 
    SET status = 'RUNNING',
        worker_id = p_worker_id,
        started_at = NOW()
    WHERE id = p_job_id AND status = 'PENDING';
    
    UPDATE worker_nodes
    SET status = 'BUSY',
        current_job_id = p_job_id
    WHERE id = p_worker_id;
    
    COMMIT;
END //

-- Complete job and update worker
CREATE PROCEDURE sp_complete_job(
    IN p_job_id INT,
    IN p_worker_id INT,
    IN p_success BOOLEAN,
    IN p_error_message TEXT
)
BEGIN
    START TRANSACTION;
    
    IF p_success THEN
        UPDATE jobs 
        SET status = 'DONE',
            completed_at = NOW()
        WHERE id = p_job_id;
        
        UPDATE worker_nodes
        SET status = 'ONLINE',
            current_job_id = NULL,
            total_jobs_processed = total_jobs_processed + 1
        WHERE id = p_worker_id;
        
        UPDATE videos v
        JOIN jobs j ON v.id = j.video_id
        SET v.status = 'COMPLETED'
        WHERE j.id = p_job_id;
    ELSE
        UPDATE jobs 
        SET status = 'FAILED',
            completed_at = NOW(),
            error_message = p_error_message,
            retry_count = retry_count + 1
        WHERE id = p_job_id;
        
        UPDATE worker_nodes
        SET status = 'ONLINE',
            current_job_id = NULL
        WHERE id = p_worker_id;
    END IF;
    
    COMMIT;
END //

-- Clean up old completed jobs (archive)
CREATE PROCEDURE sp_archive_old_jobs(
    IN p_days_old INT
)
BEGIN
    DELETE FROM jobs
    WHERE status IN ('DONE', 'FAILED')
    AND completed_at < DATE_SUB(NOW(), INTERVAL p_days_old DAY);
    
    SELECT ROW_COUNT() as archived_count;
END //

DELIMITER ;

-- ============================================================================
-- 4. ANALYZE TABLES FOR QUERY OPTIMIZER
-- ============================================================================

ANALYZE TABLE users;
ANALYZE TABLE videos;
ANALYZE TABLE jobs;
ANALYZE TABLE worker_nodes;
ANALYZE TABLE processed_videos;

-- ============================================================================
-- Verification Queries
-- ============================================================================

-- Show all indexes
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) as COLUMNS
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'video_processing'
GROUP BY TABLE_NAME, INDEX_NAME
ORDER BY TABLE_NAME, INDEX_NAME;

-- Show table sizes
SELECT 
    TABLE_NAME,
    ROUND((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024, 2) as SIZE_MB,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'video_processing'
ORDER BY (DATA_LENGTH + INDEX_LENGTH) DESC;

