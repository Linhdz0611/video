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
('General', 'General videos', '📹'),
('Music', 'Music videos and songs', '🎵'),
('Gaming', 'Gaming content', '🎮'),
('Education', 'Educational content', '📚'),
('Entertainment', 'Entertainment videos', '🎬'),
('Sports', 'Sports content', '⚽'),
('Tech', 'Technology videos', '💻'),
('Cooking', 'Cooking and recipes', '🍳'),
('Travel', 'Travel vlogs', '✈️'),
('Comedy', 'Comedy videos', '😂');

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

