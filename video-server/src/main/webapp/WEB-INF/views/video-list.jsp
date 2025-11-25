<!-- ============================================ -->
<!-- video-list.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.Video" %>
<!DOCTYPE html>
<html>
<head>
    <title>My Videos</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script>
        // Auto-refresh every 10 seconds to see status updates
        setInterval(function() {
            location.reload();
        }, 10000);

        function openVideoPlayer(videoId) {
            const modal = document.getElementById('playerModal_' + videoId);
            if (modal) modal.style.display = 'block';
        }

        function closeVideoPlayer(videoId) {
            const modal = document.getElementById('playerModal_' + videoId);
            if (modal) modal.style.display = 'none';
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
            if (confirm('Are you sure you want to delete "' + filename + '"? This action cannot be undone.')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/delete-video';
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = 'videoId';
                input.value = videoId;
                form.appendChild(input);
                document.body.appendChild(form);
                form.submit();
            }
        }
    </script>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
    <h1>My Videos</h1>

    <div class="actions">
        <a href="${pageContext.request.contextPath}/upload" class="btn btn-primary">
            Upload New Video
        </a>
    </div>

    <%
        List<Video> videos = (List<Video>) request.getAttribute("videos");

        if (videos == null || videos.isEmpty()) {
    %>
    <div class="empty-state">
        <p>No videos yet. Upload your first video!</p>
    </div>
    <%
    } else {
    %>
    <div class="video-grid">
        <% for (Video video : videos) { %>
        <div class="video-card">
            <div class="video-thumbnail" onclick="openVideoPlayer(<%= video.getId() %>)" style="cursor: pointer;">
                <% if (video.getThumbnailPath() != null) { %>
                <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>"
                     alt="<%= video.getOriginalFilename() %>">
                <% } else { %>
                <div class="no-thumbnail">
                    <span>Processing...</span>
                </div>
                <% } %>
                <% if ("COMPLETED".equals(video.getStatus())) { %>
                <div class="play-button">▶</div>
                <% } %>
            </div>

            <div class="video-info">
                <h3><%= video.getOriginalFilename() %></h3>

                <div class="status-badge status-<%= video.getStatus().toLowerCase() %>">
                    <%= video.getStatus() %>
                </div>

                <p class="meta">
                    Size: <%= String.format("%.2f MB", video.getFileSize() / 1024.0 / 1024.0) %><br>
                    Uploaded: <%= video.getCreatedAt() %>
                </p>

                <div class="video-actions">
                    <% if ("COMPLETED".equals(video.getStatus())) { %>
                    <a href="${pageContext.request.contextPath}/watch?v=<%= video.getId() %>" class="btn btn-primary" target="_blank">
                        Share
                    </a>
                    <% } %>
                    <button class="btn btn-danger" onclick="deleteVideo(<%= video.getId() %>, '<%= video.getOriginalFilename().replace("'", "\\'") %>')">
                        Delete
                    </button>
                </div>
            </div>

            <!-- Video Player Modal -->
            <% if ("COMPLETED".equals(video.getStatus())) { %>
            <div id="playerModal_<%= video.getId() %>" class="modal">
                <div class="modal-content">
                    <span class="close" onclick="closeVideoPlayer(<%= video.getId() %>)">&times;</span>
                    
                    <h2><%= video.getOriginalFilename() %></h2>
                    
                    <video id="video_<%= video.getId() %>" width="100%" height="auto" controls>
                        <source src="${pageContext.request.contextPath}/stream?file=uploads/processed/360p/video_<%= video.getId() %>_360p.mp4" type="video/mp4">
                        Your browser does not support the video tag.
                    </video>
                    
                    <div class="quality-selector">
                        <label>Quality:</label>
                        <button class="btn btn-sm" onclick="changeQuality(<%= video.getId() %>, '144')">144p (Low)</button>
                        <button class="btn btn-sm" onclick="changeQuality(<%= video.getId() %>, '360')">360p (Standard)</button>
                        <button class="btn btn-sm" onclick="changeQuality(<%= video.getId() %>, '720')">720p (HD)</button>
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