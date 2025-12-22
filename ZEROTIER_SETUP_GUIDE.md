# Hướng Dẫn Kết Nối Worker-Server Qua ZeroTier

## 📋 Tổng Quan

ZeroTier tạo mạng LAN ảo để các máy ở **khác mạng** (khác WiFi, khác thành phố) có thể kết nối như thể **cùng mạng LAN**.

**Kịch bản:**
- ✅ Server ở nhà (WiFi A)
- ✅ Worker ở trường/công ty (WiFi B)
- ✅ Kết nối như thể cùng LAN qua ZeroTier

---

## 🚀 BƯỚC 1: Tạo Tài Khoản & Network ZeroTier

### 1.1. Tạo tài khoản (FREE)
1. Truy cập: https://my.zerotier.com/
2. Click **Sign Up** → Đăng nhập bằng Google/GitHub/Email
3. Xác nhận email

### 1.2. Tạo Network
1. Sau khi đăng nhập, click **Create A Network**
2. Sẽ thấy Network vừa tạo với:
   - **Network ID**: 16 ký tự (VD: `1234567890abcdef`)
   - **Network Name**: Đặt tên dễ nhớ (VD: `video-processing-network`)

3. Click vào Network → Cấu hình:
   - **Access Control**: Chọn **Private** (bảo mật hơn)
   - **IPv4 Auto-Assign**: Bật (VD: `192.168.195.0/24`)
   - Lưu lại **Network ID**

**GHI CHÚ QUAN TRỌNG:**
```
Network ID: ________________  (16 ký tự - giữ bí mật!)
```

---

## 🚀 BƯỚC 2: Cài Đặt ZeroTier Trên Máy Server

### 2.1. Download & Install
1. Download: https://www.zerotier.com/download/
2. Chọn **Windows** → Download
3. Chạy installer → Install (Next Next Next)
4. ZeroTier sẽ chạy ở System Tray (góc phải taskbar)

### 2.2. Join Network
1. Click phải icon ZeroTier trên System Tray
2. Chọn **Join Network...**
3. Nhập **Network ID** (16 ký tự từ bước 1.2)
4. Click **Join**

### 2.3. Authorize trên Web Dashboard
1. Quay lại: https://my.zerotier.com/
2. Vào Network đã tạo
3. Kéo xuống phần **Members**
4. Thấy máy Server xuất hiện (chưa authorize):
   ```
   ❌ [địa chỉ MAC] (unauthorized)
   ```
5. **Check vào ô "Auth"** để authorize
6. Đặt tên dễ nhớ (VD: `Server-Home`)
7. Lưu lại **Managed IP** (VD: `192.168.195.101`)

### 2.4. Kiểm Tra IP ZeroTier
Mở CMD trên máy Server:
```cmd
ipconfig | findstr "ZeroTier"
```

Hoặc:
```cmd
ipconfig
```

Tìm adapter **ZeroTier One**, ghi lại IPv4 Address:
```
Ethernet adapter ZeroTier One [1234567890abcdef]:
   IPv4 Address. . . . . . . . . . . : 192.168.195.101
```

**GHI CHÚ QUAN TRỌNG:**
```
Server ZeroTier IP: ________________  (VD: 192.168.195.101)
```

---

## 🚀 BƯỚC 3: Cài Đặt ZeroTier Trên Máy Worker

### 3.1. Download & Install
1. Download ZeroTier trên máy Worker
2. Cài đặt tương tự như máy Server

### 3.2. Join CÙNG Network
1. Click phải icon ZeroTier → **Join Network...**
2. Nhập **CÙNG Network ID** như máy Server
3. Click **Join**

### 3.3. Authorize trên Web Dashboard
1. Quay lại: https://my.zerotier.com/
2. Vào Network
3. Kéo xuống **Members**
4. Thấy máy Worker xuất hiện
5. **Check vào ô "Auth"** để authorize
6. Đặt tên dễ nhớ (VD: `Worker-Office`)
7. Lưu lại **Managed IP** (VD: `192.168.195.102`)

### 3.4. Kiểm Tra IP ZeroTier
Trên máy Worker:
```cmd
ipconfig | findstr "ZeroTier"
```

Ghi lại IPv4 Address:
```
Worker ZeroTier IP: ________________  (VD: 192.168.195.102)
```

