# HƯỚNG DẪN CHẠY WORKER TRÊN MÁY KHÁC

## IP CỦA MÁY SERVER
**172.21.0.163**

---

## BƯỚC 1: KHỞI ĐỘNG SERVER (Trên máy này - máy server)

1. Mở Command Prompt với quyền **Administrator**
2. Chạy lệnh mở firewall:
```cmd
cd E:\PBL4_3
open-firewall-admin.bat
```

3. Khởi động server:
```cmd
start-server.bat
```

4. Kiểm tra server đã chạy:
```cmd
netstat -ano | findstr ":9000"
```

Phải thấy output như sau:
```
TCP    0.0.0.0:9000           0.0.0.0:0              LISTENING       xxxxx
```

---

## BƯỚC 2: CHUẨN BỊ MÁY WORKER (Trên máy worker - máy khác)

### Yêu cầu trên máy Worker:
1. **Java JDK 17+** đã cài đặt
2. **Maven** đã cài đặt
3. **FFmpeg** đã cài đặt
4. Đã copy toàn bộ folder `video-worker` sang máy worker

### Các file cần copy sang máy Worker:
```
video-worker/
├── pom.xml
├── src/
├── config/
│   └── worker.properties (SỬA FILE NÀY!)
└── start-worker.bat (hoặc build thủ công)
```

---

## BƯỚC 3: CẤU HÌNH WORKER (Trên máy worker)

**File:** `video-worker/config/worker.properties`

**NỘI DUNG:**
```properties
# IP của máy Server (MÁY NÀY đang chạy server)
server.host=172.21.0.163
server.tcp.port=9000
server.udp.port=9001

# Tên worker (đặt tên khác nhau cho mỗi worker)
worker.name=worker-remote-001
worker.tcp.port=9002
worker.max.concurrent.jobs=3

# Đường dẫn FFmpeg trên MÁY WORKER (cập nhật cho đúng)
ffmpeg.path=C:/ffmpeg/bin/ffmpeg.exe
```

**LƯU Ý QUAN TRỌNG:**
- `server.host` PHẢI là **172.21.0.163** (IP của máy server)
- `ffmpeg.path` phải trỏ đến đường dẫn FFmpeg trên **MÁY WORKER**
- Worker name nên đặt khác nhau cho mỗi worker

---

## BƯỚC 4: KIỂM TRA KẾT NỐI (Trên máy worker)

### Test 1: Ping tới máy Server
```cmd
ping 172.21.0.163
```
Phải thấy reply thành công.

### Test 2: Kiểm tra port 9000 mở chưa
```cmd
telnet 172.21.0.163 9000
```

Hoặc dùng PowerShell:
```powershell
Test-NetConnection -ComputerName 172.21.0.163 -Port 9000
```

Phải thấy kết quả: **TcpTestSucceeded: True**

### Test 3: Kiểm tra port 9001 (UDP)
```powershell
Test-NetConnection -ComputerName 172.21.0.163 -Port 9001
```

---

## BƯỚC 5: BUILD VÀ CHẠY WORKER (Trên máy worker)

### Cách 1: Dùng start-worker.bat
```cmd
cd path\to\video-worker
start-worker.bat
```

### Cách 2: Build thủ công
```cmd
cd path\to\video-worker
mvn clean package -DskipTests
java -jar target/video-worker-fat.jar
```

---

## KIỂM TRA KẾT QUẢ

### Trên Worker - Phải thấy:
```
VideoProcessor initialized with 12 threads
Connecting to server...
Connected to server: 172.21.0.163:9000
Worker registered: worker-remote-001
UDP heartbeat started
Waiting for jobs...
```

### Trên Server - Phải thấy log:
```
Worker connected: worker-remote-001
Worker heartbeat received from worker-remote-001
```

---

## XỬ LÝ LỖI

### Lỗi: "Connection refused"
**Nguyên nhân:** Server chưa chạy hoặc firewall chặn
**Giải pháp:**
1. Kiểm tra server đã chạy: `netstat -ano | findstr ":9000"`
2. Mở firewall trên server: `open-firewall-admin.bat`
3. Kiểm tra lại IP có đúng không

### Lỗi: "Connection timeout"
**Nguyên nhân:** Không cùng mạng hoặc firewall chặn
**Giải pháp:**
1. Ping thử: `ping 172.21.0.163`
2. Đảm bảo cùng mạng WiFi
3. Tắt firewall tạm thời để test

### Lỗi: "Cannot find ffmpeg"
**Nguyên nhân:** Đường dẫn FFmpeg sai trên máy worker
**Giải pháp:**
1. Kiểm tra FFmpeg: `ffmpeg -version`
2. Cập nhật lại `ffmpeg.path` trong worker.properties

---

## FIREWALL RULES (Trên máy Server)

Nếu script không chạy được, mở firewall thủ công với quyền Admin:

```cmd
netsh advfirewall firewall add rule name="Video Server TCP" dir=in action=allow protocol=TCP localport=9000
netsh advfirewall firewall add rule name="Video Server UDP" dir=in action=allow protocol=UDP localport=9001
netsh advfirewall firewall add rule name="Video Server HTTP" dir=in action=allow protocol=TCP localport=8080
```

---

## CHECKLIST

**Trên Server (máy này):**
- [ ] Firewall đã mở cho port 9000, 9001, 8080
- [ ] Server đã chạy (kiểm tra `netstat`)
- [ ] Biết IP của server: 172.21.0.163

**Trên Worker (máy khác):**
- [ ] Java, Maven, FFmpeg đã cài
- [ ] File worker.properties đã sửa `server.host=172.21.0.163`
- [ ] Ping được tới server
- [ ] Port 9000 accessible
- [ ] Worker đã build và chạy

---

## VIDEO DEMO (Nếu cần)

1. **Trên Server:** Truy cập http://localhost:8080/video-server/ để upload video
2. **Trên Worker:** Sẽ tự động nhận job và xử lý
3. Kiểm tra log cả 2 máy để thấy worker nhận job

---

## HỖ TRỢ

Nếu vẫn gặp vấn đề, chạy script troubleshoot:
```cmd
troubleshoot-network.bat
```

Hoặc check log chi tiết của worker và server.
