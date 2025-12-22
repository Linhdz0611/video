# Hướng Dẫn Chạy Worker Nhanh với File .BAT

## 📋 Tóm Tắt

Thay vì phải sửa file `worker.properties` thủ công, bây giờ bạn có thể sử dụng các file `.bat` để tự động cấu hình và khởi động worker.

---

## 🚀 Cách Sử Dụng

### **Option 1: Worker trên MÁY KHÁC (Remote)**

**File:** [video-worker/start-worker-remote.bat](video-worker/start-worker-remote.bat)

**Cách dùng:**
1. Copy thư mục `video-worker` sang máy Worker
2. Mở file `start-worker-remote.bat` bằng Notepad
3. Sửa các dòng cấu hình (dòng 13-22):

```bat
REM Server IP (IP cua may Server)
SET SERVER_IP=10.10.58.168          ← Thay bằng IP máy Server

REM Worker Name (dat ten khac cho moi worker)
SET WORKER_NAME=worker-remote-001   ← Đặt tên riêng cho worker

REM Worker TCP Port (moi worker dung port khac: 9002, 9003, 9004...)
SET WORKER_PORT=9002                ← Dùng port khác cho mỗi worker

REM FFmpeg Path (duong dan FFmpeg tren may Worker)
SET FFMPEG_PATH=C:/ffmpeg/bin/ffmpeg.exe  ← Đường dẫn FFmpeg trên máy Worker
```

4. **Double-click** file `start-worker-remote.bat` để chạy
5. File sẽ tự động:
   - Tạo cấu hình tạm thời
   - Backup config cũ
   - Build project (nếu chưa có JAR)
   - Test ping tới server
   - Khởi động worker
   - Restore config cũ khi tắt

---

### **Option 2: Worker trên CÙNG MÁY (Local)**

**File:** [video-worker/start-worker-local.bat](video-worker/start-worker-local.bat)

**Cách dùng:**
1. Mở file `start-worker-local.bat`
2. Sửa các cấu hình nếu cần (worker name, port, ffmpeg path)
3. **Double-click** để chạy

---

## ⚙️ Cấu Hình Chi Tiết

### **SERVER_IP**
- **Máy khác**: Dùng IP thực của máy Server
  - Ví dụ: `10.10.58.168`, `192.168.1.100`
  - Kiểm tra bằng `ipconfig` trên máy Server
- **Cùng máy**: Dùng `localhost`

### **WORKER_NAME**
- Đặt tên khác nhau cho mỗi worker
- Ví dụ: `worker-remote-001`, `worker-remote-002`, `worker-pc2`

### **WORKER_PORT**
- **Máy khác**: Có thể dùng cùng port (9002) vì khác máy
- **Cùng máy**: Phải dùng port khác nhau (9002, 9003, 9004...)

### **FFMPEG_PATH**
- Đường dẫn đầy đủ tới `ffmpeg.exe` trên máy Worker
- Ví dụ: `C:/ffmpeg/bin/ffmpeg.exe`
- Download FFmpeg: https://ffmpeg.org/download.html

---

## 🎯 Ví Dụ Cấu Hình

### **Ví dụ 1: Worker trên máy khác - WiFi**
```bat
SET SERVER_IP=10.10.58.168
SET WORKER_NAME=worker-laptop
SET WORKER_PORT=9002
SET FFMPEG_PATH=C:/ffmpeg/bin/ffmpeg.exe
```

### **Ví dụ 2: Worker thứ 2 trên máy khác**
```bat
SET SERVER_IP=10.10.58.168
SET WORKER_NAME=worker-desktop
SET WORKER_PORT=9002  ← Cùng port OK vì khác máy
SET FFMPEG_PATH=D:/tools/ffmpeg/bin/ffmpeg.exe
```

### **Ví dụ 3: Worker cục bộ (cùng máy với Server)**
```bat
SET SERVER_IP=localhost
SET WORKER_NAME=worker-local
SET WORKER_PORT=9002
SET FFMPEG_PATH=C:/ffmpeg/bin/ffmpeg.exe
```

---

## ✅ Ưu Điểm

| Cách cũ (sửa .properties) | Cách mới (.bat) |
|---------------------------|-----------------|
| ❌ Phải mở file properties | ✅ Chỉnh trong file .bat |
| ❌ Dễ sai syntax | ✅ Format rõ ràng |
| ❌ Phải build thủ công | ✅ Tự động build nếu cần |
| ❌ Không test kết nối | ✅ Tự động ping test |
| ❌ Config bị thay đổi vĩnh viễn | ✅ Tự động restore khi tắt |

---

## 🔍 Troubleshooting

### **Lỗi: Cannot ping server**
- Kiểm tra IP server đúng chưa (`ipconfig` trên máy Server)
- Kiểm tra cùng mạng WiFi/LAN chưa
- Thử chạy tiếp (chọn Y) vì có thể firewall chặn ping nhưng vẫn kết nối được

### **Lỗi: Build failed**
- Kiểm tra Maven đã cài chưa: `mvn -version`
- Chạy thủ công: `mvn clean package -DskipTests`

### **Lỗi: FFmpeg not found**
- Kiểm tra đường dẫn FFmpeg có đúng không
- Test: Mở CMD, gõ `C:/ffmpeg/bin/ffmpeg.exe -version`

### **Lỗi: Connection refused**
- Kiểm tra Server đã chạy chưa (chạy `start-server.bat` trên máy Server)
- Kiểm tra firewall đã mở chưa (chạy `open-firewall-admin.bat` trên máy Server)

---

## 📝 Lưu Ý

1. **File .bat chỉ thay đổi config TẠM THỜI:**
   - Khi tắt worker, config gốc sẽ được restore
   - File `worker.properties.backup` là bản backup

2. **Có thể tạo nhiều file .bat:**
   - Copy `start-worker-remote.bat` → `start-worker-laptop.bat`
   - Copy `start-worker-remote.bat` → `start-worker-pc2.bat`
   - Mỗi file có config khác nhau

3. **Không cần quyền Administrator:**
   - Worker không cần mở firewall
   - Chỉ cần double-click và chạy

---

## 🚀 Quick Start (TL;DR)

**Trên máy Server:**
```cmd
cd E:\PBL4_3
start-server.bat
```

**Trên máy Worker (máy khác):**
1. Copy folder `video-worker` sang
2. Sửa IP trong `start-worker-remote.bat` (dòng 13)
3. Double-click `start-worker-remote.bat`
4. Done! ✅

---

## 📚 Tài Liệu Liên Quan

- [WORKER_REMOTE_SETUP.md](WORKER_REMOTE_SETUP.md) - Hướng dẫn chi tiết setup remote worker
- [WORKER_REMOTE_CONNECTION.md](WORKER_REMOTE_CONNECTION.md) - Troubleshooting kết nối
- [FIREWALL_SETUP.md](FIREWALL_SETUP.md) - Cấu hình firewall
- [NETWORK_CONNECTION_FIX.md](NETWORK_CONNECTION_FIX.md) - Khắc phục lỗi mạng
