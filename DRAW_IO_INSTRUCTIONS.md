# Draw.io / Diagrams.net Instructions

## Cách vẽ Architecture Diagram trong Draw.io

### Bước 1: Tạo các thành phần chính

#### 1. Client Layer (Màu xanh dương nhạt)
- Tạo 3 hình chữ nhật với biểu tượng user: 👤
- Text: "User 1 Browser", "User 2 Browser", "User 3 Browser"
- Nhóm lại trong container "Client Layer"

#### 2. Server Machine Container (Màu vàng nhạt)
Tạo container lớn "Server Machine (172.21.0.163)" chứa:

**A. Web Application (:8080)** - Rectangle với 3 boxes:
- 🌐 Web UI (JSP/Servlet)
- 📡 REST API (Worker Management)
- 🔐 Authentication (Filter)

**B. TCP/UDP Server** - Rectangle với 2 boxes:
- 🔌 TCP Server (Port 9000 - Job Assignment)
- 📡 UDP Receiver (Port 9001 - Heartbeat Monitor)

**C. Business Logic** - Rectangle với 3 boxes:
- 📋 Job Queue & Dispatcher
- ⚙️ Job Scheduler & Load Balancer
- 🔄 Fallback Processor (Server-side FFmpeg)

**D. Database** - Cylinder shape:
- 💾 MySQL Database
- videos, jobs, workers, metrics

**E. Storage** - Folder shape:
- 📁 File System
- uploads/
  - originals/
  - processed/
  - thumbnails/

#### 3. Worker Network Container (Màu tím nhạt)
Tạo 3 worker containers giống nhau:

**Worker Machine 1 (192.168.1.101)**:
- ⚡ Worker 1
- TCP Client (Job Receiver)
- UDP Sender (Heartbeat)
- 🎬 FFmpeg Processor (Video Transcoding)
- 📊 Metrics Collector (CPU/RAM/Disk)

**Worker Machine 2 (192.168.1.102)**: (giống Worker 1)

**Worker Machine N (192.168.1.xxx)**: (giống Worker 1)

### Bước 2: Vẽ các mũi tên kết nối

#### User → Server
- Users → Web UI (HTTP/HTTPS, solid line, arrow)

#### Server Internal Connections (trong server container)
- Web UI → Authentication
- Authentication → API
- Web UI → Job Queue
- API → Scheduler
- Job Queue → Scheduler
- Scheduler → TCP Server
- Scheduler → Fallback Processor
- UDP Receiver → Scheduler
- Web UI → Database
- API → Database
- Job Queue → Database
- Scheduler → Database
- Web UI → Storage
- Fallback → Storage

#### Worker 1 ↔ Server
- Worker 1 TCP Client ↔ TCP Server (bidirectional, labeled "Job Assignment / Progress Updates")
- Worker 1 UDP Sender → UDP Receiver (one-way, labeled "Heartbeat Every 5s")
- Worker 1 TCP → FFmpeg Processor
- FFmpeg Processor → Storage (labeled "Transcode 144p/360p/720p")
- Metrics Collector → UDP Sender (labeled "System Stats")

#### Worker 2 & N: (same as Worker 1)

### Bước 3: Màu sắc gợi ý

**Client Layer:**
- Fill: #E1F5FF (light blue)
- Border: #01579B (dark blue)

**Server Components:**
- Fill: #FFF9C4 (light yellow)
- Border: #F57F17 (dark orange)

**Worker Components:**
- Fill: #F3E5F5 (light purple)
- Border: #4A148C (dark purple)

**Database:**
- Fill: #FFEBEE (light red)
- Border: #B71C1C (dark red)

**Storage:**
- Fill: #E8F5E9 (light green)
- Border: #1B5E20 (dark green)

### Bước 4: Labels cho mũi tên

- HTTP/HTTPS
- TCP Connection
- UDP Heartbeat
- Job Assignment
- Progress Updates
- Heartbeat Every 5s
- Transcode 144p/360p/720p
- System Stats

---

## Alternative: PlantUML Code

