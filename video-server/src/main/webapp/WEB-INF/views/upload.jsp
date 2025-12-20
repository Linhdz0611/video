<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Tải Video Lên - VideoStream</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login-modal.css">
    <style>
        :root {
            /* Palette theo mockup: xanh dương chủ đạo */
            --primary-color: #4A90E2;   /* Xanh dương */
            --secondary-color: #5BA3F5; /* Xanh dương nhạt */
            --success: #10B981;
            --bg-main: #F5F7FA;        /* Nền xám rất nhạt */
            --bg-card: #FFFFFF;        /* Thẻ trắng */
            --bg-light: #F9FAFB;
            --text-primary: #1F2937;   /* Chữ đen đậm */
            --text-secondary: #6B7280; /* Chữ xám */
            --border-color: #E5E7EB;
            --border-light: #F3F4F6;
            --danger: #EF4444;         /* Đỏ */
            --warning: #F59E0B;        /* Cam */
            --info: #3B82F6;           /* Xanh info */
            --shadow-sm: 0 1px 3px rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 12px rgba(0, 0, 0, 0.08);
            --shadow-lg: 0 10px 30px rgba(0, 0, 0, 0.12);
        }

        body {
            background: var(--bg-main);
            color: var(--text-primary);
            padding-top: 80px;
            line-height: 1.6;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
        }

        .container {
            max-width: 900px;
            margin: 0 auto;
            padding: 2rem;
        }

        h1 {
            font-size: 2.5rem;
            margin-bottom: 2rem;
            color: var(--primary-color);
            font-weight: 700;
            text-align: center;
        }

        .upload-box {
            background: var(--bg-card);
            padding: 2.5rem;
            border-radius: 12px;
            border: 1px solid var(--border-color);
            box-shadow: var(--shadow-md);
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--text-primary);
        }

        .required {
            color: var(--danger);
        }

        .form-group input[type="text"],
        .form-group input[type="file"],
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 0.75rem;
            background: var(--bg-light);
            border: 1px solid var(--border-color);
            border-radius: 8px;
            color: var(--text-primary);
            font-size: 1rem;
            transition: border-color 0.15s ease, box-shadow 0.15s ease, background-color 0.15s ease;
        }

        .form-group input:hover,
        .form-group select:hover,
        .form-group textarea:hover {
            border-color: var(--primary-color);
            background: #ffffff;
        }

        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: var(--primary-color);
            background: #ffffff;
            box-shadow: 0 0 0 1px rgba(22, 163, 74, 0.2);
        }

        .info-box {
            margin-top: 1.5rem;
            padding: 1.25rem 1.5rem;
            background: var(--bg-light);
            border-radius: 10px;
            border: 1px solid var(--border-color);
        }

        .info-box ul {
            margin: 0.5rem 0 0 1.5rem;
            color: var(--text-secondary);
            line-height: 1.8;
        }

        .info-box strong {
            color: var(--primary-color);
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 0.75rem 2rem;
            border-radius: 999px;
            border: none;
            font-weight: 600;
            font-size: 1rem;
            cursor: pointer;
            width: 100%;
            box-shadow: var(--shadow-sm);
            transition: transform 0.15s ease, box-shadow 0.15s ease, background-color 0.15s ease;
        }

        .btn-primary {
            background: var(--primary-color);
            color: #ffffff;
        }

        .btn-primary:hover:not(:disabled) {
            background: #15803d;
            box-shadow: var(--shadow-md);
            transform: translateY(-1px);
        }

        .btn-primary:disabled {
            opacity: 0.6;
            cursor: not-allowed;
            background: #9ca3af;
        }

        .btn-secondary {
            background: #ffffff;
            color: var(--primary-color);
            border: 1px solid var(--border-color);
            width: auto;
            min-width: 220px;
        }

        .btn-secondary:hover {
            background: var(--bg-light);
            border-color: var(--primary-color);
            box-shadow: var(--shadow-sm);
        }

        .success,
        .error {
            padding: 0.9rem 1.25rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            font-weight: 500;
            text-align: center;
        }

        .success {
            background: #ecfdf3;
            border: 1px solid #bbf7d0;
            color: #166534;
        }

        .error {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
        }

        .actions {
            text-align: center;
            margin-top: 2rem;
        }

        /* Progress Bar Styling */
        #upload-progress {
            margin: 20px 0;
        }

        .progress-bar-container {
            background: var(--bg-light);
            border-radius: 8px;
            height: 28px;
            overflow: hidden;
            border: 1px solid var(--border-color);
            position: relative;
        }

        .progress-bar-fill {
            background: var(--primary-color);
            height: 100%;
            width: 0%;
            transition: width 0.3s ease-out;
            border-radius: 8px;
        }

        .progress-info {
            display: flex;
            justify-content: space-between;
            margin-top: 10px;
            font-size: 0.9rem;
            color: var(--text-secondary);
            font-weight: 500;
        }
    </style>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
    <h1>📤 Tải Video Lên</h1>

    <% if (request.getAttribute("success") != null) { %>
    <div class="success">
        ✓ <%= request.getAttribute("success") %>
    </div>
    <% } %>

    <% if (request.getAttribute("error") != null) { %>
    <div class="error">
        ✗ <%= request.getAttribute("error") %>
    </div>
    <% } %>

    <div class="upload-box">
        <form method="post" action="${pageContext.request.contextPath}/upload"
              enctype="multipart/form-data" id="uploadForm">

            <!-- Video File Upload -->
            <div class="form-group">
                <label for="video">Chọn tệp video (MP4): <span class="required">*</span></label>
                <input type="file" id="video" name="video" accept="video/mp4" required>
                <small class="form-help">Định dạng hỗ trợ: MP4. Kích thước tối đa: 500 MB</small>
            </div>

            <!-- Video Metadata -->
            <div class="form-group">
                <label for="title">Tiêu đề video:</label>
                <input type="text" id="title" name="title" placeholder="Nhập tiêu đề video" maxlength="255">
                <small class="form-help">Để trống để sử dụng tên tệp làm tiêu đề</small>
            </div>

            <div class="form-group">
                <label for="description">Mô tả:</label>
                <textarea id="description" name="description" rows="4" placeholder="Nhập mô tả video" maxlength="5000"></textarea>
                <small class="form-help">Mô tả tùy chọn cho nội dung video của bạn</small>
            </div>

            <div class="form-group">
                <label for="category">Danh mục:</label>
                <select id="category" name="category">
                    <option value="General">Tổng hợp</option>
                    <option value="Music">Âm nhạc</option>
                    <option value="Gaming">Trò chơi</option>
                    <option value="Education">Giáo dục</option>
                    <option value="Entertainment">Giải trí</option>
                    <option value="Sports">Thể thao</option>
                    <option value="Tech">Công nghệ</option>
                    <option value="Cooking">Nấu ăn</option>
                    <option value="Travel">Du lịch</option>
                    <option value="Comedy">Hài hước</option>
                </select>
            </div>

            <div class="form-group">
                <label for="tags">Thẻ (Tag):</label>
                <input type="text" id="tags" name="tags" placeholder="Ví dụ: hướng dẫn, mẹo hay, vlog" maxlength="500">
                <small class="form-help">Phân cách các thẻ bằng dấu phẩy</small>
            </div>

            <div class="form-group">
                <label for="thumbnail">Hình thu nhỏ tùy chỉnh (Tùy chọn):</label>
                <input type="file" id="thumbnail" name="thumbnail" accept="image/jpeg,image/png,image/jpg">
                <small class="form-help">Tải lên hình ảnh (JPEG/PNG). Nếu không có, hệ thống sẽ tự động tạo từ video.</small>
            </div>

            <div class="form-group">
                <label for="privacy">Quyền riêng tư:</label>
                <select id="privacy" name="privacy">
                    <option value="PUBLIC">Công khai - Mọi người đều có thể xem</option>
                    <option value="UNLISTED">Không công khai - Chỉ người có link mới xem được</option>
                    <option value="PRIVATE">Riêng tư - Chỉ mình bạn xem được</option>
                </select>
            </div>

            <div class="info-box">
                <p><strong>🎬 Quá trình xử lý bao gồm:</strong></p>
                <ul>
                    <li>Tạo hình thu nhỏ (Thumbnail)</li>
                    <li>Chuyển đổi độ phân giải (144p, 360p, 720p)</li>
                    <li>Tối ưu hóa video để phát trực tuyến mượt mà</li>
                </ul>
                <p>📦 Dung lượng tối đa: 500 MB</p>
            </div>

            <div id="upload-progress" style="display: none;">
                <div class="progress-bar-container">
                    <div class="progress-bar-fill" id="progress-fill"></div>
                </div>
                <div class="progress-info">
                    <span id="progress-text">0%</span>
                    <span id="progress-chunks">Đang tải lên...</span>
                </div>
            </div>

            <button type="submit" class="btn btn-primary" id="submitBtn">📤 Tải Lên & Xử Lý</button>
        </form>
    </div>

    <div class="actions">
        <a href="${pageContext.request.contextPath}/videos" class="btn btn-secondary">
            📹 Xem Video Của Tôi
        </a>
    </div>
