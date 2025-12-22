# Video Processing Platform - Distributed Architecture

## Mermaid Diagram (Copy vào Mermaid Live Editor: https://mermaid.live)

```mermaid
graph TB
    subgraph "Client Layer"
        User1[👤 User 1<br/>Browser]
        User2[👤 User 2<br/>Browser]
        User3[👤 User 3<br/>Browser]
    end

    subgraph "Server Machine (172.21.0.163)"
        subgraph "Web Application :8080"
            WebUI[🌐 Web UI<br/>JSP/Servlet]
            API[📡 REST API<br/>Worker Management]
            Auth[🔐 Authentication<br/>Filter]
        end

        subgraph "TCP/UDP Server"
            TCP[🔌 TCP Server<br/>Port 9000<br/>Job Assignment]
            UDP[📡 UDP Receiver<br/>Port 9001<br/>Heartbeat Monitor]
        end

        subgraph "Business Logic"
            JobQueue[📋 Job Queue<br/>Dispatcher]
            Scheduler[⚙️ Job Scheduler<br/>Load Balancer]
            Fallback[🔄 Fallback Processor<br/>Server-side FFmpeg]
        end

        subgraph "Data Layer"
            DB[(💾 MySQL Database<br/>videos, jobs,<br/>workers, metrics)]
        end

        subgraph "Storage"
            Storage[📁 File System<br/>uploads/<br/>- originals/<br/>- processed/<br/>- thumbnails/]
        end
    end

    subgraph "Worker Network (LAN/Internet)"
        subgraph "Worker Machine 1"
            W1[⚡ Worker 1<br/>192.168.1.101]
            W1TCP[TCP Client<br/>Job Receiver]
            W1UDP[UDP Sender<br/>Heartbeat]
            W1Proc[🎬 FFmpeg Processor<br/>Video Transcoding]
            W1Metrics[📊 Metrics Collector<br/>CPU/RAM/Disk]
        end

        subgraph "Worker Machine 2"
            W2[⚡ Worker 2<br/>192.168.1.102]
            W2TCP[TCP Client<br/>Job Receiver]
            W2UDP[UDP Sender<br/>Heartbeat]
            W2Proc[🎬 FFmpeg Processor<br/>Video Transcoding]
            W2Metrics[📊 Metrics Collector<br/>CPU/RAM/Disk]
        end

        subgraph "Worker Machine N"
            WN[⚡ Worker N<br/>192.168.1.xxx]
            WNTCP[TCP Client<br/>Job Receiver]
            WNUDP[UDP Sender<br/>Heartbeat]
            WNProc[🎬 FFmpeg Processor<br/>Video Transcoding]
            WNMetrics[📊 Metrics Collector<br/>CPU/RAM/Disk]
        end
    end

    %% User connections
    User1 -->|HTTP/HTTPS| WebUI
    User2 -->|HTTP/HTTPS| WebUI
    User3 -->|HTTP/HTTPS| WebUI

    %% Web layer connections
    WebUI --> Auth
    Auth --> API
    WebUI --> JobQueue
    API --> Scheduler

    %% Server internal connections
    JobQueue --> Scheduler
    Scheduler --> TCP
    Scheduler --> Fallback
    UDP --> Scheduler
    
    WebUI --> DB
    API --> DB
    JobQueue --> DB
    Scheduler --> DB
    
    WebUI --> Storage
    Fallback --> Storage

    %% Worker 1 connections
    W1 --> W1TCP
    W1 --> W1UDP
    W1 --> W1Metrics
    W1TCP <-->|Job Assignment<br/>Progress Updates| TCP
    W1UDP -->|Heartbeat<br/>Every 5s| UDP
    W1TCP --> W1Proc
    W1Proc -->|Transcode<br/>144p/360p/720p| Storage
    W1Metrics -->|System Stats| W1UDP

    %% Worker 2 connections
    W2 --> W2TCP
    W2 --> W2UDP
    W2 --> W2Metrics
    W2TCP <-->|Job Assignment<br/>Progress Updates| TCP
    W2UDP -->|Heartbeat<br/>Every 5s| UDP
    W2TCP --> W2Proc
    W2Proc -->|Transcode<br/>144p/360p/720p| Storage
    W2Metrics -->|System Stats| W2UDP

    %% Worker N connections
    WN --> WNTCP
    WN --> WNUDP
    WN --> WNMetrics
    WNTCP <-->|Job Assignment<br/>Progress Updates| TCP
    WNUDP -->|Heartbeat<br/>Every 5s| UDP
    WNTCP --> WNProc
    WNProc -->|Transcode<br/>144p/360p/720p| Storage
    WNMetrics -->|System Stats| WNUDP

    %% Styling
    classDef userClass fill:#e1f5ff,stroke:#01579b,stroke-width:2px
    classDef serverClass fill:#fff9c4,stroke:#f57f17,stroke-width:2px
    classDef workerClass fill:#f3e5f5,stroke:#4a148c,stroke-width:2px
    classDef dbClass fill:#ffebee,stroke:#b71c1c,stroke-width:2px
    classDef storageClass fill:#e8f5e9,stroke:#1b5e20,stroke-width:2px

    class User1,User2,User3 userClass
    class WebUI,API,Auth,TCP,UDP,JobQueue,Scheduler,Fallback serverClass
    class W1,W2,WN,W1TCP,W2TCP,WNTCP,W1UDP,W2UDP,WNUDP,W1Proc,W2Proc,WNProc,W1Metrics,W2Metrics,WNMetrics workerClass
    class DB dbClass
    class Storage storageClass
```