Copy code này vào PlantUML editor (http://www.plantuml.com/plantuml/uml/):

```plantuml
@startuml Video Processing Platform

!define RECTANGLE class

skinparam rectangle {
    BackgroundColor<<user>> LightBlue
    BackgroundColor<<server>> LightYellow
    BackgroundColor<<worker>> Lavender
    BackgroundColor<<db>> LightCoral
    BackgroundColor<<storage>> LightGreen
}

rectangle "Client Layer" {
    rectangle "User 1\nBrowser" as user1 <<user>>
    rectangle "User 2\nBrowser" as user2 <<user>>
    rectangle "User 3\nBrowser" as user3 <<user>>
}

rectangle "Server Machine (172.21.0.163)" as server {
    rectangle "Web Application :8080" {
        rectangle "Web UI\nJSP/Servlet" as webui <<server>>
        rectangle "REST API\nWorker Mgmt" as api <<server>>
        rectangle "Authentication\nFilter" as auth <<server>>
    }
    
    rectangle "TCP/UDP Server" {
        rectangle "TCP Server\nPort 9000" as tcp <<server>>
        rectangle "UDP Receiver\nPort 9001" as udp <<server>>
    }
    
    rectangle "Business Logic" {
        rectangle "Job Queue\nDispatcher" as queue <<server>>
        rectangle "Job Scheduler\nLoad Balancer" as scheduler <<server>>
        rectangle "Fallback\nProcessor" as fallback <<server>>
    }
    
    database "MySQL\nDatabase" as db <<db>>
    rectangle "File System\nStorage" as storage <<storage>>
}

rectangle "Worker Network" {
    rectangle "Worker 1 (192.168.1.101)" as w1_container {
        rectangle "Worker 1" as w1 <<worker>>
        rectangle "TCP Client" as w1tcp <<worker>>
        rectangle "UDP Sender" as w1udp <<worker>>
        rectangle "FFmpeg\nProcessor" as w1proc <<worker>>
        rectangle "Metrics\nCollector" as w1metrics <<worker>>
    }
    
    rectangle "Worker 2 (192.168.1.102)" as w2_container {
        rectangle "Worker 2" as w2 <<worker>>
        rectangle "TCP Client" as w2tcp <<worker>>
        rectangle "UDP Sender" as w2udp <<worker>>
        rectangle "FFmpeg\nProcessor" as w2proc <<worker>>
        rectangle "Metrics\nCollector" as w2metrics <<worker>>
    }
    
    rectangle "Worker N (192.168.1.xxx)" as wn_container {
        rectangle "Worker N" as wn <<worker>>
        rectangle "TCP Client" as wntcp <<worker>>
        rectangle "UDP Sender" as wnudp <<worker>>
        rectangle "FFmpeg\nProcessor" as wnproc <<worker>>
        rectangle "Metrics\nCollector" as wnmetrics <<worker>>
    }
}

' User connections
user1 -down-> webui : HTTP/HTTPS
user2 -down-> webui : HTTP/HTTPS
user3 -down-> webui : HTTP/HTTPS

' Server internal
webui -right-> auth
auth -right-> api
webui -down-> queue
api -down-> scheduler
queue -right-> scheduler
scheduler -down-> tcp
scheduler -down-> fallback
udp -up-> scheduler

webui -down-> db
api -down-> db
queue -down-> db
scheduler -down-> db

webui -down-> storage
fallback -down-> storage

' Worker 1 connections
w1 -down-> w1tcp
w1 -down-> w1udp
w1 -down-> w1metrics
w1tcp <-up-> tcp : Job Assignment\nProgress Updates
w1udp -up-> udp : Heartbeat\nEvery 5s
w1tcp -down-> w1proc
w1proc -up-> storage : Transcode\n144p/360p/720p
w1metrics -down-> w1udp : System Stats

' Worker 2 connections
w2 -down-> w2tcp
w2 -down-> w2udp
w2 -down-> w2metrics
w2tcp <-up-> tcp : Job Assignment\nProgress Updates
w2udp -up-> udp : Heartbeat\nEvery 5s
w2tcp -down-> w2proc
w2proc -up-> storage : Transcode\n144p/360p/720p
w2metrics -down-> w2udp : System Stats

' Worker N connections
wn -down-> wntcp
wn -down-> wnudp
wn -down-> wnmetrics
wntcp <-up-> tcp : Job Assignment\nProgress Updates
wnudp -up-> udp : Heartbeat\nEvery 5s
wntcp -down-> wnproc
wnproc -up-> storage : Transcode\n144p/360p/720p
wnmetrics -down-> wnudp : System Stats

@enduml
```

---

## ASCII Diagram (Simple Text)

```
┌─────────────────────────────────────────────────────────────────────┐
│                          CLIENT LAYER                                │
│   ┌─────────┐      ┌─────────┐      ┌─────────┐                    │
│   │ User 1  │      │ User 2  │      │ User 3  │                    │
│   │ Browser │      │ Browser │      │ Browser │                    │
│   └────┬────┘      └────┬────┘      └────┬────┘                    │
└────────┼─────────────────┼─────────────────┼─────────────────────────┘
         │                 │                 │
         └─────────────────┼─────────────────┘
                           │ HTTP/HTTPS
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│              SERVER MACHINE (172.21.0.163)                           │
│  ┌─────────────────────────────────────────────────────────┐        │
│  │  Web Application (:8080)                                │        │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────────┐         │        │
│  │  │ Web UI   │→ │   Auth   │→ │  REST API    │         │        │
│  │  │JSP/Servlet│  │  Filter  │  │Worker Mgmt   │         │        │
│  │  └──────────┘  └──────────┘  └──────────────┘         │        │
│  └──────────┬──────────────────────┬────────────────────────        │
│             ▼                      ▼                                 │
│  ┌──────────────────────┐  ┌─────────────────────────┐             │
│  │   Business Logic     │  │   TCP/UDP Server        │             │
│  │  ┌────────────────┐  │  │  ┌─────────────────┐   │             │
│  │  │  Job Queue &   │  │  │  │ TCP :9000      │   │             │
│  │  │  Dispatcher    │  │  │  │ Job Assignment │   │             │
│  │  └────────┬───────┘  │  │  └────────▲────────┘   │             │
│  │           ▼          │  │           │             │             │
│  │  ┌────────────────┐  │  │  ┌────────┴────────┐   │             │
│  │  │ Job Scheduler  │──┼──┼─→│ UDP :9001      │   │             │
│  │  │ Load Balancer  │  │  │  │ Heartbeat      │   │             │
│  │  └────────┬───────┘  │  │  └─────────────────┘   │             │
│  │           │          │  └────────────────────────┘             │
│  │           ▼          │                                           │
│  │  ┌────────────────┐  │                                           │
│  │  │   Fallback     │  │                                           │
│  │  │   Processor    │  │                                           │
│  │  └────────────────┘  │                                           │
│  └─────────┬─────────────┘                                           │
│            ▼                                                         │
│  ┌─────────────────────┐     ┌────────────────────┐                │
│  │  ╔═══════════════╗  │     │  📁 File System   │                │
│  │  ║   MySQL DB    ║  │     │     Storage       │                │
│  │  ║ ─────────────  ║  │     │  ┌──────────────┐│                │
│  │  ║ videos        ║  │     │  │ uploads/     ││                │
│  │  ║ jobs          ║  │     │  │ - originals/ ││                │
│  │  ║ worker_nodes  ║  │     │  │ - processed/ ││                │
│  │  ║ worker_metrics║  │     │  │ - thumbnails/││                │
│  │  ╚═══════════════╝  │     │  └──────────────┘│                │
│  └─────────────────────┘     └────────────────────┘                │
└──────────────┬────────────────────────┬────────────────────────────┘
               │                        │
         TCP :9000                UDP :9001
               │                        │
               ▼                        ▼
┌──────────────────────────────────────────────────────────────────────┐
│                      WORKER NETWORK                                   │
│                                                                       │
│  ┌───────────────────┐  ┌───────────────────┐  ┌─────────────────┐ │
│  │ Worker Machine 1  │  │ Worker Machine 2  │  │ Worker Machine N│ │
│  │ (192.168.1.101)   │  │ (192.168.1.102)   │  │ (192.168.1.xxx) │ │
│  │                   │  │                   │  │                 │ │
│  │ ┌───────────────┐ │  │ ┌───────────────┐ │  │ ┌─────────────┐│ │
│  │ │ ⚡ Worker 1   │ │  │ │ ⚡ Worker 2   │ │  │ │ ⚡ Worker N ││ │
│  │ └───────┬───────┘ │  │ └───────┬───────┘ │  │ └──────┬──────┘│ │
│  │         ▼         │  │         ▼         │  │        ▼       │ │
│  │ ┌───────────────┐ │  │ ┌───────────────┐ │  │ ┌─────────────┐│ │
│  │ │  TCP Client   │ │  │ │  TCP Client   │ │  │ │ TCP Client  ││ │
│  │ │ Job Receiver  │◄┼──┼─┤ Job Receiver  │◄┼──┼─┤Job Receiver ││ │
│  │ └───────────────┘ │  │ └───────────────┘ │  │ └─────────────┘│ │
│  │         │         │  │         │         │  │        │       │ │
│  │         ▼         │  │         ▼         │  │        ▼       │ │
│  │ ┌───────────────┐ │  │ ┌───────────────┐ │  │ ┌─────────────┐│ │
│  │ │🎬 FFmpeg     │ │  │ │🎬 FFmpeg     │ │  │ │🎬 FFmpeg   ││ │
│  │ │  Processor    │ │  │ │  Processor    │ │  │ │ Processor   ││ │
│  │ │ - 144p        │ │  │ │ - 144p        │ │  │ │ - 144p      ││ │
│  │ │ - 360p        │ │  │ │ - 360p        │ │  │ │ - 360p      ││ │
│  │ │ - 720p        │ │  │ │ - 720p        │ │  │ │ - 720p      ││ │
│  │ └───────────────┘ │  │ └───────────────┘ │  │ └─────────────┘│ │
│  │         │         │  │         │         │  │        │       │ │
│  │         ▼         │  │         ▼         │  │        ▼       │ │
│  │ ┌───────────────┐ │  │ ┌───────────────┐ │  │ ┌─────────────┐│ │
│  │ │📊 Metrics    │ │  │ │📊 Metrics    │ │  │ │📊 Metrics  ││ │
│  │ │   Collector   │ │  │ │   Collector   │ │  │ │  Collector  ││ │
│  │ │ CPU/RAM/Disk  │ │  │ │ CPU/RAM/Disk  │ │  │ │CPU/RAM/Disk││ │
│  │ └───────┬───────┘ │  │ └───────┬───────┘ │  │ └──────┬──────┘│ │
│  │         ▼         │  │         ▼         │  │        ▼       │ │
│  │ ┌───────────────┐ │  │ ┌───────────────┐ │  │ ┌─────────────┐│ │
│  │ │  UDP Sender   │ │  │ │  UDP Sender   │ │  │ │ UDP Sender  ││ │
│  │ │ Heartbeat     │─┼──┼─┤ Heartbeat     │─┼──┼─┤ Heartbeat   ││ │
│  │ │ Every 5s      │ │  │ │ Every 5s      │ │  │ │ Every 5s    ││ │
│  │ └───────────────┘ │  │ └───────────────┘ │  │ └─────────────┘│ │
│  └───────────────────┘  └───────────────────┘  └─────────────────┘ │
└───────────────────────────────────────────────────────────────────────┘

LEGEND:
  ─→  HTTP/TCP Connection
  ═→  Database Connection
  ┄→  UDP Heartbeat
  📁  File Storage
  ╔═╗ Database
  🎬  Video Processing
  📊  Metrics Collection
  ⚡  Worker Instance
```

## Quick Reference - Key Connections

1. **User → Server**: HTTP/HTTPS on port 8080
2. **Worker → Server TCP**: Bidirectional on port 9000 (Job Assignment & Progress)
3. **Worker → Server UDP**: One-way on port 9001 (Heartbeat every 5s)
4. **Server → Database**: MySQL connection on port 3306
5. **Worker → Storage**: File system access (shared or network)