</div>

<script>
    // Script xử lý form đơn giản (Nếu bạn dùng ChunkUpload, hãy thay thế logic ở đây)
    const form = document.getElementById('uploadForm');
    const submitBtn = document.getElementById('submitBtn');
    const progressDiv = document.getElementById('upload-progress');
    const progressFill = document.getElementById('progress-fill');
    const progressText = document.getElementById('progress-text');

    form.addEventListener('submit', function(e) {
        const fileInput = document.getElementById('video');
        const file = fileInput.files[0];

        if (!file) {
            alert('Vui lòng chọn một tệp video.');
            e.preventDefault();
            return false;
        }

        if (file.size > 500 * 1024 * 1024) {
            alert('Kích thước tệp vượt quá giới hạn 500 MB.');
            e.preventDefault();
            return false;
        }

        if (!file.name.toLowerCase().endsWith('.mp4')) {
            alert('Chỉ hỗ trợ định dạng tệp MP4.');
            e.preventDefault();
            return false;
        }

        // Hiển thị UI loading
        submitBtn.disabled = true;
        submitBtn.textContent = '⏳ Đang tải lên...';
        progressDiv.style.display = 'block';

        // Giả lập thanh progress bar (Nếu dùng ChunkUploader thật thì bỏ đoạn này đi)
        let progress = 0;
        const interval = setInterval(() => {
            progress += 2; // Tăng chậm hơn chút cho thực tế
            if (progress >= 95) {
                clearInterval(interval);
                progressText.textContent = '95% - Đang xử lý máy chủ...';
                progressFill.style.width = '95%';
            } else {
                progressFill.style.width = progress + '%';
                progressText.textContent = progress + '%';
            }
        }, 100);

        return true;
    });
</script>

<script src="${pageContext.request.contextPath}/js/login-modal.js"></script>
<!-- Nếu bạn đã lưu đoạn JS ChunkUploader vào file riêng, hãy import ở đây -->
<!-- <script src="${pageContext.request.contextPath}/js/chunk-uploader.js"></script> -->
</body>
</html>