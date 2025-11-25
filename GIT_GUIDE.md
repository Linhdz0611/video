# Git Guide - Push Project to GitHub

## 📋 Chuẩn Bị

### 1. Cài Git

```bash
git --version
```

Nếu chưa có: https://git-scm.com/downloads

### 2. Cấu Hình Git (Lần Đầu)

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### 3. Tạo Repository Trên GitHub

1. Vào https://github.com
2. Click "New repository"
3. Đặt tên: `video-processing-platform` (hoặc tên khác)
4. **KHÔNG** chọn "Initialize with README"
5. Click "Create repository"
6. Copy URL: `https://github.com/username/video-processing-platform.git`

---

## 🚀 Push Lên GitHub

### Bước 1: Initialize Git

```bash
cd E:\PBL4_3
git init
```

### Bước 2: Add Remote

```bash
git remote add origin https://github.com/username/video-processing-platform.git
```

**Thay `username` và `video-processing-platform` bằng thông tin của bạn!**

### Bước 3: Check Files

```bash
git status
```

Sẽ thấy:
- ✅ `.gitignore` - Đã có
- ✅ `SETUP.md` - Đã có
- ✅ `GIT_GUIDE.md` - File này
- ✅ `video-server/` - Source code
- ✅ `video-worker/` - Source code
- ❌ `target/` - Ignored (build files)
- ❌ `uploads/` - Ignored (video files)

### Bước 4: Add Files

```bash
git add .
```

### Bước 5: Commit

```bash
git commit -m "Initial commit: Video processing platform with distributed workers"
```

### Bước 6: Push

```bash
git branch -M main
git push -u origin main
```

**Nhập GitHub username và password (hoặc personal access token)**

---

## 🔑 GitHub Personal Access Token

Nếu GitHub yêu cầu token thay vì password:

### Tạo Token

1. Vào https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Đặt tên: `video-processing-platform`
4. Chọn scopes:
   - ✅ `repo` (full control)
5. Click "Generate token"
6. **Copy token** (chỉ hiện 1 lần!)

### Sử Dụng Token

Khi push, nhập:
- Username: `your-github-username`
- Password: `paste-your-token-here`

---

## 📝 Commit Messages Tốt

### Format

```
<type>: <subject>

<body>
```

### Types

- `feat`: Tính năng mới
- `fix`: Sửa lỗi
- `docs`: Cập nhật documentation
- `refactor`: Refactor code
- `test`: Thêm tests
- `chore`: Maintenance

### Examples

```bash
git commit -m "feat: Add server-side video processing fallback"
git commit -m "fix: Resolve path duplication in TCPServer"
git commit -m "docs: Add setup guide and Git instructions"
```

---

## 🔄 Workflow Sau Này

### 1. Làm Thay Đổi

```bash
# Edit files...
```

### 2. Check Changes

```bash
git status
git diff
```

### 3. Add & Commit

```bash
git add .
git commit -m "feat: Add new feature"
```

### 4. Push

```bash
git push
```

---

## 👥 Hướng Dẫn Người Khác Clone

### Clone Repository

```bash
git clone https://github.com/username/video-processing-platform.git
cd video-processing-platform
```

### Setup (Xem SETUP.md)

```bash
# 1. Setup database
mysql -u root -p < video-server/src/main/resources/schema.sql

# 2. Build
cd video-server && mvn clean package -DskipTests && cd ..
cd video-worker && mvn clean package -DskipTests && cd ..

# 3. Run
cd video-server && mvn jetty:run
```

---

## 🌿 Branching Strategy

### Main Branch

```bash
main  # Production-ready code
```

### Feature Branches

```bash
# Tạo branch mới
git checkout -b feature/new-feature

# Làm việc...
git add .
git commit -m "feat: Implement new feature"

# Push branch
git push -u origin feature/new-feature

# Merge vào main (sau khi review)
git checkout main
git merge feature/new-feature
git push
```

### Hotfix Branches

```bash
# Tạo hotfix
git checkout -b hotfix/critical-bug

# Fix bug...
git add .
git commit -m "fix: Critical bug in video processing"

# Merge ngay vào main
git checkout main
git merge hotfix/critical-bug
git push
```

---

## 🔍 Useful Git Commands

### Check Status

```bash
git status              # Files changed
git log                 # Commit history
git log --oneline       # Compact history
git diff                # Changes not staged
git diff --staged       # Changes staged
```

### Undo Changes

```bash
git checkout -- file.txt    # Discard changes in file
git reset HEAD file.txt     # Unstage file
git reset --soft HEAD~1     # Undo last commit (keep changes)
git reset --hard HEAD~1     # Undo last commit (discard changes)
```

### Branches

```bash
git branch                  # List branches
git branch feature-x        # Create branch
git checkout feature-x      # Switch branch
git checkout -b feature-x   # Create and switch
git branch -d feature-x     # Delete branch
```

### Remote

```bash
git remote -v               # List remotes
git fetch                   # Fetch changes
git pull                    # Fetch + merge
git push                    # Push changes
```

---

## 📦 .gitignore Đã Có

File `.gitignore` đã được tạo với:

```
# Maven build files
target/

# IDE files
.idea/
*.iml
.vscode/

# OS files
.DS_Store
Thumbs.db

# Application files
uploads/
test-workers/

# Logs
*.log
```

**Không cần chỉnh sửa gì!**

---

## ✅ Checklist Trước Khi Push

- [ ] Code đã build thành công
- [ ] Đã test chạy được
- [ ] Đã xóa sensitive data (passwords, API keys)
- [ ] Đã update `.gitignore`
- [ ] Đã viết commit message rõ ràng
- [ ] Đã check `git status` không có file thừa

---

## 🎯 Quick Start Commands

```bash
# First time
cd E:\PBL4_3
git init
git remote add origin https://github.com/username/repo.git
git add .
git commit -m "Initial commit"
git branch -M main
git push -u origin main

# After changes
git add .
git commit -m "feat: Your changes"
git push
```

---

## 📞 Troubleshooting

### Lỗi: "remote origin already exists"

```bash
git remote remove origin
git remote add origin https://github.com/username/repo.git
```

### Lỗi: "failed to push"

```bash
git pull --rebase
git push
```

### Lỗi: "Authentication failed"

- Check username/password
- Hoặc dùng Personal Access Token

---

**Chúc bạn thành công!** 🚀

