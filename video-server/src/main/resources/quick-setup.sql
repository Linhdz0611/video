-- ============================================================================
-- Quick Database Setup - Auto-create database if missing
-- ============================================================================

CREATE DATABASE IF NOT EXISTS video_processing
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE video_processing;

-- Step 1: Create users table
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(100),
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'USER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Step 2: Insert test users immediately
INSERT IGNORE INTO users (username, email, password_hash, role, created_at) VALUES
('admin', 'admin@example.com', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jKMUm', 'ADMIN', NOW()),
('testuser', 'testuser@example.com', '$2a$12$9SrVFv1oGw6hpKJd7TJFJ.SzaGVEn0BmqZsNGd8b4c0k3g5h4YDJm', 'USER', NOW());

-- Step 3: Verify users were created
SELECT COUNT(*) as user_count FROM users;
SELECT * FROM users;

-- ============================================================================
-- Test Login (paste into MySQL console)
-- ============================================================================
-- SELECT * FROM users WHERE username = 'admin';
-- Should return 1 row with admin user and password hash
