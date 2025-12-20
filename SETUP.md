# Video Processing Platform - Setup Guide

## 📋 Yêu Cầu Hệ Thống

### 1. Java 17+
```bash
java -version
```
Download: https://www.oracle.com/java/technologies/downloads/

### 2. Maven 3.6+
```bash
mvn -version
```
Download: https://maven.apache.org/download.cgi

### 3. MySQL 8.4
- Service name: `mysql84`
- Port: 3306
- Download: https://dev.mysql.com/downloads/mysql/

### 4. FFmpeg
```bash
ffmpeg -version
```
Download: https://ffmpeg.org/download.html

**Windows:** Thêm FFmpeg vào PATH:
1. Download FFmpeg
2. Giải nén vào `C:\ffmpeg`
3. Thêm `C:\ffmpeg\bin` vào System PATH
4. Restart terminal và test: `ffmpeg -version`

---

## 🚀 Cài Đặt

### Bước 1: Clone Repository

```bash
git clone <repository-url>
cd PBL4_3
```

### Bước 2: Setup Database

```bash
mysql -u root -p
```

Chạy các lệnh SQL sau:

```sql
-- Tạo database
CREATE DATABASE video_processing CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE video_processing;

-- Import schema
SOURCE video-server/src/main/resources/schema.sql;

-- Tạo admin user (password: admin123)
INSERT INTO users (username, password_hash, email, role, created_at) 
VALUES ('admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 
        'admin@example.com', 'ADMIN', NOW());

-- Kiểm tra
SELECT * FROM users;
```

### Bước 3: Cấu Hình Database Connection

Edit `video-server/src/main/resources/database.properties`:

```properties
db.url=jdbc:mysql://localhost:3306/video_processing
db.username=root
db.password=YOUR_MYSQL_PASSWORD
```

Edit `video-server/src/main/resources/server.properties`:

```properties
tcp.server.port=9000
udp.heartbeat.port=9001
```

### Bước 4: Build Projects

```bash
# Build server
cd video-server
mvn clean package -DskipTests
cd ..

# Build worker
cd video-worker
mvn clean package -DskipTests
cd ..
```

---

## 🎯 Chạy Hệ Thống

### Cách 1: Chỉ Server (Server Tự Xử Lý Video)

**Bước 1:** Cleanup workers cũ (nếu có)
```bash
cleanup-workers.bat
```

**Bước 2:** Start server
```bash
cd video-server
mvn jetty:run
```

**Bước 3:** Truy cập
- Dashboard: http://localhost:8080/video-server/dashboard
- Upload: http://localhost:8080/video-server/upload
- Login: `admin` / `admin123`

---

### Cách 2: Server + Workers (Xử Lý Phân Tán)

**Terminal 1 - Start Server:**
```bash
cd video-server
mvn jetty:run
```

**Terminal 2 - Start Worker 1:**
```bash
cd video-worker
java -jar target/video-worker-fat.jar
```

**Terminal 3 - Start Worker 2 (Optional):**
```bash
cd video-worker
java -jar target/video-worker-fat.jar
```

---

## ⚙️ Cấu Hình Worker

Edit `video-worker/config/worker.properties`:

```properties
# Server connection
server.host=localhost
server.tcp.port=9000
server.udp.port=9001

# Worker settings
worker.name=worker-1
worker.max.concurrent.jobs=3

# FFmpeg path
ffmpeg.path=ffmpeg
```

**Lưu ý:** Mỗi worker cần tên khác nhau (`worker-1`, `worker-2`, etc.)

---

## 🔧 Troubleshooting

### 1. Server Không Start

**Lỗi:** `Cannot connect to database`

**Giải pháp:**
```bash
# Check MySQL running
mysql -u root -p -e "SELECT 1"

# Check database exists
mysql -u root -p -e "SHOW DATABASES LIKE 'video_processing'"
```

**Lỗi:** `Port 8080 already in use`

