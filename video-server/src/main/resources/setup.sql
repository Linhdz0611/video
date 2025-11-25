-- ============================================================================
-- Quick Setup Script - Run this to quickly set up the database
-- ============================================================================
-- Usage: mysql -u root -p < setup.sql
-- Or paste this into MySQL console
-- ============================================================================

-- Step 1: Create database
CREATE DATABASE IF NOT EXISTS video_processing 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;

USE video_processing;

-- Step 2: Import schema
-- Run the schema.sql file or paste its contents here

-- ============================================================================
-- Test Data Population (Optional)
-- ============================================================================

-- Insert additional test users for demo purposes
INSERT INTO users (username, email, password_hash, role) VALUES
('alice', 'alice@example.com', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jKMUm', 'USER'),
('bob', 'bob@example.com', '$2a$12$9SrVFv1oGw6hpKJd7TJFJ.SzaGVEn0BmqZsNGd8b4c0k3g5h4YDJm', 'USER'),
('manager', 'manager@example.com', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jKMUm', 'ADMIN')
ON DUPLICATE KEY UPDATE username = username;

-- Register test workers
INSERT INTO worker_nodes (worker_name, ip_address, tcp_port, status, total_jobs_processed) VALUES
('worker-001', '192.168.1.100', 9002, 'ONLINE', 0),
('worker-002', '192.168.1.101', 9002, 'ONLINE', 0),
('worker-003', '192.168.1.102', 9002, 'ONLINE', 0)
ON DUPLICATE KEY UPDATE status = 'ONLINE';

-- Insert sample videos (for demo)
INSERT INTO videos (owner_id, original_filename, original_path, status, file_size, duration) VALUES
(1, 'sample-video-1.mp4', '/uploads/originals/sample-video-1.mp4', 'COMPLETED', 52428800, 300),
(2, 'demo-video.mp4', '/uploads/originals/demo-video.mp4', 'COMPLETED', 104857600, 600)
ON DUPLICATE KEY UPDATE status = status;

-- ============================================================================
-- Verification
-- ============================================================================
SELECT '========== USERS ==========' as status;
SELECT COUNT(*) as total_users FROM users;

SELECT '========== WORKERS ==========' as status;
SELECT COUNT(*) as total_workers FROM worker_nodes;
SELECT worker_name, ip_address, status FROM worker_nodes;

SELECT '========== VIDEOS ==========' as status;
SELECT COUNT(*) as total_videos FROM videos;
SELECT v.original_filename, v.status, u.username 
FROM videos v 
LEFT JOIN users u ON v.owner_id = u.id;

SELECT '========== JOBS ==========' as status;
SELECT COUNT(*) as total_jobs FROM jobs;
SELECT COUNT(*) as pending_jobs FROM jobs WHERE status = 'PENDING';

SHOW TABLES;

-- ============================================================================
-- Schema Setup Complete!
-- ============================================================================
