# Hướng dẫn chạy Worker trên máy khác

## Bước 1: Chuẩn bị trên máy Server (máy này)

### 1.1. Kiểm tra IP của máy Server
```bash
# Windows
ipconfig | findstr /i "IPv4 Address"

# Tìm IPv4 Address trong mạng LAN:
# - WiFi: 192.168.x.x, 172.x.x.x, 10.0.x.x
# - Ethernet: 192.168.x.x, 172.x.x.x, 10.0.x.x
# 
# ❌ KHÔNG dùng: 127.0.0.1 hoặc localhost
# ✅ VÍ DỤ: 192.168.1.100, 172.21.0.163, 10.0.0.50
```

**Lưu ý:** 
- Máy Server và Worker phải cùng mạng WiFi/LAN
- IP phải là IP thật trong mạng (không phải 127.0.0.1)
- Có thể dùng cả WiFi hoặc dây mạng (Ethernet)

### 1.2. Mở firewall cho Server
```bash
# Mở port 9000 (TCP) và 9001 (UDP)
netsh advfirewall firewall add rule name="Video Server TCP" dir=in action=allow protocol=TCP localport=9000
netsh advfirewall firewall add rule name="Video Server UDP" dir=in action=allow protocol=UDP localport=9001
```

### 1.3. Đảm bảo Server đang chạy
```bash
cd E:\PBL4_3
start-server.bat
```

## Bước 2: Cài đặt trên máy Worker (máy khác)

### 2.1. Yêu cầu hệ thống
- Java JDK 17 trở lên
- Maven 3.8+
- FFmpeg (download từ https://ffmpeg.org/download.html)
- Kết nối mạng với máy Server

### 2.2. Copy project Worker
**Cách 1: Clone từ GitHub**
```bash
git clone https://github.com/Linhdz0611/video.git
cd video/video-worker
```

**Cách 2: Copy thủ công**
- Copy thư mục `video-worker` sang máy khác
- Đảm bảo có đầy đủ: src/, pom.xml, config/

### 2.3. Cài đặt FFmpeg
1. Download FFmpeg: https://www.gyan.dev/ffmpeg/builds/
2. Giải nén vào thư mục (ví dụ: `C:/ffmpeg`)
3. Lưu đường dẫn: `C:/ffmpeg/bin/ffmpeg.exe`

## Bước 3: Cấu hình Worker

### 3.1. Sửa file `config/worker.properties`
```properties
# Thay localhost bằng IP của máy Server trong mạng LAN
# Ví dụ với WiFi: 172.21.0.163
# Ví dụ với Ethernet: 192.168.1.100
server.host=172.21.0.163

# Giữ nguyên các port của Server
server.tcp.port=9000
server.udp.port=9001

# Đặt tên worker khác để phân biệt (không trùng với worker khác)
worker.name=worker-002

# Port TCP của Worker này (phải khác với worker khác)
worker.tcp.port=9003

# Số job xử lý đồng thời
worker.max.concurrent.jobs=3

# Đường dẫn FFmpeg trên máy Worker này
ffmpeg.path=C:/ffmpeg/bin/ffmpeg.exe
```

**Lưu ý quan trọng:**
- `server.host`: **Phải là IP thực trong mạng LAN** (WiFi hoặc Ethernet)
  - ✅ Ví dụ đúng: `172.21.0.163`, `192.168.1.100`, `10.0.0.50`
  - ❌ Không dùng: `localhost`, `127.0.0.1`
- `worker.name`: Phải khác với các worker khác đang chạy
- `worker.tcp.port`: Mỗi worker phải dùng port khác nhau (9002, 9003, 9004...)
- `ffmpeg.path`: Đường dẫn FFmpeg trên máy Worker
- **Máy Server và Worker phải cùng mạng WiFi/LAN**

## Bước 4: Build và chạy Worker

### 4.1. Build Worker
```bash
cd video-worker
mvn clean package -DskipTests
```

### 4.2. Chạy Worker
**Windows:**
```bash
java -jar target/video-worker-fat.jar
```

**Hoặc tạo file `start.bat`:**
```bat
@echo off
echo Starting Video Worker...
java -jar target/video-worker-fat.jar
pause
```

**Linux/Mac:**
```bash
#!/bin/bash
java -jar target/video-worker-fat.jar
```

## Bước 5: Kiểm tra kết nối

### 5.1. Trên máy Server, xem log
Bạn sẽ thấy:
```
✓ Worker registered: worker-002 (ID: 3, IP: 192.168.1.50)
✓ Heartbeat received from Worker #3 (Status: ONLINE)
```

### 5.2. Trên máy Worker, xem log
```
Connected to server at 192.168.1.100:9000
Heartbeat sent to server
Worker status: ONLINE
```

## Troubleshooting

### Lỗi: "Connection refused"
- Kiểm tra máy Server có đang chạy không
- Kiểm tra IP address đúng chưa
- Kiểm tra firewall đã mở port chưa
- Ping thử: `ping 192.168.1.100`

### Lỗi: "Worker name already exists"
- Thay đổi `worker.name` thành tên khác (worker-003, worker-004...)

### Lỗi: "Port already in use"
- Thay đổi `worker.tcp.port` thành port khác (9004, 9005...)

### Lỗi: FFmpeg not found
- Kiểm tra đường dẫn FFmpeg trong `worker.properties`
- Test: `C:/ffmpeg/bin/ffmpeg.exe -version`

## Ví dụ Setup nhiều Worker

### Máy 1 (Server + Worker 1)
```properties
# worker.properties
server.host=localhost
worker.name=worker-001
worker.tcp.port=9002
```

### Máy 2 (Worker 2)
```properties
# worker.properties
server.host=192.168.1.100  # IP máy 1
worker.name=worker-002
worker.tcp.port=9003
```

### Máy 3 (Worker 3)
```properties
# worker.properties
server.host=192.168.1.100  # IP máy 1
worker.name=worker-003
worker.tcp.port=9004
```

## Quản lý Workers

### Xem danh sách Workers đang online
- Vào Server: http://localhost:8080/video-server/admin
- Hoặc check database: `SELECT * FROM workers WHERE status='ONLINE';`

### Dừng Worker
- Nhấn `Ctrl+C` trong terminal đang chạy Worker
- Worker sẽ tự động chuyển status thành OFFLINE trên Server

### Khởi động lại Worker
```bash
java -jar target/video-worker-fat.jar
```

## Performance Tips

1. **CPU/RAM**: Worker cần ít nhất 4GB RAM và 2 CPU cores cho mỗi concurrent job
2. **Network**: Kết nối >= 100Mbps cho upload/download video nhanh
3. **Storage**: Thư mục `uploads/` sẽ tự động tạo trên máy Worker, cần ít nhất 50GB free space
4. **Concurrent Jobs**: Cấu hình `worker.max.concurrent.jobs` dựa trên:
   - 2 cores CPU = 1 job
   - 4 cores CPU = 2-3 jobs
   - 8+ cores CPU = 3-5 jobs