---

## 🚀 BƯỚC 4: Test Kết Nối

### 4.1. Từ Worker → Ping Server
Trên máy **Worker**, mở CMD:
```cmd
ping 192.168.195.101
```
(Thay bằng IP ZeroTier của Server)

**Kết quả mong đợi:**
```
Reply from 192.168.195.101: bytes=32 time=50ms TTL=64
Reply from 192.168.195.101: bytes=32 time=48ms TTL=64
```

✅ **Thành công** nếu thấy Reply!

### 4.2. Từ Server → Ping Worker
Trên máy **Server**, mở CMD:
```cmd
ping 192.168.195.102
```
(Thay bằng IP ZeroTier của Worker)

---

## 🚀 BƯỚC 5: Cấu Hình Worker Dùng IP ZeroTier

### 5.1. Sửa File start-worker.bat
Mở file `video-worker/start-worker.bat`, sửa dòng 7:

```bat
set SERVER_HOST=192.168.195.101
```
(Thay bằng **Server ZeroTier IP** của bạn)

### 5.2. Hoặc Chạy Với Tham Số
```cmd
cd video-worker
start-worker.bat 192.168.195.101 worker-remote 9002
```

### 5.3. Hoặc Sửa worker.properties
File: `video-worker/config/worker.properties`
```properties
server.host=192.168.195.101
server.tcp.port=9000
server.udp.port=9001
worker.name=worker-remote-zerotier
worker.tcp.port=9002
worker.max.concurrent.jobs=3
ffmpeg.path=C:/ffmpeg/bin/ffmpeg.exe
```

---

## 🚀 BƯỚC 6: Mở Firewall Trên Máy Server

ZeroTier **KHÔNG tự động mở** Windows Firewall, vẫn phải mở thủ công:

### 6.1. Chạy Script (Đơn Giản)
Trên máy **Server**, chạy:
```cmd
cd E:\PBL4_3
open-firewall-admin.bat
```
(Click phải → Run as Administrator)

### 6.2. Hoặc Thủ Công
```cmd
netsh advfirewall firewall add rule name="Video Server TCP" dir=in action=allow protocol=TCP localport=9000
netsh advfirewall firewall add rule name="Video Server UDP" dir=in action=allow protocol=UDP localport=9001
```

---

## 🚀 BƯỚC 7: Khởi Động Server & Worker

### 7.1. Trên Máy Server
```cmd
cd E:\PBL4_3
start-server.bat
```

Kiểm tra Server đang lắng nghe:
```cmd
netstat -ano | findstr :9000
```

### 7.2. Trên Máy Worker
```cmd
cd video-worker
start-worker.bat 192.168.195.101
```

**Hoặc chạy JAR trực tiếp:**
```cmd
java -jar target/video-worker-fat.jar
```

---

## ✅ KIỂM TRA KẾT NỐI THÀNH CÔNG

### Trên Console Worker, phải thấy:
```
Loading config from: E:\video-worker\worker.properties
Server: 192.168.195.101:9000
Connecting to server...
✅ Connected to server at 192.168.195.101:9000
✅ Worker registered: worker-remote-zerotier (ID: 3)
✅ Heartbeat sent
```

### Trên Console Server, phải thấy:
```
✅ Worker connected: worker-remote-zerotier
   IP: 192.168.195.102
   Port: 9002
```

---

## 📊 CHECKLIST HOÀN CHỈNH

### Trên Web Dashboard (my.zerotier.com):
- [ ] Network đã tạo
- [ ] Network ID đã lưu
- [ ] Máy Server đã authorize (✅ Auth)
- [ ] Máy Worker đã authorize (✅ Auth)
- [ ] Cả 2 máy đều **Online** (màu xanh)

### Trên Máy Server:
- [ ] ZeroTier đã cài và chạy
- [ ] Join Network thành công
- [ ] IP ZeroTier đã có (VD: 192.168.195.101)
- [ ] Firewall đã mở port 9000, 9001
- [ ] Server đang chạy (start-server.bat)
- [ ] Ping được Worker ZeroTier IP

