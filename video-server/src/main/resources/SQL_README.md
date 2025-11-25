# SQL Scripts - Video Processing Platform Database

## 📁 SQL Files Overview

This directory contains all SQL scripts needed to initialize and manage the Video Processing Platform database.

### Files Included:

1. **schema.sql** (246 lines)
   - Complete database schema with all tables
   - Proper indexing for performance
   - Foreign key relationships
   - Test user data (admin/admin123, testuser/user123)
   - Views for common queries
   - Stored procedures for operations

2. **setup.sql** (66 lines)
   - Quick setup script
   - Creates database and imports schema
   - Initializes test data
   - Verification queries

3. **monitoring.sql** (291 lines)
   - Real-time monitoring queries
   - Performance analysis queries
   - Maintenance queries
   - Troubleshooting queries
   - Capacity planning queries

## 🚀 Quick Start

### Step 1: Create Database
```bash
mysql -u root -p << EOF
CREATE DATABASE IF NOT EXISTS video_processing 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;
EOF
```

### Step 2: Import Schema
```bash
# Option A: Using setup.sql (recommended)
mysql -u root -p video_processing < setup.sql

# Option B: Using schema.sql directly
mysql -u root -p video_processing < schema.sql
```

### Step 3: Verify Installation
```bash
mysql -u root -p video_processing << EOF
SHOW TABLES;
SELECT COUNT(*) as users FROM users;
SELECT COUNT(*) as workers FROM worker_nodes;
EOF
```

## 📊 Database Schema

### Tables Created:

#### 1. **users** - User accounts
```sql
- id (INT, PRIMARY KEY)
- username (VARCHAR 100, UNIQUE)
- email (VARCHAR 100)
- password_hash (VARCHAR 255) - BCrypt hashed
- role (VARCHAR 20) - USER or ADMIN
- created_at (TIMESTAMP)
```

#### 2. **videos** - Video metadata
```sql
- id (INT, PRIMARY KEY)
- owner_id (INT, FOREIGN KEY → users)
- original_filename (VARCHAR 255)
- original_path (VARCHAR 512)
- thumbnail_path (VARCHAR 512)
- status (VARCHAR 20) - PENDING, PROCESSING, COMPLETED, FAILED
- file_size (BIGINT)
- duration (INT)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### 3. **jobs** - Processing jobs
```sql
- id (INT, PRIMARY KEY)
- video_id (INT, FOREIGN KEY → videos)
- status (VARCHAR 20) - PENDING, RUNNING, DONE, FAILED
- priority (INT)
- worker_id (INT, FOREIGN KEY → worker_nodes)
- retry_count (INT)
- error_message (TEXT)
- created_at (TIMESTAMP)
- started_at (TIMESTAMP)
- completed_at (TIMESTAMP)
```

#### 4. **worker_nodes** - Distributed workers
```sql
- id (INT, PRIMARY KEY)
- worker_name (VARCHAR 100, UNIQUE)
- ip_address (VARCHAR 45)
- tcp_port (INT)
- status (VARCHAR 20) - ONLINE, BUSY, OFFLINE
- current_job_id (INT)
- total_jobs_processed (INT)
- last_ping (TIMESTAMP)
- created_at (TIMESTAMP)
```

#### 5. **processed_videos** - Transcoded variants (optional)
```sql
- id (INT, PRIMARY KEY)
- video_id (INT, FOREIGN KEY → videos)
- quality (VARCHAR 50) - 144p, 360p, 720p
- file_path (VARCHAR 512)
- file_size (BIGINT)
- created_at (TIMESTAMP)
```

## 🔐 Test Accounts

Two test users are created automatically:

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | ADMIN |
| testuser | user123 | USER |

**Note:** Passwords are hashed with BCrypt (cost 12). 

To verify test account passwords:
```bash
# admin/admin123
$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jKMUm

# testuser/user123  
$2a$12$9SrVFv1oGw6hpKJd7TJFJ.SzaGVEn0BmqZsNGd8b4c0k3g5h4YDJm
```

## 📈 Views Created

### v_pending_jobs
Shows all pending jobs with video and user information, ordered by priority.
```sql
SELECT * FROM v_pending_jobs;
```

### v_worker_status
Shows current worker status with job counts and computed health status.
```sql
SELECT * FROM v_worker_status;
```

### v_user_video_summary
Shows per-user video statistics.
```sql
SELECT * FROM v_user_video_summary;
```

## 📝 Monitoring Queries

Use `monitoring.sql` to:

### System Overview
```sql
-- Get dashboard metrics
SELECT 
    (SELECT COUNT(*) FROM users) as total_users,
    (SELECT COUNT(*) FROM videos) as total_videos,
    (SELECT COUNT(*) FROM jobs) as total_jobs,
    (SELECT COUNT(*) FROM worker_nodes) as total_workers;
```

### Job Monitoring
```sql
-- Pending jobs
SELECT * FROM jobs WHERE status = 'PENDING' ORDER BY priority DESC;

-- Running jobs
SELECT * FROM jobs WHERE status = 'RUNNING';

-- Failed jobs
SELECT * FROM jobs WHERE status = 'FAILED';
```

### Worker Monitoring
```sql
-- Worker health
SELECT * FROM v_worker_status;

