# Video Processing Platform

Distributed video processing system with automatic transcoding and thumbnail generation.

## Features

- ✅ Distributed processing with multiple workers
- ✅ Automatic fallback when no workers available
- ✅ Load balancing across workers
- ✅ Multi-quality transcoding (144p, 360p, 720p)
- ✅ Automatic thumbnail generation
- ✅ Real-time worker monitoring
- ✅ User authentication and authorization
- ✅ Video upload and streaming
- ✅ Admin dashboard with statistics

## Quick Start

### Prerequisites

- Java 17+
- Maven 3.6+
- MySQL 8.4
- FFmpeg

### Setup

```bash
# 1. Clone
git clone <repo-url>
cd PBL4_3

# 2. Database
mysql -u root -p < video-server/src/main/resources/schema.sql

# 3. Build
cd video-server && mvn clean package -DskipTests && cd ..
cd video-worker && mvn clean package -DskipTests && cd ..

# 4. Run server
cd video-server && mvn jetty:run

# 5. Run worker (optional, in new terminal)
cd video-worker && java -jar target/video-worker-fat.jar
```

### Access

- Dashboard: http://localhost:8080/video-server/dashboard
- Upload: http://localhost:8080/video-server/upload
- Login: `admin` / `admin123`

## Architecture

The platform consists of two main components:

### Video Server
- Web application (JSP/Servlet) for user interface
- TCP/UDP server for worker communication
- Job queue management
- Database operations
- Fallback video processing when no workers available

### Video Worker
- Standalone Java application
- Connects to server via TCP
- Processes video transcoding jobs
- Sends heartbeat via UDP
- Supports multiple concurrent jobs

## Documentation

- **[SETUP.md](SETUP.md)** - Detailed installation guide
- **[GIT_GUIDE.md](GIT_GUIDE.md)** - Git workflow and GitHub setup
- **[SQL_README.md](video-server/src/main/resources/SQL_README.md)** - Database documentation

## Tech Stack

- **Backend**: Java 17, Jakarta EE, Jetty
- **Database**: MySQL 8.4, HikariCP connection pooling
- **Video Processing**: FFmpeg
- **Communication**: TCP/UDP sockets
- **Frontend**: JSP, HTML, CSS, JavaScript
- **Build Tool**: Maven

## Project Structure

```
PBL4_3/
├── video-server/              # Server application
│   ├── src/main/java/
│   │   └── com/video/
│   │       ├── servlet/       # HTTP endpoints
│   │       ├── dao/           # Database access
│   │       ├── model/         # Data models
│   │       ├── service/       # Business logic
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

## Configuration

### Server Configuration
Edit `video-server/src/main/resources/database.properties`:
```properties
db.url=jdbc:mysql://localhost:3306/video_processing
db.username=root
db.password=YOUR_PASSWORD
```

Edit `video-server/src/main/resources/server.properties`:
```properties
tcp.server.port=9000
udp.heartbeat.port=9001
```

### Worker Configuration
Edit `video-worker/src/main/resources/worker.properties`:
```properties
server.host=localhost
server.tcp.port=9000
worker.name=worker-1
ffmpeg.path=ffmpeg
```

## Usage

### Upload Video
1. Login with admin credentials
2. Navigate to upload page
3. Select video file
4. System automatically:
   - Creates thumbnail
   - Transcodes to multiple qualities (144p, 360p, 720p)
   - Updates database

### View Video
1. Access video from dashboard or video list
2. Player supports:
   - Quality selection
   - Playback speed control
   - Theater mode
   - Fullscreen
   - Keyboard shortcuts

### Monitor Workers
1. Access admin dashboard
2. View worker status:
   - Online/Busy/Offline
   - Active jobs
   - Last heartbeat
   - Total jobs processed

## Development

### Building
```bash
# Build server
cd video-server
mvn clean package

# Build worker
cd video-worker
mvn clean package
```

### Testing
```bash
# Run tests
cd video-server
mvn test

cd video-worker
mvn test
```

## License

MIT
