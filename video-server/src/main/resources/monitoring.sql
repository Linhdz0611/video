-- ============================================================================
-- Maintenance & Monitoring Queries for Video Processing Platform
-- ============================================================================
-- Use these queries to monitor and maintain the database
-- ============================================================================

USE video_processing;

-- ============================================================================
-- 1. MONITORING & DASHBOARD QUERIES
-- ============================================================================

-- Overall System Status
SELECT 'SYSTEM OVERVIEW' as Section;
SELECT 
    (SELECT COUNT(*) FROM users) as total_users,
    (SELECT COUNT(*) FROM videos) as total_videos,
    (SELECT COUNT(*) FROM jobs) as total_jobs,
    (SELECT COUNT(*) FROM worker_nodes) as total_workers,
    (SELECT SUM(file_size) / 1024 / 1024 / 1024 FROM videos) as total_storage_gb;

-- ============================================================================
-- 2. JOB QUEUE MONITORING
-- ============================================================================

-- Pending jobs waiting for processing
SELECT 'PENDING JOBS' as Section;
SELECT 
    j.id,
    j.video_id,
    j.priority,
    v.original_filename,
    u.username as owner,
    j.created_at,
    TIMESTAMPDIFF(MINUTE, j.created_at, NOW()) as waiting_minutes
FROM jobs j
JOIN videos v ON j.video_id = v.id
JOIN users u ON v.owner_id = u.id
WHERE j.status = 'PENDING'
ORDER BY j.priority DESC, j.created_at ASC;

-- Currently running jobs
SELECT 'RUNNING JOBS' as Section;
SELECT 
    j.id,
    j.video_id,
    v.original_filename,
    u.username as owner,
    w.worker_name,
    j.started_at,
    TIMESTAMPDIFF(MINUTE, j.started_at, NOW()) as processing_minutes
FROM jobs j
JOIN videos v ON j.video_id = v.id
JOIN users u ON v.owner_id = u.id
LEFT JOIN worker_nodes w ON j.worker_id = w.id
WHERE j.status = 'RUNNING'
ORDER BY j.started_at ASC;

-- Failed jobs (with error messages)
SELECT 'FAILED JOBS' as Section;
SELECT 
    j.id,
    j.video_id,
    v.original_filename,
    u.username as owner,
    j.retry_count,
    j.error_message,
    j.completed_at
FROM jobs j
JOIN videos v ON j.video_id = v.id
JOIN users u ON v.owner_id = u.id
WHERE j.status = 'FAILED'
ORDER BY j.completed_at DESC
LIMIT 20;

-- ============================================================================
-- 3. WORKER STATUS MONITORING
-- ============================================================================

-- Worker health status
SELECT 'WORKER STATUS' as Section;
SELECT 
    w.id,
    w.worker_name,
    w.ip_address,
    w.tcp_port,
    w.status,
    w.total_jobs_processed,
    w.last_ping,
    TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) as seconds_since_ping,
    (SELECT COUNT(*) FROM jobs WHERE worker_id = w.id AND status = 'RUNNING') as current_jobs,
    CASE 
        WHEN TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) > 30 THEN 'OFFLINE'
        WHEN (SELECT COUNT(*) FROM jobs WHERE worker_id = w.id AND status = 'RUNNING') > 0 THEN 'BUSY'
        ELSE 'ONLINE'
    END as actual_status
FROM worker_nodes w
ORDER BY w.last_ping DESC;

-- Worker performance statistics
SELECT 'WORKER PERFORMANCE' as Section;
SELECT 
    w.worker_name,
    COUNT(j.id) as total_completed,
    ROUND(AVG(TIMESTAMPDIFF(SECOND, j.started_at, j.completed_at)), 0) as avg_processing_seconds,
    SUM(CASE WHEN j.status = 'DONE' THEN 1 ELSE 0 END) as success_count,
    SUM(CASE WHEN j.status = 'FAILED' THEN 1 ELSE 0 END) as failed_count
FROM worker_nodes w
LEFT JOIN jobs j ON w.id = j.worker_id AND j.completed_at IS NOT NULL
GROUP BY w.id, w.worker_name
ORDER BY total_completed DESC;

-- ============================================================================
-- 4. VIDEO PROCESSING STATISTICS
-- ============================================================================

-- Video processing status summary
SELECT 'VIDEO STATUS SUMMARY' as Section;
SELECT 
    v.status,
    COUNT(*) as count,
    ROUND(SUM(v.file_size) / 1024 / 1024, 2) as total_size_mb,
    ROUND(AVG(v.duration), 0) as avg_duration_seconds
FROM videos v
GROUP BY v.status;

-- User video uploads
SELECT 'USER UPLOADS' as Section;
SELECT 
    u.username,
    COUNT(v.id) as total_videos,
    SUM(CASE WHEN v.status = 'PENDING' THEN 1 ELSE 0 END) as pending,
    SUM(CASE WHEN v.status = 'PROCESSING' THEN 1 ELSE 0 END) as processing,
    SUM(CASE WHEN v.status = 'COMPLETED' THEN 1 ELSE 0 END) as completed,
    SUM(CASE WHEN v.status = 'FAILED' THEN 1 ELSE 0 END) as failed,
    ROUND(SUM(v.file_size) / 1024 / 1024, 2) as total_size_mb
FROM users u
LEFT JOIN videos v ON u.id = v.owner_id
GROUP BY u.id, u.username
ORDER BY total_videos DESC;

-- ============================================================================
-- 5. PERFORMANCE & BOTTLENECK ANALYSIS
-- ============================================================================