### Trên Máy Worker:
- [ ] ZeroTier đã cài và chạy
- [ ] Join CÙNG Network với Server
- [ ] IP ZeroTier đã có (VD: 192.168.195.102)
- [ ] Ping được Server ZeroTier IP
- [ ] Config server.host đã đổi sang IP ZeroTier
- [ ] Worker đã build (có video-worker-fat.jar)
- [ ] Worker kết nối thành công

---

## 🔍 TROUBLESHOOTING

### Vấn đề 1: Không ping được
**Nguyên nhân:**
- Chưa authorize trên web dashboard
- ZeroTier chưa chạy

**Giải pháp:**
1. Check ZeroTier icon trên System Tray (cả 2 máy)
2. Check web dashboard → Members → Đã authorize chưa
3. Restart ZeroTier: Click phải icon → Quit → Chạy lại

### Vấn đề 2: Ping được nhưng Worker không kết nối
**Nguyên nhân:**
- Firewall chặn port 9000
- Server chưa chạy
- IP trong config sai

**Giải pháp:**
1. Check Server đang chạy: `netstat -ano | findstr :9000`
2. Check Firewall: `netsh advfirewall firewall show rule name="Video Server TCP"`
3. Check IP config: `type video-worker\worker.properties`

### Vấn đề 3: Tốc độ chậm
**Nguyên nhân:**
- Internet chậm
- ZeroTier routing không tối ưu

**Giải pháp:**
1. Check tốc độ Internet cả 2 máy
2. Thử ping xem latency: `ping -t 192.168.195.101`
3. Nếu quá chậm (>200ms), xem xét dùng server gần hơn

### Vấn đề 4: "Network not found"
**Nguyên nhân:**
- Network ID sai
- Network đã xóa

**Giải pháp:**
1. Check lại Network ID (16 ký tự)
2. Vào web dashboard kiểm tra Network còn tồn tại

---

## 💡 LƯU Ý QUAN TRỌNG

### 1. Bảo Mật Network ID
- ⚠️ Network ID như **mật khẩu WiFi**
- ⚠️ Ai có Network ID đều có thể join
- ✅ Chỉ share cho người cần thiết
- ✅ Authorize thủ công trên web dashboard

### 2. IP ZeroTier Có Thể Thay Đổi
- IP ZeroTier **có thể đổi** nếu leave/rejoin network
- **Giải pháp:** Đặt **Static IP** trên web dashboard
  - Vào Members → Click vào máy
  - Managed IPs → Add IP (VD: 192.168.195.100)

### 3. ZeroTier Phải Luôn Chạy
- ZeroTier phải **luôn chạy** khi Worker/Server hoạt động
- Check icon trên System Tray
- Có thể set "Start at boot"

### 4. Firewall Vẫn Cần Mở
- ZeroTier **KHÔNG** thay thế Windows Firewall
- Vẫn phải mở port 9000, 9001 trên Server

---

## 📚 TÀI LIỆU THAM KHẢO

- ZeroTier Download: https://www.zerotier.com/download/
- ZeroTier Dashboard: https://my.zerotier.com/
- Documentation: https://docs.zerotier.com/
- Community: https://discuss.zerotier.com/

---

## 🎯 TÓM TẮT NHANH

```
1. Tạo Network trên my.zerotier.com → Lấy Network ID
2. Cài ZeroTier trên Server → Join Network → Authorize → Lấy IP
3. Cài ZeroTier trên Worker → Join CÙNG Network → Authorize → Lấy IP
4. Test: ping [Server_ZeroTier_IP] từ Worker
5. Sửa: start-worker.bat → SET SERVER_HOST=[Server_ZeroTier_IP]
6. Mở Firewall trên Server: open-firewall-admin.bat
7. Chạy: start-server.bat (Server) và start-worker.bat (Worker)
8. Done! ✅
```

---

## 🎁 BONUS: Nhiều Worker Qua ZeroTier

**Worker 1 (Laptop ở nhà):**
```cmd
start-worker.bat 192.168.195.101 worker-home 9002
```

**Worker 2 (PC ở trường):**
```cmd
start-worker.bat 192.168.195.101 worker-school 9002
```

**Worker 3 (Desktop ở công ty):**
```cmd
start-worker.bat 192.168.195.101 worker-office 9002
```

Tất cả đều kết nối được qua ZeroTier! 🚀
