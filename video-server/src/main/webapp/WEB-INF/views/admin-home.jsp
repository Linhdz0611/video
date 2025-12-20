<!-- ============================================ -->
<!-- admin-home.jsp - Admin Homepage with Video Player -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.Video" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Home - Video Streaming Platform</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/movie-style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login-modal.css">
    <!-- Video.js CSS -->
    <link href="https://vjs.zencdn.net/8.3.0/video-js.css" rel="stylesheet"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        /* YouTube-like Watch Page Layout */
        .watch-page-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 24px;
        }
        
        .watch-page-layout {
            display: grid;
            grid-template-columns: 1fr 400px;
            gap: 24px;
        }
        
        @media (max-width: 1200px) {
            .watch-page-layout {
                grid-template-columns: 1fr;
            }
        }
        
        /* Main Video Section */
        .main-video-section {
            min-width: 0; /* Prevent grid overflow */
        }
        
        .admin-video-player-wrapper {
            position: relative;
            background: #000;
            border-radius: 12px;
            overflow: hidden;
            margin-bottom: 16px;
            width: 100%;
            aspect-ratio: 16 / 9;
        }
        
        .admin-video-player-wrapper .video-js {
            width: 100%;
            height: 100%;
            position: absolute;
            top: 0;
            left: 0;
        }
        
        .admin-video-info {
            color: var(--movie-text, #1F2937);
            margin-bottom: 24px;
        }
        
        .admin-video-info h1 {
            margin: 0 0 12px 0;
            font-size: 20px;
            font-weight: 500;
            line-height: 1.4;
            color: var(--movie-text, #1F2937);
        }
        
        .admin-video-info .meta {
            color: var(--movie-text-secondary, #6B7280);
            font-size: 14px;
            margin-top: 12px;
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
        }
        
        .admin-video-info .meta span {
            display: inline-flex;
            align-items: center;
        }
        
        .admin-video-info .meta .separator {
            color: var(--movie-text-secondary, #9CA3AF);
        }
        
        .video-actions-bar {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 12px 0;
            border-top: 1px solid var(--movie-light-gray, #E5E7EB);
            border-bottom: 1px solid var(--movie-light-gray, #E5E7EB);
            margin: 16px 0;
        }
        
        .video-action-btn {
            display: flex;
            align-items: center;
            gap: 8px;
            background: transparent;
            border: none;
            color: var(--movie-text, #1F2937);
            cursor: pointer;
            padding: 8px 16px;
            border-radius: 18px;
            font-size: 14px;
            transition: background 0.2s;
        }
        
        .video-action-btn:hover {
            background: var(--movie-gray, #F3F4F6);
        }
        
        .video-action-btn.active {
            color: var(--movie-orange, #4A90E2);
        }
        
        /* Sidebar - Related Videos */
        .related-videos-sidebar {
            min-width: 0;
        }
        
        .related-videos-title {
            font-size: 16px;
            font-weight: 500;
            margin-bottom: 16px;
            color: var(--movie-text, #1F2937);
        }
        
        .related-video-item {
            display: flex;
            gap: 12px;
            margin-bottom: 16px;
            cursor: pointer;
            transition: opacity 0.2s;
        }
        
        .related-video-item:hover {
            opacity: 0.8;
        }
        
        .related-video-thumbnail {
            width: 168px;
            height: 94px;
            background: var(--movie-gray, #F3F4F6);
            border-radius: 4px;
            overflow: hidden;
            flex-shrink: 0;
        }
        
        .related-video-thumbnail img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .related-video-info {
            flex: 1;
            min-width: 0;
        }
        
        .related-video-title {
            font-size: 14px;
            font-weight: 500;
            color: var(--movie-text, #1F2937);
            margin: 0 0 4px 0;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .related-video-meta {
            font-size: 12px;
            color: var(--movie-text-secondary, #6B7280);
        }
        
        .close-video-btn {
            position: absolute;
            top: 12px;
            right: 12px;
            background: rgba(0, 0, 0, 0.7);
            color: white;
            border: none;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            cursor: pointer;
            font-size: 24px;
            z-index: 10;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background 0.2s;
        }
        
        .close-video-btn:hover {
            background: rgba(0, 0, 0, 0.9);
        }
        
        /* Hide homepage sections when watching */
        .admin-container.watching-video .trending-section,
        .admin-container.watching-video .video-grid-section {
            display: none;
        }
    </style>
</head>
<body class="admin-dashboard">
    <!-- Header -->
    <header class="movie-header">
        <div class="header-top">
            <a href="${pageContext.request.contextPath}/home/admin" class="logo">
                <span class="logo-text">VideoStream - Admin</span>
            </a>
            
            <div class="search-bar-container">
                <form action="${pageContext.request.contextPath}/search" method="GET" class="search-form">
                    <input type="text" name="q" placeholder="Tìm kiếm..." class="search-input" 
                           value="${param.q != null ? param.q : ''}">
                    <button type="submit" class="search-button">🔍</button>
                </form>
            </div>
            
            <div class="user-actions">
                <% if (session.getAttribute("username") != null) { %>
                    <a href="${pageContext.request.contextPath}/upload" class="btn-upload">📤 Upload</a>
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn-upload" style="margin-right: 8px;">📊 Dashboard</a>
                    <span class="user-name"><%= session.getAttribute("username") %></span>
                    <a href="${pageContext.request.contextPath}/logout" class="btn-logout" onclick="event.preventDefault(); handleLogout();">Đăng xuất</a>
                <% } else { %>
                    <button class="btn-login" onclick="loginModal.open()">Đăng nhập</button>
                <% } %>
            </div>
        </div>
        
        <!-- Navigation Menu -->
        <nav class="nav-menu">
            <div class="nav-menu-container">
                <a href="${pageContext.request.contextPath}/home/admin" class="nav-item active">
                    <span class="icon">🏠</span>
                    <span>Admin Home</span>
                </a>
                <a href="${pageContext.request.contextPath}/dashboard" class="nav-item">
                    <span class="icon">📊</span>
                    <span>Dashboard</span>
                </a>
                <a href="${pageContext.request.contextPath}/videos" class="nav-item">
                    <span class="icon">📹</span>
                    <span>All Videos</span>
                </a>
                <a href="${pageContext.request.contextPath}/workers" class="nav-item">
                    <span class="icon">👷</span>
                    <span>Workers</span>
                </a>
                <a href="${pageContext.request.contextPath}/home" class="nav-item">
                    <span class="icon">👁️</span>
                    <span>User View</span>
                </a>
            </div>
        </nav>
    </header>

    <!-- Main Container -->
    <%
        Video watchVideo = (Video) request.getAttribute("watchVideo");
        List<Video> trendingVideos = (List<Video>) request.getAttribute("trendingVideos");
        List<Video> popularVideos = (List<Video>) request.getAttribute("popularVideos");
        List<Video> recentVideos = (List<Video>) request.getAttribute("recentVideos");
        
        if (trendingVideos == null) trendingVideos = new java.util.ArrayList<>();
        if (popularVideos == null) popularVideos = new java.util.ArrayList<>();
        if (recentVideos == null) recentVideos = new java.util.ArrayList<>();
        
        // Debug logging
        System.out.println("=== admin-home.jsp Debug ===");
        System.out.println("watchVideo: " + (watchVideo != null && watchVideo.getId() > 0 ? "EXISTS (ID: " + watchVideo.getId() + ")" : "NULL"));
        System.out.println("trendingVideos size: " + (trendingVideos != null ? trendingVideos.size() : 0));
        System.out.println("popularVideos size: " + (popularVideos != null ? popularVideos.size() : 0));
        System.out.println("recentVideos size: " + (recentVideos != null ? recentVideos.size() : 0));
    %>
    <div class="admin-container <%= watchVideo != null ? "watching-video" : "" %>">
        <!-- Debug info -->
        <% if (request.getAttribute("error") != null) { %>
        <div style="background: #EF4444; color: white; padding: 16px; border-radius: 8px; margin-bottom: 24px;">
            <strong>Error:</strong> <%= request.getAttribute("error") %>
        </div>
        <% } %>

        <!-- YouTube-like Watch Page Layout (if watching a video) -->
        <% if (watchVideo != null) { %>
        <script>
            console.log('✅ watchVideo is NOT NULL, ID: <%= watchVideo != null ? watchVideo.getId() : 0 %>');
        </script>
        <div class="watch-page-container">
            <div class="watch-page-layout">
                <!-- Main Video Section -->
                <div class="main-video-section">
                    <div class="admin-video-player-wrapper">
                        <button class="close-video-btn" onclick="window.location.href='${pageContext.request.contextPath}/home/admin'">&times;</button>
                        <!-- Video.js Player -->
                        <video id="adminVideoPlayer" class="video-js vjs-default-skin vjs-big-play-centered" 
                               controls preload="auto" width="100%" height="100%">
                            <p class="vjs-no-js">
                                To view this video please enable JavaScript, and consider upgrading to a web browser that
                                <a href="https://videojs.com/html5-video-support/" target="_blank">supports HTML5 video</a>.
                            </p>
                        </video>
                    </div>
                    
                    <div class="admin-video-info">
                        <h1><%= watchVideo != null ? (watchVideo.getTitle() != null && !watchVideo.getTitle().isEmpty() ? watchVideo.getTitle() : watchVideo.getOriginalFilename()) : "No Video" %></h1>
                        
                        <div class="video-actions-bar">
                            <button class="video-action-btn" onclick="toggleLike()">
                                <span>👍</span>
                                <span><%= watchVideo != null && watchVideo.getLikes() > 0 ? watchVideo.getLikes() : "" %></span>
                            </button>
                            <button class="video-action-btn" onclick="toggleDislike()">
                                <span>👎</span>
                                <span><%= watchVideo != null && watchVideo.getDislikes() > 0 ? watchVideo.getDislikes() : "" %></span>
                            </button>
                            <button class="video-action-btn">
                                <span>📤</span>
                                <span>Share</span>
                            </button>
                            <button class="video-action-btn">
                                <span>💾</span>
                                <span>Save</span>
                            </button>
                        </div>
                        
                        <div class="meta">
                            <span><strong><%= watchVideo != null ? watchVideo.getViews() : 0 %></strong> views</span>
                            <span class="separator">•</span>
                            <span><%= watchVideo != null && watchVideo.getCreatedAt() != null ? getTimeAgo(watchVideo.getCreatedAt()) : "" %></span>
                            <span class="separator">•</span>
                            <span>Status: <strong><%= watchVideo != null ? watchVideo.getStatus() : "N/A" %></strong></span>
                        </div>
                    </div>
                </div>
                
                <!-- Sidebar - Related Videos -->
                <div class="related-videos-sidebar">
                    <h3 class="related-videos-title">Related Videos</h3>
                    <% 
                        // Show related videos (exclude current video)
                        int count = 0;
                        for (Video video : recentVideos) {
                            if ((watchVideo != null && video.getId() == watchVideo.getId()) || count >= 10) continue;
                            String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                                ? video.getTitle() 
                                : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                            int viewsCount = video.getViews() > 0 ? video.getViews() : 0;
                            String views = formatViews(viewsCount);
                    %>
                    <div class="related-video-item" onclick="window.location.href='${pageContext.request.contextPath}/home/admin/watch?id=<%= video.getId() %>'">
                        <div class="related-video-thumbnail">
                            <% if (video.getThumbnailPath() != null) { %>
                            <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" alt="<%= videoTitle %>">
                            <% } else { %>
                            <div style="width: 100%; height: 100%; background: var(--movie-gray); display: flex; align-items: center; justify-content: center; color: var(--movie-text-secondary);">
                                <span>No Thumbnail</span>
                            </div>
                            <% } %>
                        </div>
                        <div class="related-video-info">
                            <h4 class="related-video-title"><%= videoTitle %></h4>
                            <div class="related-video-meta">
                                <span><%= views %> views</span>
                                <span class="separator">•</span>
                                <span><%= video.getCreatedAt() != null ? getTimeAgo(video.getCreatedAt()) : "" %></span>
                            </div>
                        </div>
                    </div>
                    <% 
                            count++;
                        } 
                    %>
                </div>
            </div>
        </div>
        <% } else { %>
        <script>
            console.warn('⚠️ watchVideo is NULL - video player will not be displayed');
        </script>
        <% } %>

        <!-- Trending Section -->
        <% if (!trendingVideos.isEmpty() && watchVideo == null) { %>
        <section class="trending-section">
            <div class="section-header">
                <span class="section-icon">🔥</span>
                <h2 class="section-title">ĐANG THỊNH HÀNH</h2>
            </div>
            
            <div class="trending-grid">
                <% 
                    int index = 1;
                    for (Video video : trendingVideos) {
                        if (index > 4) break;
                        String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                            ? video.getTitle() 
                            : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                        double rating = calculateRating(video);
                %>
                <div class="trending-card" onclick="window.location.href='${pageContext.request.contextPath}/home/admin/watch?id=<%= video.getId() %>'">
                    <div class="trending-card-number"><%= index %></div>
                    <% if (video.getThumbnailPath() != null) { %>
                    <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                         alt="<%= videoTitle %>" class="trending-poster">
                    <% } else { %>
                    <div class="trending-poster" style="background: var(--movie-gray); display: flex; align-items: center; justify-content: center; color: var(--movie-text-secondary);">
                        <span>No Thumbnail</span>
                    </div>
                    <% } %>
                    <% if ("PROCESSING".equals(video.getStatus())) { %>
                    <div class="processing-badge">Đang xử lý</div>
                    <% } %>
                    <div class="trending-card-info">
                        <h3 class="trending-card-title"><%= videoTitle %></h3>
                        <div class="trending-card-rating">
                            <span class="rating-star">⭐</span>
                            <span><%= String.format("%.1f", rating) %></span>
                        </div>
                    </div>
                </div>
                <% 
                        index++;
                    } 
                %>
            </div>
        </section>
        <% } %>

        <!-- Top Viewed Section -->
        <% if (!popularVideos.isEmpty() && watchVideo == null) { %>
        <section class="video-grid-section">
            <div class="section-header">
                <span class="section-icon">🏆</span>
                <h2 class="section-title">Top Xem Nhiều</h2>
            </div>
            
            <div class="video-grid">
                <% for (Video video : popularVideos) {
                    if (video.getViews() <= 0) continue;
                    String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                        ? video.getTitle() 
                        : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                    double rating = calculateRating(video);
                    int viewsCount = video.getViews() > 0 ? video.getViews() : 0;
                    String views = formatViews(viewsCount);
                %>
                <div class="video-card" onclick="window.location.href='${pageContext.request.contextPath}/home/admin/watch?id=<%= video.getId() %>'">
                    <% if (video.getThumbnailPath() != null) { %>
                    <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                         alt="<%= videoTitle %>" class="video-poster">
                    <% } else { %>
                    <div class="video-poster" style="display: flex; align-items: center; justify-content: center; color: var(--movie-text-secondary);">
                        <span>No Thumbnail</span>
                    </div>
                    <% } %>
                    <% if ("PROCESSING".equals(video.getStatus())) { %>
                    <div class="processing-badge">Đang xử lý</div>
                    <% } %>
                    <div class="video-card-info">
                        <h3 class="video-card-title"><%= videoTitle %></h3>
                        <div class="video-card-meta">
                            <span class="video-card-rating">
                                <span class="rating-star">⭐</span>
                                <span><%= String.format("%.1f", rating) %></span>
                            </span>
                            <span>•</span>
                            <span><%= views %> lượt xem</span>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </section>
        <% } %>

        <!-- Recently Updated Section -->
        <% if (!recentVideos.isEmpty() && watchVideo == null) { %>
        <section class="video-grid-section">
            <div class="section-header">
                <span class="section-icon">🆕</span>
                <h2 class="section-title">Mới Cập Nhật</h2>
            </div>
            
            <div class="video-grid">
                <% for (Video video : recentVideos) {
                    String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                        ? video.getTitle() 
                        : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                    double rating = calculateRating(video);
                    String timeAgo = video.getCreatedAt() != null ? getTimeAgo(video.getCreatedAt()) : "";
                %>
                <div class="video-card" onclick="window.location.href='${pageContext.request.contextPath}/home/admin/watch?id=<%= video.getId() %>'">
                    <% if (video.getThumbnailPath() != null) { %>
                    <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                         alt="<%= videoTitle %>" class="video-poster">
                    <% } else { %>
                    <div class="video-poster" style="display: flex; align-items: center; justify-content: center; color: var(--movie-text-secondary);">
                        <span>No Thumbnail</span>
                    </div>
                    <% } %>
                    <% if ("PROCESSING".equals(video.getStatus())) { %>
                    <div class="processing-badge">Đang xử lý</div>
                    <% } %>
                    <div class="video-card-info">
                        <h3 class="video-card-title"><%= videoTitle %></h3>
                        <div class="video-card-meta">
                            <span class="video-card-rating">
                                <span class="rating-star">⭐</span>
                                <span><%= String.format("%.1f", rating) %></span>
                            </span>
                            <% if (!timeAgo.isEmpty()) { %>
                            <span>•</span>
                            <span><%= timeAgo %></span>
                            <% } %>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </section>
        <% } %>

        <!-- Empty State -->
        <% if (trendingVideos.isEmpty() && popularVideos.isEmpty() && recentVideos.isEmpty() && watchVideo == null) { %>
        <div class="empty-state">
            <div class="empty-icon">📹</div>
            <h2>Chưa có video nào</h2>
            <p>Hãy là người đầu tiên upload video!</p>
            <a href="${pageContext.request.contextPath}/upload" class="btn btn-primary">Upload Video</a>
        </div>
        <% } %>
    </div>

<!-- Set global context path -->
<script>
    window.CONTEXT_PATH = '${pageContext.request.contextPath}';
</script>
<!-- Video.js Scripts -->
<script src="https://vjs.zencdn.net/8.3.0/video.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/hls.js@latest"></script>
<script src="https://cdn.jsdelivr.net/npm/videojs-hls-quality-selector@1.0.0/dist/videojs-hls-quality-selector.min.js"></script>
<!-- Login Modal Script -->
<script src="${pageContext.request.contextPath}/js/login-modal.js"></script>

<%
    // Prepare video data for JavaScript (outside script tag to avoid IDE errors)
    int jsVideoId = 0;
    String jsVideoStatus = "";
    boolean hasVideo = false;
    if (watchVideo != null) {
        jsVideoId = watchVideo.getId();
        jsVideoStatus = watchVideo.getStatus() != null ? watchVideo.getStatus() : "";
        hasVideo = true;
    }
%>

<!-- Pass data to JavaScript via data attribute -->
<div id="video-data" 
     data-video-id="<%= jsVideoId %>" 
     data-video-status="<%= jsVideoStatus %>" 
     data-has-video="<%= hasVideo %>" 
     style="display:none;"></div>

<script>
    let adminVideoPlayer = null;
    
    // Get video data from data attribute (avoiding JSP expression in JS for IDE compatibility)
    var videoDataEl = document.getElementById('video-data');
    var jsVideoId = videoDataEl ? parseInt(videoDataEl.getAttribute('data-video-id')) || 0 : 0;
    var jsVideoStatus = videoDataEl ? (videoDataEl.getAttribute('data-video-status') || '') : '';
    var jsHasVideo = videoDataEl ? (videoDataEl.getAttribute('data-has-video') === 'true') : false;
    
    if (jsHasVideo) {
        console.log('=== Admin Video Player Initialization ===');
        console.log('Video ID:', jsVideoId);
        console.log('Video Status:', jsVideoStatus);
        
        // Wait for all scripts to load
        function initAdminPlayer() {
            const videoId = jsVideoId;
        const contextPath = window.CONTEXT_PATH || '${pageContext.request.contextPath}';
        const hlsMasterUrl = contextPath + '/hls?videoId=' + videoId + '&file=master.m3u8';
        const mp4Url = contextPath + '/stream?file=uploads/processed/360p/video_' + videoId + '_360p.mp4';
        
        console.log('Context Path:', contextPath);
        console.log('HLS URL:', hlsMasterUrl);
        console.log('MP4 URL:', mp4Url);
        
        // Check if Video.js is loaded
        if (typeof videojs === 'undefined') {
            console.warn('Video.js not loaded yet, retrying...');
            setTimeout(initAdminPlayer, 200);
            return;
        }
        
        const videoEl = document.getElementById('adminVideoPlayer');
        if (!videoEl) {
            console.error('Video element not found!');
            return;
        }
        
        console.log('Video element found, initializing player...');
        
        // Try HLS first, then fallback to MP4
        checkAndLoadVideo(videoId, contextPath, hlsMasterUrl, mp4Url, videoEl);
    }
    
    function checkAndLoadVideo(videoId, contextPath, hlsMasterUrl, mp4Url, videoEl) {
        // Check if HLS master playlist exists
        console.log('Checking HLS availability...');
        fetch(hlsMasterUrl, { method: 'HEAD' })
            .then(response => {
                console.log('HLS check response:', response.status, response.statusText);
                if (response.ok) {
                    console.log('HLS available, initializing Video.js with HLS...');
                    initAdminVideoJSPlayer(videoId, contextPath, hlsMasterUrl, videoEl);
                } else {
                    console.log('HLS not available (status: ' + response.status + '), using MP4 fallback');
                    initAdminMP4Fallback(videoId, contextPath, mp4Url, videoEl);
                }
            })
            .catch(error => {
                console.warn('HLS check failed:', error);
                console.log('Using MP4 fallback due to error');
                initAdminMP4Fallback(videoId, contextPath, mp4Url, videoEl);
            });
    }
    
    } // End of initAdminPlayer function
    
    // Start initialization when DOM is ready (only if video exists)
    if (jsHasVideo) {
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', initAdminPlayer);
        } else {
            // DOM already loaded
            setTimeout(initAdminPlayer, 100);
        }
    } // End of if (jsHasVideo)
    
    function initAdminVideoJSPlayer(videoId, contextPath, hlsMasterUrl, videoEl) {
        console.log('Initializing Video.js with HLS...');
        
        try {
            // Dispose existing player if any
            if (adminVideoPlayer) {
                adminVideoPlayer.dispose();
                adminVideoPlayer = null;
            }
            
            // Initialize Video.js player
            adminVideoPlayer = videojs(videoEl, {
                controls: true,
                responsive: true,
                fluid: true,
                playbackRates: [0.5, 0.75, 1, 1.25, 1.5, 2],
                html5: {
                    vhs: {
                        overrideNative: true
                    }
                }
            });
            
            console.log('Video.js player created');
            
            // Wait for player ready
            adminVideoPlayer.ready(function() {
                console.log('Admin Video.js player ready');
                
                // Enable HLS Quality Selector
                if (typeof adminVideoPlayer.hlsQualitySelector === 'function') {
                    try {
                        adminVideoPlayer.hlsQualitySelector({
                            displayCurrentQuality: true,
                            placementIndex: 1
                        });
                        console.log('✅ HLS Quality Selector enabled');
                    } catch (e) {
                        console.warn('Failed to enable quality selector:', e);
                    }
                } else {
                    console.warn('⚠️ HLS Quality Selector plugin not loaded');
                }
                
                // Load HLS source
                console.log('Loading HLS source:', hlsMasterUrl);
                adminVideoPlayer.src({
                    src: hlsMasterUrl,
                    type: 'application/x-mpegURL'
                });
                
                // Event listeners
                adminVideoPlayer.on('loadstart', function() {
                    console.log('Video.js: Load start');
                });
                
                adminVideoPlayer.on('loadedmetadata', function() {
                    console.log('Video.js: Metadata loaded');
                });
                
                adminVideoPlayer.on('canplay', function() {
                    console.log('Video.js: Can play');
                });
                
                // Error handling
                adminVideoPlayer.on('error', function() {
                    const error = adminVideoPlayer.error();
                    console.error('❌ Video.js HLS error:', error);
                    if (error) {
                        console.error('Error code:', error.code);
                        console.error('Error message:', error.message);
                        
                        // Try MP4 fallback on any error
                        const mp4Url = contextPath + '/stream?file=uploads/processed/360p/video_' + videoId + '_360p.mp4';
                        console.log('Trying MP4 fallback:', mp4Url);
                        adminVideoPlayer.src({
                            src: mp4Url,
                            type: 'video/mp4'
                        });
                    }
                });
            });
        } catch (error) {
            console.error('Failed to initialize Video.js:', error);
            // Fallback to MP4
            const mp4Url = contextPath + '/stream?file=uploads/processed/360p/video_' + videoId + '_360p.mp4';
            initAdminMP4Fallback(videoId, contextPath, mp4Url, videoEl);
        }
    }
    
    function initAdminMP4Fallback(videoId, contextPath, mp4Url, videoEl) {
        console.log('Initializing Video.js with MP4 fallback...');
        console.log('MP4 URL:', mp4Url);
        
        try {
            // Dispose existing player if any
            if (adminVideoPlayer) {
                adminVideoPlayer.dispose();
                adminVideoPlayer = null;
            }
            
            // Initialize Video.js with MP4
            adminVideoPlayer = videojs(videoEl, {
                controls: true,
                responsive: true,
                fluid: true,
                playbackRates: [0.5, 0.75, 1, 1.25, 1.5, 2]
            });
            
            console.log('Video.js player created (MP4 mode)');
            
            adminVideoPlayer.ready(function() {
                console.log('Admin Video.js player ready (MP4)');
                
                // Load MP4 source
                console.log('Loading MP4 source:', mp4Url);
                adminVideoPlayer.src({
                    src: mp4Url,
                    type: 'video/mp4'
                });
                
                // Event listeners
                adminVideoPlayer.on('loadstart', function() {
                    console.log('Video.js MP4: Load start');
                });
                
                adminVideoPlayer.on('loadedmetadata', function() {
                    console.log('Video.js MP4: Metadata loaded');
                });
                
                adminVideoPlayer.on('canplay', function() {
                    console.log('Video.js MP4: Can play');
                });
                
                adminVideoPlayer.on('error', function() {
                    const error = adminVideoPlayer.error();
                    console.error('❌ Video.js MP4 error:', error);
                    if (error) {
                        console.error('Error code:', error.code);
                        console.error('Error message:', error.message);
                    }
                });
            });
        } catch (error) {
            console.error('Failed to initialize Video.js MP4:', error);
        }
    }
    
    // Handle logout
    function handleLogout() {
        if (confirm('Bạn có chắc muốn đăng xuất?')) {
            window.location.href = window.CONTEXT_PATH + '/logout';
        }
    }
    
    // Like/Dislike functions
    function toggleLike() {
        const btn = event.target.closest('.video-action-btn');
        btn.classList.toggle('active');
        // TODO: Implement like API call
        console.log('Like toggled');
    }
    
    function toggleDislike() {
        const btn = event.target.closest('.video-action-btn');
        btn.classList.toggle('active');
        // TODO: Implement dislike API call
        console.log('Dislike toggled');
    }
    
    // Cleanup player on page unload
    window.addEventListener('beforeunload', function() {
        if (adminVideoPlayer) {
            adminVideoPlayer.dispose();
            adminVideoPlayer = null;
        }
    });
</script>

<%!
    private double calculateRating(Video video) {
        int likes = video.getLikes() > 0 ? video.getLikes() : 0;
        int dislikes = video.getDislikes() > 0 ? video.getDislikes() : 0;
        int total = likes + dislikes;
        
        if (total == 0) {
            return 4.0 + (Math.random() * 1.0);
        }
        
        double likeRatio = (double) likes / total;
        return 3.0 + (likeRatio * 2.0);
    }

    private String formatViews(int views) {
        if (views < 1000) return String.valueOf(views);
        if (views < 1000000) return String.format("%.1fK", views / 1000.0);
        return String.format("%.1fM", views / 1000000.0);
    }

    private String getTimeAgo(java.sql.Timestamp timestamp) {
        if (timestamp == null) return "";
        long diff = System.currentTimeMillis() - timestamp.getTime();
        long diffMins = diff / 60000;
        long diffHours = diff / 3600000;
        long diffDays = diff / 86400000;
        long diffWeeks = diffDays / 7;
        long diffMonths = diffDays / 30;
        long diffYears = diffDays / 365;

        if (diffMins < 1) return "vừa xong";
        if (diffMins < 60) return diffMins + " phút trước";
        if (diffHours < 24) return diffHours + " giờ trước";
        if (diffDays < 7) return diffDays + " ngày trước";
        if (diffWeeks < 4) return diffWeeks + " tuần trước";
        if (diffMonths < 12) return diffMonths + " tháng trước";
        return diffYears + " năm trước";
    }
%>

</body>
</html>