-- Worker performance
SELECT worker_name, total_jobs_processed FROM worker_nodes;
```

### Troubleshooting
```sql
-- Jobs stuck in processing > 1 hour
SELECT * FROM jobs WHERE status = 'RUNNING' 
AND started_at < DATE_SUB(NOW(), INTERVAL 1 HOUR);

-- Unresponsive workers
SELECT * FROM worker_nodes 
WHERE TIMESTAMPDIFF(SECOND, last_ping, NOW()) > 30;

-- Jobs with high retry count
SELECT * FROM jobs WHERE retry_count > 2;
```

## 🔧 Maintenance Operations

### Clean Up Old Data
```sql
-- Delete failed jobs older than 30 days
DELETE FROM jobs 
WHERE status = 'FAILED' 
AND completed_at < DATE_SUB(NOW(), INTERVAL 30 DAY);

-- Remove offline workers inactive for 7+ days
DELETE FROM worker_nodes 
WHERE status = 'OFFLINE' 
AND last_ping < DATE_SUB(NOW(), INTERVAL 7 DAY);
```

### Database Statistics
```sql
-- Storage usage
SELECT 
    SUM(file_size) / 1024 / 1024 / 1024 as storage_gb
FROM videos;

-- Job completion rate
SELECT 
    DATE_FORMAT(completed_at, '%Y-%m-%d') as date,
    COUNT(*) as jobs_completed
FROM jobs
WHERE status = 'DONE'
GROUP BY DATE_FORMAT(completed_at, '%Y-%m-%d');
```

## 🔄 Common Operations

### Adding New User
```sql
INSERT INTO users (username, email, password_hash, role) VALUES
('newuser', 'newuser@example.com', '$2a$12$...', 'USER');
```

### Registering New Worker
```sql
INSERT INTO worker_nodes (worker_name, ip_address, tcp_port, status) 
VALUES ('worker-004', '192.168.1.103', 9002, 'ONLINE')
ON DUPLICATE KEY UPDATE status = 'ONLINE';
```

### Creating New Video Entry
```sql
INSERT INTO videos (owner_id, original_filename, original_path, status, file_size)
VALUES (1, 'video.mp4', '/uploads/originals/video.mp4', 'PENDING', 50000000);
```

### Creating Processing Job
```sql
INSERT INTO jobs (video_id, status, priority)
VALUES (1, 'PENDING', 0);
```

## 📊 Performance Tuning

All tables have been indexed for common queries:
- `idx_username` - User lookup by username
- `idx_status` - Filter by status
- `idx_priority_created` - Job queue ordering
- `idx_last_ping` - Worker heartbeat queries
- `idx_owner_id` - User's videos query

For additional optimization, consider:
1. Regular backups with `mysqldump`
2. Archive old completed jobs to separate table
3. Monitor query performance with `EXPLAIN`
4. Use connection pooling (configured in DatabaseUtil.java)

## 🛡️ Security Notes

1. **Password Hashing**: All passwords use BCrypt with 12 salt rounds
2. **Foreign Keys**: Data integrity enforced at database level
3. **SQL Injection**: Application uses PreparedStatements
4. **Character Set**: UTF-8 encoding for international support
5. **Timestamps**: Automatic tracking of creation/update times

## 🔗 Integration with Application

The application connects via `database.properties`:
```properties
db.url=jdbc:mysql://localhost:3306/video_processing
db.user=root
db.password=your_password
db.driver=com.mysql.cj.jdbc.Driver
db.pool.size=10
```

## 📞 Backup & Recovery

### Backup Database
```bash
mysqldump -u root -p video_processing > backup_$(date +%Y%m%d_%H%M%S).sql
```

### Restore Database
```bash
mysql -u root -p video_processing < backup_20250122_120000.sql
```

### Export Videos List
```bash
SELECT * FROM videos 
INTO OUTFILE '/tmp/videos_export.csv'
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n';
```

## ✅ Verification Checklist

After running setup, verify:
- [ ] Database `video_processing` exists
- [ ] All 5 tables created (SHOW TABLES)
- [ ] Test users exist (SELECT * FROM users)
- [ ] Test workers registered (SELECT * FROM worker_nodes)
- [ ] Views accessible (SHOW VIEWS)
- [ ] Foreign key constraints active
- [ ] Indexes created for all tables

## 📖 Further Reading

For application configuration, see:
- `database.properties` - Database connection settings
- `.github/copilot-instructions.md` - Architecture documentation
- `QUICKSTART.md` - Deployment guide

## 🆘 Troubleshooting

### Can't connect to database
- Verify MySQL is running: `systemctl status mysql` or check Services
- Check connection string in `database.properties`
- Verify user has required permissions

### Foreign key constraint errors
- Ensure parent records exist before inserting child records
- Check CASCADE rules for deletions

### Slow queries
- Check table statistics: `ANALYZE TABLE tablename;`
- Review query execution: `EXPLAIN SELECT ...;`
- Verify indexes are being used

### Out of disk space
- Archive old jobs: Move completed jobs to archive table
- Compress old uploaded videos
- Clean up temporary processing files

---

**Last Updated**: November 22, 2025  
**Database Version**: 1.0  
**MySQL Version**: 5.7+  
**Character Set**: utf8mb4  
**Collation**: utf8mb4_unicode_ci