## Communication Flow

### 1. Video Upload Flow
```
User → Web UI → Upload Servlet → Storage (original)
                    ↓
                Job Queue
                    ↓
                Scheduler → Select Worker
                    ↓
        TCP → Worker (Job Assignment)
                    ↓
        Worker → FFmpeg Process → Create 144p/360p/720p
                    ↓
        Worker → Upload to Storage
                    ↓
        Worker → TCP → Server (Complete)
                    ↓
        Server → Update Database
```

### 2. Worker Registration Flow
```
Worker Start
    ↓
TCP Connect to Server :9000
    ↓
Send REGISTER message
    ↓
Server saves to worker_nodes table
    ↓
Start UDP Heartbeat every 5s → :9001
    ↓
Wait for job assignments
```

### 3. Load Balancing Flow
```
New Job Created
    ↓
Scheduler checks available workers
    ↓
Filter: Status=ONLINE, Jobs < Max Concurrent
    ↓
Select worker with least active jobs
    ↓
Assign job via TCP
    ↓
If no workers available → Fallback Processor
```

## Network Architecture

### Port Configuration
- **8080**: HTTP Web Interface
- **9000**: TCP Job Communication (Bidirectional)
- **9001**: UDP Heartbeat (Worker → Server)
- **3306**: MySQL Database

### IP Configuration Example
- **Server**: 172.21.0.163
- **Worker 1**: 192.168.1.101
- **Worker 2**: 192.168.1.102
- **Worker N**: Any IP in same network or via VPN

### Firewall Rules Required
```
Server:
- Inbound TCP 8080 (Web)
- Inbound TCP 9000 (Worker TCP)
- Inbound UDP 9001 (Heartbeat)

Workers:
- Outbound TCP 9000 (Connect to Server)
- Outbound UDP 9001 (Send Heartbeat)
```

## Database Schema Overview

```
┌─────────────┐
│   videos    │
├─────────────┤
│ id          │
│ title       │
│ filename    │
│ status      │
│ user_id     │
└─────────────┘
       │
       │ 1:N
       ▼
┌─────────────┐
│    jobs     │
├─────────────┤
│ id          │
│ video_id    │
│ worker_id   │
│ status      │
│ quality     │
└─────────────┘
       │ N:1
       ▼
┌─────────────────┐
│  worker_nodes   │
├─────────────────┤
│ id              │
│ name            │
│ ip_address      │
│ status          │
│ last_heartbeat  │
└─────────────────┘
       │ 1:N
       ▼
┌─────────────────┐
│ worker_metrics  │
├─────────────────┤
│ id              │
│ worker_id       │
│ cpu_usage       │
│ memory_usage    │
│ disk_usage      │
│ timestamp       │
└─────────────────┘
```

## Deployment Scenarios

### Scenario 1: Single Machine (Development)
```
┌──────────────────────────┐
│    localhost             │
│  ┌────────────────────┐  │
│  │  Server :8080      │  │
│  │  TCP :9000         │  │
│  │  UDP :9001         │  │
│  └────────────────────┘  │
│           ↕              │
│  ┌────────────────────┐  │
│  │  Worker 1          │  │
│  └────────────────────┘  │
│           ↕              │
│  ┌────────────────────┐  │
│  │  MySQL :3306       │  │
│  └────────────────────┘  │
└──────────────────────────┘
```

### Scenario 2: LAN Deployment (Production)
```
┌─────────────────────────────────────┐
│         LAN Network                 │
│                                     │
│  ┌──────────────────┐              │
│  │  Server Machine  │              │
│  │  172.21.0.163    │              │
│  │  - Web :8080     │              │
│  │  - TCP :9000     │              │
│  │  - UDP :9001     │              │
│  │  - MySQL :3306   │              │
│  └──────────────────┘              │
│         ↕  ↕  ↕                    │
│    ┌────┘  │  └────┐               │
│    ↓       ↓       ↓               │
│ ┌─────┐ ┌─────┐ ┌─────┐           │
│ │ W-1 │ │ W-2 │ │ W-N │           │
│ │.101 │ │.102 │ │.xxx │           │
│ └─────┘ └─────┘ └─────┘           │
└─────────────────────────────────────┘
```

### Scenario 3: Internet/VPN Deployment
```
                Internet
                    │
        ┌───────────┼───────────┐
        │           │           │
        ↓           ↓           ↓
    ┌───────┐   ┌───────┐   ┌───────┐
    │ User  │   │ User  │   │ User  │
    └───────┘   └───────┘   └───────┘
        │
        │ HTTPS
        ↓
    ┌─────────────────────┐
    │  Server (Public IP) │
    │  or Cloud VM        │
    └─────────────────────┘
            ↕
    ┌─────────────────────┐
    │   VPN / ZeroTier    │
    │   192.168.195.x     │
    └─────────────────────┘
        ↕       ↕       ↕
    ┌─────┐ ┌─────┐ ┌─────┐
    │ W-1 │ │ W-2 │ │ W-N │
    │Home │ │Home │ │Home │
    └─────┘ └─────┘ └─────┘
```
