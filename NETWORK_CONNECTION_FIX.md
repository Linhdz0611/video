# Hướng Dẫn Khắc Phục Lỗi Kết Nối Worker-Server

## Vấn Đề
Worker không thể kết nối tới Server mặc dù đã cùng mạng LAN và ping được.

## Nguyên Nhân
1. **Server chưa chạy** hoặc chưa lắng nghe trên cổng TCP 9000
2. **Worker đang kết nối tới `localhost`** thay vì IP thực của máy Server
3. **Firewall có thể chặn** cổng 9000 và 9001

## Các IP Của Máy Server
Dựa vào `ipconfig`, máy server có các IP sau:
- **Wi-Fi**: 172.21.0.163 (dùng nếu cùng mạng WiFi)
- **ZeroTier VPN**: 192.168.195.101
- **VMware VMnet1**: 192.168.206.1
- **Ethernet 3**: 192.168.56.1

## Giải Pháp Chi Tiết

### Bước 1: Khởi Động Server (Trên Máy Server)

```cmd
cd E:\PBL4_3
start-server.bat
```

**Kiểm tra xem server đã lắng nghe chưa:**
```cmd
netstat -ano | findstr ":9000"
netstat -ano | findstr ":9001"
netstat -ano | findstr ":8080"
```

Bạn phải thấy output giống như:
```
TCP    0.0.0.0:9000           0.0.0.0:0              LISTENING       12345
UDP    0.0.0.0:9001           *:*                                    12345
TCP    0.0.0.0:8080           0.0.0.0:0              LISTENING       12345
```

### Bước 2: Mở Firewall Cho Cổng 9000 và 9001 (Trên Máy Server)

**Chạy script đã chuẩn bị sẵn (với quyền Admin):**
```cmd
open-firewall-admin.bat
```

**Hoặc mở thủ công:**
```cmd
netsh advfirewall firewall add rule name="Video Server TCP" dir=in action=allow protocol=TCP localport=9000
netsh advfirewall firewall add rule name="Video Server UDP" dir=in action=allow protocol=UDP localport=9001
netsh advfirewall firewall add rule name="Video Server Web" dir=in action=allow protocol=TCP localport=8080
```

### Bước 3: Kiểm Tra Kết Nối Từ Máy Worker

**Từ máy Worker, test ping tới máy Server:**
```cmd
ping 172.21.0.163
```

**Test kết nối cổng TCP 9000:**
```cmd
telnet 172.21.0.163 9000
```

Nếu `telnet` không có, cài đặt:
```cmd
dism /online /Enable-Feature /FeatureName:TelnetClient
```

Hoặc dùng PowerShell:
```powershell
Test-NetConnection -ComputerName 172.21.0.163 -Port 9000
```

### Bước 4: Cập Nhật Cấu Hình Worker

**File cần sửa:** `video-worker/config/worker.properties`

**Thay đổi dòng:**
```properties
server.host=localhost
```

**Thành (chọn IP phù hợp):**
```properties
# Nếu cùng mạng WiFi
server.host=172.21.0.163

# HOẶC nếu dùng ZeroTier VPN
# server.host=192.168.195.101

# HOẶC nếu dùng VMware network
# server.host=192.168.206.1
```

**Cấu hình đầy đủ nên như sau:**
```properties
server.host=172.21.0.163
server.tcp.port=9000
server.udp.port=9001
worker.name=worker-001
worker.tcp.port=9002
worker.max.concurrent.jobs=3
ffmpeg.path=C:/ffmpeg-2025-09-10-git-c1dc2e2b7c-full_build/bin/ffmpeg.exe
```

### Bước 5: Khởi Động Worker

```cmd
cd E:\PBL4_3
start-worker.bat
```

### Bước 6: Kiểm Tra Log

**Trên Server:** Xem log có thông báo worker kết nối không
**Trên Worker:** Xem log có lỗi kết nối không

## Kiểm Tra Nhanh

**Script kiểm tra kết nối đã có sẵn:**
```cmd
check-worker-connection.bat
```

**Script troubleshoot toàn bộ:**
```cmd
troubleshoot-network.bat
```

## Các Lỗi Thường Gặp

### 1. Connection Refused
- **Nguyên nhân:** Server chưa chạy hoặc chưa lắng nghe trên port
- **Giải pháp:** Kiểm tra lại server đã chạy chưa bằng `netstat`

### 2. Connection Timeout
- **Nguyên nhân:** Firewall chặn hoặc không cùng mạng
- **Giải pháp:** Mở firewall và kiểm tra lại IP

### 3. "No route to host"
- **Nguyên nhân:** Worker và Server không cùng mạng
- **Giải pháp:** Kiểm tra lại cấu hình mạng, có thể dùng ZeroTier VPN

## Lưu Ý Quan Trọng

1. **IP động:** Nếu dùng WiFi, IP có thể thay đổi khi khởi động lại máy
2. **Multiple NICs:** Nếu có nhiều card mạng, chọn đúng IP mà Worker có thể reach được
3. **VPN:** ZeroTier (192.168.195.101) là lựa chọn tốt nếu không cùng mạng LAN

## Kiểm Tra Server Đã Hoạt Động

Truy cập trên trình duyệt (từ máy Server):
- Web Interface: http://localhost:8080/video-server/
- Từ máy khác: http://172.21.0.163:8080/video-server/

## Hỗ Trợ

Nếu vẫn gặp vấn đề, chạy:
```cmd
troubleshoot-network.bat
```

Script sẽ tự động kiểm tra và báo cáo các vấn đề.
