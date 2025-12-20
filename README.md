# Video Processing Platform

Distributed video processing system with automatic transcoding and thumbnail generation.

## Features

- ✅ Distributed processing with multiple workers
- ✅ Automatic fallback when no workers available
- ✅ Load balancing across workers
- ✅ Multi-quality transcoding (144p, 360p, 720p)
- ✅ Automatic thumbnail generation
- ✅ Real-time worker monitoring with metrics
- ✅ User authentication and authorization
- ✅ Video upload and HLS streaming
- ✅ Admin dashboard with statistics
- ✅ **NEW**: Worker Management Dashboard
  - Search & filter workers by status
  - Real-time metrics charts (CPU, RAM, Disk)
  - Control actions (Drain, Undrain, Restart, Shutdown)
  - Active jobs monitoring per worker
  - Auto-refresh every 10 seconds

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

- **Dashboard**: http://localhost:8080/video-server/dashboard
- **Upload**: http://localhost:8080/video-server/upload
- **Admin Worker Management**: http://localhost:8080/video-server/admin/workers
- **Worker API**: http://localhost:8080/video-server/api/workers
- **Login**: `admin` / `admin123`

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
├── video-server/                           # Server application
│   ├── src/main/java/com/video/
│   │   ├── servlet/                        # HTTP Servlets
│   │   │   ├── AuthServlet.java           # Authentication
│   │   │   ├── DashboardServlet.java      # Main dashboard
│   │   │   ├── UploadServlet.java         # Video upload
│   │   │   ├── VideoServlet.java          # Video listing/detail
│   │   │   ├── StreamingServlet.java      # HLS streaming
│   │   │   ├── VideoPlayerServlet.java    # Video player page
│   │   │   └── AdminServlet.java          # Admin functions
│   │   │
│   │   ├── admin/                          # Admin management (NEW)
│   │   │   ├── AdminWorkersServlet.java   # Worker dashboard page
│   │   │   ├── WorkerApiServlet.java      # REST API for workers
│   │   │   └── WorkerControlServlet.java  # Worker control actions
│   │   │
│   │   ├── dao/                            # Database Access Layer
│   │   │   ├── VideoDAO.java              # Video CRUD
│   │   │   ├── UserDAO.java               # User CRUD
│   │   │   ├── JobDAO.java                # Job management
│   │   │   ├── WorkerDAO.java             # Worker registration
│   │   │   └── WorkerMetricsDAO.java      # Worker metrics
│   │   │
│   │   ├── model/                          # Data Models
│   │   │   ├── Video.java
│   │   │   ├── User.java
│   │   │   ├── Job.java
│   │   │   ├── WorkerNode.java
│   │   │   └── WorkerMetrics.java
│   │   │
│   │   ├── service/                        # Business Logic Layer
│   │   │   ├── VideoService.java          # Video operations
│   │   │   ├── JobScheduler.java          # Job distribution
│   │   │   ├── WorkerManagementService.java # Worker management
│   │   │   └── FallbackProcessor.java     # Server-side processing
│   │   │
│   │   ├── bo/                             # Business Objects
│   │   │   ├── WorkerMetricsBO.java       # Metrics operations
│   │   │   └── VideoBO.java               # Video business logic
│   │   │
│   │   ├── tcp/                            # TCP/UDP Communication
│   │   │   ├── TCPServer.java             # TCP server for jobs
│   │   │   ├── TCPServerListener.java     # Lifecycle management
│   │   │   ├── ClientHandler.java         # Handle worker connections
│   │   │   ├── UDPHeartbeatReceiver.java  # Worker heartbeat
│   │   │   └── ProtocolMessage.java       # Communication protocol
│   │   │
│   │   ├── util/                           # Utilities
│   │   │   ├── DatabaseUtil.java          # DB connection pool
│   │   │   ├── FileUtil.java              # File operations
│   │   │   ├── PasswordUtil.java          # Password hashing
│   │   │   └── FFmpegUtil.java            # FFmpeg wrapper
│   │   │
│   │   └── filter/                         # HTTP Filters
│   │       └── AuthFilter.java            # Authentication filter
│   │
│   ├── src/main/webapp/
│   │   ├── WEB-INF/
│   │   │   ├── views/                      # JSP Pages
│   │   │   │   ├── login.jsp              # Login page
│   │   │   │   ├── dashboard.jsp          # Dashboard
│   │   │   │   ├── upload.jsp             # Upload form
│   │   │   │   ├── video-list.jsp         # Video listing
│   │   │   │   ├── video-detail.jsp       # Video detail
│   │   │   │   ├── video-player.jsp       # Video player
│   │   │   │   └── admin/                 # Admin pages
│   │   │   │       ├── workers.jsp        # Old worker page
│   │   │   │       └── workers-enhanced.jsp # Enhanced dashboard
│   │   │   └── web.xml                    # Servlet configuration
│   │   │
│   │   ├── css/                            # Stylesheets
│   │   │   ├── style.css
│   │   │   ├── login-modal.css
│   │   │   ├── video-player-modal.css
│   │   │   ├── movie-style.css
│   │   │   └── admin-dashboard.css
│   │   │
│   │   ├── js/                             # JavaScript
│   │   │   ├── main.js
│   │   │   ├── upload.js
│   │   │   ├── video-player.js
│   │   │   ├── video-player-modal.js
│   │   │   └── login-modal.js
│   │   │
│   │   ├── uploads/                        # Video storage
│   │   │   └── thumbnails/
│   │   │
│   │   └── index.jsp                       # Homepage
│   │
│   ├── src/main/resources/
│   │   ├── database.properties             # DB configuration
│   │   ├── server.properties               # Server settings
│   │   ├── schema.sql                      # Database schema
│   │   ├── schema_youtube_features.sql     # YouTube features
│   │   ├── schema_worker_metrics.sql       # Worker metrics
│   │   ├── quick-setup.sql                 # Quick setup
│   │   ├── setup.sql                       # Full setup
│   │   ├── monitoring.sql                  # Monitoring queries
│   │   └── SQL_README.md                   # SQL documentation
│   │
│   └── pom.xml                             # Maven configuration
│
├── video-worker/                           # Worker application
│   ├── src/main/java/com/video/worker/
│   │   ├── TCPClient.java                  # Server communication
│   │   ├── VideoProcessor.java             # Video processing
│   │   ├── HeartbeatSender.java            # UDP heartbeat
│   │   ├── MetricsCollector.java           # System metrics
│   │   └── WorkerMain.java                 # Entry point
│   │
│   ├── config/
│   │   └── worker.properties               # Worker configuration
│   │
│   ├── uploads/thumbnails/                 # Local thumbnail cache
│   │
│   └── pom.xml                             # Maven configuration
│
├── uploads/                                # Shared video storage
│   └── thumbnails/
│
├── build-all.bat                           # Build both projects
├── start-server.bat                        # Start server
├── start-worker.bat                        # Start worker
├── cleanup-workers.bat                     # Reset workers
├── cleanup-workers.sql                     # SQL cleanup
├── test-server-only.bat                    # Test server mode
│
├── README.md                               # This file
├── SETUP.md                                # Setup guide
├── SOLUTIONS.md                            # Troubleshooting
├── IMPROVEMENTS.md                         # Enhancement notes
├── CLEANUP_REPORT.md                       # Code cleanup report
└── WORKER_ADMIN_IMPLEMENTATION.md          # Worker admin docs
```

### Key Components

#### Server Components
- **Servlets**: Handle HTTP requests for web interface
- **Admin Package**: NEW - Worker management dashboard and REST APIs
- **DAO Layer**: Database operations with HikariCP connection pooling
- **Service Layer**: Business logic and job scheduling
- **TCP/UDP**: Worker communication and heartbeat monitoring
- **Utilities**: Database, file operations, FFmpeg integration

#### Worker Components
- **TCPClient**: Bidirectional communication with server
  - Receives job assignments
  - Sends progress updates and results
  - Handles control commands (DRAIN, RESTART, SHUTDOWN)
- **VideoProcessor**: FFmpeg-based video transcoding
- **HeartbeatSender**: UDP heartbeat every 5 seconds
- **MetricsCollector**: CPU, RAM, Disk usage monitoring

#### Database Tables
- `videos` - Video metadata
- `users` - User accounts
- `jobs` - Processing jobs queue
- `worker_nodes` - Worker registration
- `worker_metrics` - System metrics history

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
   - anage Workers (NEW!)
1. Access: http://localhost:8080/video-server/admin/workers
2. Features:
   - **Search**: Filter by worker name or IP address
   - **Status Filter**: View All/Online/Offline workers
   - **Statistics**: Total, online, offline workers and active jobs
   - **Worker Details**: Click any worker to see:
     - Information tab: Full worker details
     - Metrics tab: CPU/RAM/Disk usage charts (1m, 5m, 1h, 24h)
     - Jobs tab: Active jobs list
   - **Control Actions**:
     - **Drain**: Worker stops accepting new jobs (for maintenance)
     - **Undrain**: Resume accepting jobs
     - **Restart**: Graceful shutdown and restart
     - **Shutdown**: Stop worker completely
   - **Auto-refresh**: Dashboard updates every 10 seconds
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
