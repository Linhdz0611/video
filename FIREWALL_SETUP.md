# FIREWALL REQUIREMENTS

## 📋 Tóm tắt

### ✅ **Máy SERVER (máy này - 172.21.0.163)**
**CẦN mở firewall** cho các port:
- **TCP Port 9000**: Nhận kết nối từ Workers
- **UDP Port 9001**: Nhận heartbeat từ Workers

### ❌ **Máy WORKER (máy khác)**
**KHÔNG cần mở firewall** vì:
- Worker chỉ kết nối RA ngoài (outbound connection)
- Worker KHÔNG nhận kết nối từ Server
- Windows Firewall mặc định cho phép kết nối outbound

---

## 🔧 Cách mở Firewall trên máy SERVER

### Cách 1: Dùng Script (Đơn giản nhất)
1. Mở File Explorer, vào thư mục `E:\PBL4_3`
2. Tìm file: **`open-firewall-admin.bat`**
3. **Click phải** vào file
4. Chọn: **"Run as administrator"** (Chạy với quyền quản trị)
5. Nhấn "Yes" khi hỏi quyền
6. Đợi script chạy xong → Thấy "✅ FIREWALL CONFIGURATION COMPLETED"

### Cách 2: Thủ công qua Command Prompt
1. Nhấn `Win + X`, chọn **"Command Prompt (Admin)"** hoặc **"Windows Terminal (Admin)"**
2. Chạy lệnh:
```bash
netsh advfirewall firewall add rule name="Video Server TCP" dir=in action=allow protocol=TCP localport=9000
netsh advfirewall firewall add rule name="Video Server UDP" dir=in action=allow protocol=UDP localport=9001
```

### Cách 3: Dùng Windows Defender Firewall GUI
1. Nhấn `Win + R`, gõ: `wf.msc`, nhấn Enter
2. Click **"Inbound Rules"** (Quy tắc kết nối đến)
3. Click **"New Rule..."** (Tạo quy tắc mới)
4. Chọn **"Port"** → Next
5. Chọn **TCP**, gõ port: **9000** → Next
6. Chọn **"Allow the connection"** → Next
7. Check tất cả: Domain, Private, Public → Next
8. Đặt tên: **Video Server TCP** → Finish
9. Lặp lại với **UDP port 9001**

---

## ✅ Kiểm tra Firewall đã mở chưa

### Trên máy SERVER:
```bash
# Check firewall rules
netsh advfirewall firewall show rule name="Video Server TCP"
netsh advfirewall firewall show rule name="Video Server UDP"

# Check ports đang LISTEN
netstat -ano | findstr ":9000"
netstat -ano | findstr ":9001"
```

Kết quả mong đợi:
```
Rule Name:                            Video Server TCP
Enabled:                              Yes
Direction:                            In
Protocol:                             TCP
LocalPort:                            9000
Action:                               Allow

Rule Name:                            Video Server UDP
Enabled:                              Yes
Direction:                            In
Protocol:                             UDP
LocalPort:                            9001
Action:                               Allow
```

---

## 🔍 Troubleshooting

### Lỗi: "The requested operation requires elevation"
**Nguyên nhân**: Chưa chạy với quyền Administrator

**Giải pháp**:
- Script: Click phải → "Run as administrator"
- CMD: Mở "Command Prompt (Admin)"

### Lỗi: Worker không kết nối được
**Check list**:
1. ✅ Server đang chạy (`start-server.bat`)
2. ✅ Firewall đã mở (chạy `open-firewall-admin.bat`)
3. ✅ Cùng mạng WiFi/LAN
4. ✅ IP đúng trong `worker.properties` (172.21.0.163)
5. ✅ Ping được: `ping 172.21.0.163`

### Lỗi: "Port already in use"
**Trên Worker**: Thay đổi `worker.tcp.port` sang port khác (9003, 9004, 9005...)

---

## 📝 Tóm tắt Port Usage

| Component | Machine | Port | Protocol | Firewall | Direction |
|-----------|---------|------|----------|----------|-----------|
| Server TCP | Server | 9000 | TCP | ✅ CẦN MỞ | Inbound |
| Server UDP | Server | 9001 | UDP | ✅ CẦN MỞ | Inbound |
| Server HTTP | Server | 8080 | TCP | Optional | Inbound |
| Worker TCP | Worker | 9002+ | TCP | ❌ Không cần | Outbound |

---

## 🎯 Kết luận

**Server (máy này)**:
- ✅ CẦN chạy: `open-firewall-admin.bat` với quyền Admin
- ✅ Port 9000 và 9001 phải mở
- ✅ Sau khi mở xong, không cần làm gì thêm

**Worker (máy khác)**:
- ❌ KHÔNG cần mở firewall
- ❌ KHÔNG cần quyền Admin
- ✅ Chỉ cần cấu hình `worker.properties` đúng
- ✅ Chạy: `java -jar target/video-worker-fat.jar`