-- Slowest processing jobs
SELECT 'SLOWEST JOBS' as Section;
SELECT 
    j.id,
    v.original_filename,
    u.username,
    w.worker_name,
    TIMESTAMPDIFF(MINUTE, j.started_at, j.completed_at) as processing_minutes,
    j.status
FROM jobs j
JOIN videos v ON j.video_id = v.id
JOIN users u ON v.owner_id = u.id
LEFT JOIN worker_nodes w ON j.worker_id = w.id
WHERE j.completed_at IS NOT NULL
ORDER BY TIMESTAMPDIFF(MINUTE, j.started_at, j.completed_at) DESC
LIMIT 10;

-- Queue depth over time (jobs waiting)
SELECT 'QUEUE DEPTH' as Section;
SELECT 
    SUM(CASE WHEN status = 'PENDING' THEN 1 ELSE 0 END) as pending_jobs,
    SUM(CASE WHEN status = 'RUNNING' THEN 1 ELSE 0 END) as running_jobs,
    COUNT(*) as total_jobs_in_progress
FROM jobs
WHERE status IN ('PENDING', 'RUNNING');

-- ============================================================================
-- 6. MAINTENANCE QUERIES
-- ============================================================================

-- Delete old failed jobs (older than 30 days)
-- SELECT 'CLEANUP: Delete old failed jobs' as Section;
-- DELETE FROM jobs 
-- WHERE status = 'FAILED' 
-- AND completed_at < DATE_SUB(NOW(), INTERVAL 30 DAY);

-- Archive completed jobs (example - comment out to run)
-- SELECT 'CLEANUP: Mark old completed jobs for archive' as Section;
-- UPDATE jobs 
-- SET status = 'ARCHIVED' 
-- WHERE status = 'DONE' 
-- AND completed_at < DATE_SUB(NOW(), INTERVAL 90 DAY)
-- LIMIT 1000;

-- Clean up offline workers (older than 7 days without ping)
-- SELECT 'CLEANUP: Offline workers' as Section;
-- DELETE FROM worker_nodes 
-- WHERE status = 'OFFLINE' 
-- AND last_ping < DATE_SUB(NOW(), INTERVAL 7 DAY);

-- ============================================================================
-- 7. BACKUP & EXPORT QUERIES
-- ============================================================================

-- Export all user videos for backup
SELECT 'USER VIDEO EXPORT' as Section;
SELECT 
    CONCAT(u.username, '_', YEAR(v.created_at), MONTH(v.created_at), DAY(v.created_at)) as backup_id,
    v.id,
    v.original_filename,
    v.original_path,
    v.file_size,
    v.status,
    v.created_at
FROM videos v
JOIN users u ON v.owner_id = u.id
ORDER BY v.created_at DESC;

-- ============================================================================
-- 8. TROUBLESHOOTING QUERIES
-- ============================================================================

-- Find videos stuck in PROCESSING status for more than 1 hour
SELECT 'STUCK PROCESSING' as Section;
SELECT 
    v.id,
    v.original_filename,
    u.username,
    j.worker_id,
    j.started_at,
    TIMESTAMPDIFF(HOUR, j.started_at, NOW()) as hours_processing
FROM videos v
JOIN jobs j ON v.id = j.video_id
LEFT JOIN users u ON v.owner_id = u.id
WHERE v.status = 'PROCESSING' 
AND j.status = 'RUNNING'
AND j.started_at < DATE_SUB(NOW(), INTERVAL 1 HOUR);

-- Jobs with high retry count
SELECT 'HIGH RETRY JOBS' as Section;
SELECT 
    j.id,
    v.original_filename,
    u.username,
    j.retry_count,
    j.error_message,
    j.status,
    j.completed_at
FROM jobs j
JOIN videos v ON j.video_id = v.id
LEFT JOIN users u ON v.owner_id = u.id
WHERE j.retry_count > 2
ORDER BY j.retry_count DESC;

-- Workers not responding (last ping > 30 seconds)
SELECT 'UNRESPONSIVE WORKERS' as Section;
SELECT 
    w.id,
    w.worker_name,
    w.ip_address,
    w.status,
    w.last_ping,
    TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) as seconds_since_ping
FROM worker_nodes w
WHERE TIMESTAMPDIFF(SECOND, w.last_ping, NOW()) > 30;

-- ============================================================================
-- 9. CAPACITY PLANNING
-- ============================================================================

-- Hourly job completion rate
SELECT 'HOURLY COMPLETION RATE' as Section;
SELECT 
    DATE_FORMAT(j.completed_at, '%Y-%m-%d %H:00:00') as hour,
    COUNT(*) as jobs_completed,
    SUM(CASE WHEN j.status = 'DONE' THEN 1 ELSE 0 END) as successful,
    SUM(CASE WHEN j.status = 'FAILED' THEN 1 ELSE 0 END) as failed
FROM jobs j
WHERE j.completed_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
GROUP BY DATE_FORMAT(j.completed_at, '%Y-%m-%d %H:00:00')
ORDER BY hour DESC;

-- Storage usage trend
SELECT 'STORAGE USAGE' as Section;
SELECT 
    DATE_FORMAT(v.created_at, '%Y-%m-%d') as date,
    COUNT(*) as videos_added,
    ROUND(SUM(v.file_size) / 1024 / 1024, 2) as size_mb
FROM videos v
WHERE v.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
GROUP BY DATE_FORMAT(v.created_at, '%Y-%m-%d')
ORDER BY date DESC;

-- ============================================================================
-- END OF MONITORING QUERIES
-- ============================================================================
