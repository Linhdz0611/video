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

