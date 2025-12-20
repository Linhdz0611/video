<!-- ============================================ -->
<!-- video-list.jsp - My Videos Page with Modern Theme -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.Video" %>
<!DOCTYPE html>
<html>
<head>
    <title>My Videos</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        body {
            background: #ffffff;
            min-height: 100vh;
        }

        .page-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: var(--spacing-2xl) var(--spacing-lg);
        }

        .page-header {
            margin-bottom: var(--spacing-2xl);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: var(--spacing-lg);
        }

        .page-title {
            font-size: var(--font-size-3xl);
            background: var(--gradient-primary);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        /* Video Grid */
        .video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: var(--spacing-xl);
            margin-top: var(--spacing-xl);
        }

        .video-card {
            background: var(--bg-primary);
            border-radius: var(--radius-xl);
            overflow: hidden;
            box-shadow: var(--shadow-md);
            transition: all var(--transition-base);
        }

        .video-card:hover {
            box-shadow: var(--shadow-xl);
            transform: translateY(-4px);
        }

        .video-thumbnail {
            position: relative;
            width: 100%;
            padding-top: 56.25%; /* 16:9 Aspect Ratio */
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
            overflow: hidden;
        }

        .video-thumbnail img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .video-thumbnail-clickable {
            cursor: pointer;
        }

        .no-thumbnail {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            font-size: var(--font-size-lg);
        }

        .play-button {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 60px;
            height: 60px;
            background: var(--gradient-primary);
            color: var(--text-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            opacity: 0;
            transition: opacity var(--transition-base);
            box-shadow: var(--shadow-gradient);
        }

        .video-thumbnail-clickable:hover .play-button {
            opacity: 1;
        }

        .video-info {
            padding: var(--spacing-lg);
        }

        .video-info h3 {
            font-size: var(--font-size-lg);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
            margin-bottom: var(--spacing-sm);
            overflow: hidden;
            text-overflow: ellipsis;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            line-clamp: 2;
            -webkit-box-orient: vertical;
        }

        .video-meta {
            font-size: var(--font-size-sm);
            color: var(--text-secondary);
            margin: var(--spacing-sm) 0;
            display: flex;
            gap: var(--spacing-md);
            flex-wrap: wrap;
        }

        .video-meta span {
            display: flex;
            align-items: center;
            gap: var(--spacing-xs);
        }

        .video-actions {
            display: flex;
            gap: var(--spacing-sm);
            margin-top: var(--spacing-lg);
            flex-wrap: wrap;
        }

        .video-actions .btn {
            flex: 1;
            min-width: auto;
            padding: var(--spacing-sm) var(--spacing-md);
            font-size: var(--font-size-sm);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: var(--spacing-3xl) var(--spacing-lg);
            background: var(--bg-primary);
            border-radius: var(--radius-xl);
            box-shadow: var(--shadow-md);
        }

        .empty-state-icon {
            font-size: 4rem;
            margin-bottom: var(--spacing-lg);
            opacity: 0.5;
        }

        .empty-state-title {
            font-size: var(--font-size-xl);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
            margin-bottom: var(--spacing-sm);
        }

        .empty-state-message {
            font-size: var(--font-size-base);
            color: var(--text-secondary);
            margin-bottom: var(--spacing-xl);
        }

        /* Modal */
        .modal {
            display: none;
            position: fixed;
            z-index: var(--z-modal);
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: var(--bg-overlay);
            overflow: auto;
        }

        .modal-content {
            background-color: var(--bg-primary);
            margin: 5% auto;
            padding: var(--spacing-2xl);
            border-radius: var(--radius-xl);
            width: 90%;
            max-width: 900px;
            box-shadow: var(--shadow-2xl);
            position: relative;
        }

        .modal-content h2 {
            margin-bottom: var(--spacing-lg);
            color: var(--text-primary);
        }

        .close {
            position: absolute;
            right: var(--spacing-lg);
            top: var(--spacing-lg);
            font-size: 2rem;
            font-weight: var(--font-weight-bold);
            color: var(--text-muted);
            cursor: pointer;
            transition: color var(--transition-fast);
            line-height: 1;
        }

        .close:hover {
            color: var(--error-color);
        }

        .quality-selector {
            margin-top: var(--spacing-lg);
            padding: var(--spacing-lg);
            background: var(--bg-secondary);
            border-radius: var(--radius-lg);
            display: flex;
            gap: var(--spacing-sm);
            align-items: center;
            flex-wrap: wrap;
        }

        .quality-selector label {
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
            margin-right: var(--spacing-sm);
        }

        /* Responsive */
        @media (max-width: 768px) {
            .video-grid {
                grid-template-columns: 1fr;
            }

            .page-header {
                flex-direction: column;
                align-items: stretch;
            }

            .video-actions {
                flex-direction: column;
            }

            .video-actions .btn {
                width: 100%;
            }
        }
    </style>
    </style>
    <script>
        let statusUpdateInterval = null;
        
        function updateVideoStatus(videoId) {
            fetch('${pageContext.request.contextPath}/api/video-status?id=' + videoId)
                .then(response => response.json())
                .then(data => {
                    const statusBadge = document.querySelector(`[data-video-id="${videoId}"] .badge`);
                    if (statusBadge && data.status) {
                        // Only update if status actually changed
                        const currentStatus = statusBadge.textContent.trim();
                        if (currentStatus !== data.status) {
                            const statusLower = data.status.toLowerCase();
                            statusBadge.className = 'badge';
                            if (statusLower === 'completed') statusBadge.className += ' badge-success';
                            else if (statusLower === 'processing') statusBadge.className += ' badge-warning';
                            else if (statusLower === 'failed') statusBadge.className += ' badge-error';
                            else statusBadge.className += ' badge-info';
                            statusBadge.textContent = data.status;
                        }
                    }
                })
                .catch(err => console.log('Status update failed for video ' + videoId));
        }
        
        function startStatusPolling() {
            // Clear any existing interval
            if (statusUpdateInterval) {
                clearInterval(statusUpdateInterval);
            }
            
            statusUpdateInterval = setInterval(function() {
                // Don't update if any modal is open
                const anyModalOpen = Array.from(document.querySelectorAll('.modal')).some(m => m.style.display === 'block');
                if (anyModalOpen) return;
                
                document.querySelectorAll('[data-video-id]').forEach(el => {
                    const status = el.querySelector('.badge')?.textContent;
                    if (status === 'PENDING' || status === 'PROCESSING') {
                        const videoId = el.getAttribute('data-video-id');
                        updateVideoStatus(videoId);
                    }
                });
            }, 5000);
        }
        
        // Start polling when page loads
        startStatusPolling();

        function openVideoPlayer(videoId) {
            const modal = document.getElementById('playerModal_' + videoId);
            if (modal) {
                modal.style.display = 'block';
                // Auto play video when modal opens
                const video = document.getElementById('video_' + videoId);
                if (video) {
                    video.play().catch(e => console.log('Auto-play prevented:', e));
                }
            }
        }

        function closeVideoPlayer(videoId) {
            const modal = document.getElementById('playerModal_' + videoId);
            if (modal) {
                modal.style.display = 'none';
                // Pause and reset video when closing
                const video = document.getElementById('video_' + videoId);
                if (video) {
                    video.pause();
                    video.currentTime = 0;
                }
            }
        }

        function changeQuality(videoId, quality) {
            const video = document.getElementById('video_' + videoId);
            if (video) {
                const currentTime = video.currentTime;
                video.src = '${pageContext.request.contextPath}/stream?file=uploads/processed/' + quality + 'p/video_' + videoId + '_' + quality + 'p.mp4';
                video.currentTime = currentTime;
                video.play();
            }
        }

        function deleteVideo(videoId, filename) {
            if (confirm('Bạn có chắc chắn muốn xóa "' + filename + '"? Hành động này không thể hoàn tác.')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/delete-video';
                
                const videoIdInput = document.createElement('input');
                videoIdInput.type = 'hidden';
                videoIdInput.name = 'videoId';
                videoIdInput.value = videoId;
                form.appendChild(videoIdInput);
                
                const csrfInput = document.createElement('input');
                csrfInput.type = 'hidden';
                csrfInput.name = '_csrf';
                csrfInput.value = window.csrfToken || '';
                form.appendChild(csrfInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }

        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('.video-thumbnail-clickable').forEach(thumb => {
                thumb.addEventListener('click', function() {
                    const videoId = this.getAttribute('data-video-id');
                    openVideoPlayer(videoId);
                });
            });

            document.querySelectorAll('.btn-close-player').forEach(btn => {
                btn.addEventListener('click', function() {
                    const videoId = this.getAttribute('data-video-id');
                    closeVideoPlayer(videoId);
                });
            });

            document.querySelectorAll('.btn-change-quality').forEach(btn => {
                btn.addEventListener('click', function() {
                    const videoId = this.getAttribute('data-video-id');
                    const quality = this.getAttribute('data-quality');
                    changeQuality(videoId, quality);
                });
            });

            document.querySelectorAll('.btn-delete-video').forEach(btn => {
                btn.addEventListener('click', function() {
                    const videoId = this.getAttribute('data-video-id');
                    const filename = this.getAttribute('data-filename');
                    deleteVideo(videoId, filename);
                });
            });
            
            // Close modal when clicking outside
            document.querySelectorAll('.modal').forEach(modal => {
                modal.addEventListener('click', function(e) {
                    if (e.target === this) {
                        const videoId = this.id.replace('playerModal_', '');
                        closeVideoPlayer(videoId);
                    }
                });
            });
            
            // Prevent body scroll when modal is open
            const observer = new MutationObserver(function(mutations) {
                mutations.forEach(function(mutation) {
                    if (mutation.attributeName === 'style') {
                        const modal = mutation.target;
                        if (modal.classList.contains('modal')) {
                            if (modal.style.display === 'block') {
                                document.body.style.overflow = 'hidden';
                            } else {
                                // Only restore if no other modal is open
                                const anyModalOpen = Array.from(document.querySelectorAll('.modal')).some(m => m.style.display === 'block');
                                if (!anyModalOpen) {
                                    document.body.style.overflow = '';
                                }
                            }
                        }
                    }
                });
            });
            
            document.querySelectorAll('.modal').forEach(modal => {
                observer.observe(modal, { attributes: true, attributeFilter: ['style'] });
            });
        });
    </script>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="page-container">
    <div class="page-header">
        <h1 class="page-title">Video Của Tôi</h1>
        <a href="${pageContext.request.contextPath}/upload" class="btn btn-primary">
            📤 Tải video lên
        </a>
    </div>

    <%
        List<Video> videos = (List<Video>) request.getAttribute("videos");

        if (videos == null || videos.isEmpty()) {
    %>
    <div class="empty-state">
        <div class="empty-state-icon">🎬</div>
        <div class="empty-state-title">Chưa có Video</div>
        <div class="empty-state-message">Tải video đầu tiên của bạn lên để bắt đầu!</div>
        <a href="${pageContext.request.contextPath}/upload" class="btn btn-primary">
            📤 Tải video lên
        </a>
    </div>
    <%
    } else {
    %>
    <div class="video-grid">
        <% for (Video video : videos) {
            String statusClass = "";
            if ("COMPLETED".equals(video.getStatus())) statusClass = "badge-success";
            else if ("PROCESSING".equals(video.getStatus())) statusClass = "badge-warning";
            else if ("FAILED".equals(video.getStatus())) statusClass = "badge-error";
            else statusClass = "badge-info";
        %>
        <div class="video-card" data-video-id="<%= video.getId() %>">
            <div class="video-thumbnail video-thumbnail-clickable" data-video-id="<%= video.getId() %>">
                <% if (video.getThumbnailPath() != null && !video.getThumbnailPath().isEmpty()) { %>
                <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>"
                     alt="<%= video.getOriginalFilename() %>"
                     onerror="this.src='${pageContext.request.contextPath}/uploads/thumbnails/default-thumbnail.svg';">
                <% } else { %>
                <img src="${pageContext.request.contextPath}/uploads/thumbnails/default-thumbnail.svg"
                     alt="Default thumbnail">
                <% } %>
                <% if ("COMPLETED".equals(video.getStatus())) { %>
                <div class="play-button">▶</div>
                <% } %>
            </div>

            <div class="video-info">
                <h3><%= video.getTitle() != null && !video.getTitle().isEmpty() ? video.getTitle() : video.getOriginalFilename() %></h3>
                
                <span class="badge <%= statusClass %>">
                    <%= video.getStatus() %>
                </span>

                <div class="video-meta">
                    <% if (video.getViews() > 0) { %>
                    <span>👁️ <%= video.getViews() %> views</span>
                    <% } %>
                    <span>💾 <%= String.format("%.2f MB", video.getFileSize() / 1024.0 / 1024.0) %></span>
                    <span>📅 <%= video.getCreatedAt() %></span>
                </div>

                <div class="video-actions">
                    <% if ("COMPLETED".equals(video.getStatus())) { %>
                    <a href="${pageContext.request.contextPath}/watch?id=<%= video.getId() %>" class="btn btn-primary btn-sm" target="_blank">
                        ▶️ Xem
                    </a>
                    <% } %>
                    <a href="${pageContext.request.contextPath}/edit-video?id=<%= video.getId() %>" class="btn btn-secondary btn-sm">
                        ✏️ Sửa
                    </a>
                    <button class="btn btn-error btn-sm btn-delete-video" 
                            data-video-id="<%= video.getId() %>" 
                            data-filename="<%= video.getOriginalFilename().replace("\"", "&quot;") %>">
                        🗑️ Xóa
                    </button>
                </div>
            </div>

            <!-- Video Player Modal -->
            <% if ("COMPLETED".equals(video.getStatus())) { %>
            <div id="playerModal_<%= video.getId() %>" class="modal">
                <div class="modal-content">
                    <span class="close btn-close-player" data-video-id="<%= video.getId() %>">&times;</span>
                    
                    <h2><%= video.getOriginalFilename() %></h2>
                    
                    <video id="video_<%= video.getId() %>" width="100%" height="auto" controls>
                        <source src="${pageContext.request.contextPath}/stream?file=uploads/processed/360p/video_<%= video.getId() %>_360p.mp4" type="video/mp4">
                        Your browser does not support the video tag.
                    </video>
                    
                    <div class="quality-selector">
                        <label>Quality:</label>
                        <button class="btn btn-sm btn-change-quality" data-video-id="<%= video.getId() %>" data-quality="144">144p</button>
                        <button class="btn btn-sm btn-change-quality" data-video-id="<%= video.getId() %>" data-quality="240">240p</button>
                        <button class="btn btn-sm btn-change-quality" data-video-id="<%= video.getId() %>" data-quality="360">360p</button>
                        <button class="btn btn-sm btn-change-quality" data-video-id="<%= video.getId() %>" data-quality="480">480p</button>
                        <button class="btn btn-sm btn-change-quality" data-video-id="<%= video.getId() %>" data-quality="720">720p</button>
                        <button class="btn btn-sm btn-change-quality" data-video-id="<%= video.getId() %>" data-quality="1080">1080p</button>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>
    <%
        }
    %>
</div>
</body>
</html>