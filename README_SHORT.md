# Video Processing Platform

Distributed video processing system with automatic transcoding and thumbnail generation.

## Features

- ✅ Distributed processing with multiple workers
- ✅ Automatic fallback when no workers available
- ✅ Load balancing across workers
- ✅ Multi-quality transcoding (144p, 360p, 720p)
- ✅ Automatic thumbnail generation
- ✅ Real-time worker monitoring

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

## Documentation

- **[SETUP.md](SETUP.md)** - Detailed installation guide
- **[GIT_GUIDE.md](GIT_GUIDE.md)** - Git workflow and GitHub setup

## Tech Stack

- Java 17, Jakarta EE, Jetty
- MySQL 8.4, HikariCP
- FFmpeg
- TCP/UDP sockets

## License

MIT