**Giải pháp:**
```bash
# Windows
netstat -ano | findstr :8080
taskkill /F /PID <PID>

# Linux
lsof -i :8080
kill -9 <PID>
```

### 2. Worker Không Kết Nối

**Lỗi:** `Connection refused`

**Giải pháp:**
- Check server đang chạy: `netstat -ano | findstr :9000`
- Check `worker.properties`: `server.host` và `server.tcp.port`
- Check firewall không block port 9000

### 3. FFmpeg Lỗi

**Lỗi:** `ffmpeg: command not found`

**Giải pháp:**
```bash
# Check FFmpeg installed
ffmpeg -version

# Windows: Check PATH
where ffmpeg

# Linux: Check PATH
which ffmpeg
```

Nếu không có → Cài FFmpeg và thêm vào PATH

**Lỗi:** `Input file not found`

**Giải pháp:**
- Check file đã upload thành công
- Check path trong logs
- Check thư mục `video-server/src/main/webapp/uploads/originals/`

---

## 📊 Kiểm Tra Hệ Thống

### 1. Check Server Status

```bash
# Check server running
curl http://localhost:8080/video-server/dashboard

# Check TCP port
netstat -ano | findstr :9000

# Check UDP port
netstat -ano | findstr :9001
```

### 2. Check Worker Status

Vào dashboard: http://localhost:8080/video-server/dashboard

Phần "Worker Nodes" sẽ hiển thị:
- Worker name
- Status (ONLINE/BUSY/OFFLINE)
- Active jobs
- Last ping time

### 3. Test Upload

1. Login: http://localhost:8080/video-server/upload
2. Upload video nhỏ (< 50MB)
3. Check logs:
   - Server logs: Terminal chạy `mvn jetty:run`
   - Worker logs: Terminal chạy `java -jar ...`
4. Check dashboard: Job status và progress

---

## 📁 Cấu Trúc Project

```
PBL4_3/
├── video-server/              # Server application
│   ├── src/main/java/
│   │   └── com/video/
│   │       ├── servlet/       # HTTP endpoints
│   │       ├── dao/           # Database access
│   │       ├── model/         # Data models
│   │       ├── tcp/           # TCP/UDP server
│   │       └── util/          # Utilities
│   ├── src/main/webapp/
│   │   ├── WEB-INF/views/     # JSP pages
│   │   └── uploads/           # Video storage
│   └── pom.xml
│
├── video-worker/              # Worker application
│   ├── src/main/java/
│   │   └── com/video/worker/
│   │       ├── TCPClient.java
│   │       ├── VideoProcessor.java
│   │       └── HeartbeatSender.java
│   ├── config/
│   │   └── worker.properties
│   └── pom.xml
│
├── cleanup-workers.bat        # Cleanup script
├── cleanup-workers.sql        # SQL cleanup
└── test-server-only.bat       # Test server-only mode
```

---

## 🎓 Sử Dụng

### Upload Video

1. Login với `admin` / `admin123`
2. Click "Choose File" và chọn video
3. Click "Upload"
4. Hệ thống tự động:
   - Tạo thumbnail
   - Transcode sang 144p, 360p, 720p
   - Cập nhật database

### Xem Video

1. Vào dashboard
2. Click vào video
3. Player hỗ trợ:
   - Chọn quality (144p/360p/720p)
   - Playback speed (0.5x - 2x)
   - Theater mode
   - Fullscreen
   - Keyboard shortcuts

### Quản Lý Workers

1. Vào dashboard
2. Xem "Worker Nodes" section
3. Monitor:
   - Worker status
   - Active jobs
   - Last heartbeat

---

## 📞 Hỗ Trợ

Nếu gặp vấn đề:
1. Check logs trong terminal
2. Check database: `SELECT * FROM jobs ORDER BY id DESC LIMIT 10;`
3. Check file system: `video-server/src/main/webapp/uploads/`

---

**Chúc bạn thành công!** 🎉

