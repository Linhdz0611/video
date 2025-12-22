# Video Worker - Quick Start Guide

## 🚀 Cách Chạy Worker Siêu Nhanh

### **Option 1: Dùng Mặc Định (Không Cần Tham Số)**

```cmd
cd video-worker
start-worker.bat
```

Worker sẽ tự động kết nối đến: `10.10.58.168:9000`

---

### **Option 2: Truyền IP Server (Giống PDF Worker)**

```cmd
cd video-worker
start-worker.bat 10.10.58.168
```

---

### **Option 3: Truyền Đầy Đủ Tham Số**

```cmd
cd video-worker
start-worker.bat [SERVER_IP] [WORKER_NAME] [WORKER_PORT]
```

**Ví dụ:**

```cmd
# Worker trên laptop
start-worker.bat 10.10.58.168 worker-laptop 9002

# Worker trên PC desktop
start-worker.bat 10.10.58.168 worker-desktop 9003

# Worker trên máy khác cùng WiFi
start-worker.bat 192.168.1.100 worker-remote 9002
```

---

## 📋 Các Tham Số

| Tham số | Mặc định | Mô tả |
|---------|----------|-------|
| **[SERVER_IP]** | `10.10.58.168` | IP máy Server |
| **[WORKER_NAME]** | `worker-001` | Tên worker (phải khác nhau) |
| **[WORKER_PORT]** | `9002` | Port TCP của worker |

---

## ✅ Ưu Điểm Cách Mới

| Cách cũ | Cách mới (giống PDF Worker) |
|---------|----------------------------|
| ❌ Phải sửa file .properties | ✅ Chỉ cần gọi với tham số |
| ❌ Phải sửa SET trong .bat | ✅ Truyền trực tiếp command line |
| ❌ Khó nhớ, dễ sai | ✅ Đơn giản, nhanh |

---

## 🎯 Ví Dụ Thực Tế

### **Scenario 1: Chạy Worker Local (Cùng Máy Server)**

```cmd
cd E:\PBL4_3\video-worker
start-worker.bat localhost worker-local 9002
```

### **Scenario 2: Chạy Worker Trên Laptop (Cùng WiFi)**

1. Kiểm tra IP Server: `ipconfig` → Ví dụ: `10.10.58.168`
2. Copy folder `video-worker` sang laptop
3. Chạy:
```cmd
cd video-worker
start-worker.bat 10.10.58.168 worker-laptop 9002
```

### **Scenario 3: Chạy Nhiều Worker Trên Các Máy Khác**

**Máy 1 (Laptop):**
```cmd
start-worker.bat 10.10.58.168 worker-laptop 9002
```

**Máy 2 (Desktop):**
```cmd
start-worker.bat 10.10.58.168 worker-desktop 9002
```

**Máy 3 (PC Gaming):**
```cmd
start-worker.bat 10.10.58.168 worker-gaming 9002
```

> ⚠️ **Lưu ý:** Worker port có thể giống nhau vì chạy trên **máy khác**

---

## 🔧 Cấu Hình Mặc Định

Nếu không truyền tham số, worker sẽ dùng:

```bat
Server: 10.10.58.168:9000
Worker Name: worker-001
Worker Port: 9002
FFmpeg: C:/ffmpeg-2025-09-10-git-c1dc2e2b7c-full_build/bin/ffmpeg.exe
```

Để thay đổi mặc định, sửa file [start-worker.bat](start-worker.bat) (dòng 6-11):

```bat
set SERVER_HOST=10.10.58.168
set SERVER_PORT=9000
set WORKER_NAME=worker-001
set WORKER_PORT=9002
set FFMPEG_PATH=C:/ffmpeg/bin/ffmpeg.exe
```

---

## 📝 So Sánh Với PDF Worker

### **PDF Worker:**
```cmd
start-worker.bat 192.168.195.69 7777
```

### **Video Worker (Cách Mới):**
```cmd
start-worker.bat 10.10.58.168 worker-001 9002
```

**Giống nhau:**
- ✅ Truyền IP server qua command line
- ✅ Không cần sửa file config
- ✅ Tự động backup/restore config
- ✅ Test ping trước khi chạy

**Khác nhau:**
- Video worker có thêm tham số worker name và port
- Video worker dùng properties file, PDF worker có thể dùng args

---

## 🚀 Quick Start TL;DR

**Trên máy Server:**
```cmd
cd E:\PBL4_3
start-server.bat
```

**Trên máy Worker:**
```cmd
cd video-worker
start-worker.bat 10.10.58.168
```

**Done!** ✅

---

## 🔍 Troubleshooting

### **Lỗi: JAR file not found**
```cmd
mvn clean package -DskipTests
```

### **Lỗi: Cannot ping server**
- Kiểm tra cùng WiFi: `ipconfig`
- IP phải có dạng `10.10.58.x`
- Hoặc bỏ qua warning, worker vẫn sẽ thử kết nối

### **Lỗi: Connection refused**
- Kiểm tra Server đã chạy: `netstat -ano | findstr :9000`
- Kiểm tra firewall: Chạy `open-firewall-admin.bat` trên Server

---

## 📚 Files Liên Quan

- [start-worker.bat](start-worker.bat) - Script chính (DÙNG FILE NÀY!)
- [start-worker-local.bat](start-worker-local.bat) - Cách cũ (local)
- [start-worker-remote.bat](start-worker-remote.bat) - Cách cũ (remote)
- [config/worker.properties](config/worker.properties) - Config gốc
