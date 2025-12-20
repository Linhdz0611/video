<!-- ============================================ -->
<!-- admin-dashboard.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/movie-style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/video-player-modal.css">
    <!-- Video.js CSS -->
    <link href="https://vjs.zencdn.net/8.3.0/video-js.css" rel="stylesheet"/>
    <style>
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin: 30px 0;
        }

        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }

        .stat-card h3 {
            color: #666;
            font-size: 13px;
            text-transform: uppercase;
            margin: 0 0 15px 0;
            letter-spacing: 0.5px;
        }

        .stat-card .value {
            font-size: 40px;
            font-weight: bold;
            color: #4A90E2;
            margin: 0;
        }

        .stat-card .subtitle {
            color: #999;
            font-size: 12px;
            margin-top: 8px;
        }

        .quick-links {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
            margin-top: 30px;
        }

        .quick-link-btn {
            padding: 15px;
            background: white;
            border: 2px solid #4A90E2;
            border-radius: 8px;
            text-align: center;
            text-decoration: none;
            color: #4A90E2;
            font-weight: bold;
            transition: all 0.3s;
            display: block;
        }

        .quick-link-btn:hover {
            background: #4A90E2;
            color: white;
        }

        .dashboard-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .status-summary {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-top: 30px;
        }

        .status-summary h2 {
            margin-top: 0;
            color: #333;
        }

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
            margin-top: 15px;
        }

        .summary-item {
            padding: 15px;
            background: #f5f5f5;
            border-radius: 5px;
            border-left: 4px solid #667eea;
        }

        .summary-item.pending {
            border-left-color: #ffc107;
        }

        .summary-item.processing {
            border-left-color: #0275d8;
        }

        .summary-item.completed {
            border-left-color: #28a745;
        }

        .summary-item.failed {
            border-left-color: #dc3545;
        }

        .summary-item label {
            display: block;
            font-size: 12px;
            color: #666;
            text-transform: uppercase;
            margin-bottom: 5px;
        }

        .summary-item .count {
            font-size: 24px;
            font-weight: bold;
            color: #333;
        }
    </style>
</head>
<body class="admin-dashboard">
<jsp:include page="../includes/header.jsp" />

<div class="admin-container">
    <div class="admin-header">
        <div>
            <h1>Admin Dashboard</h1>
            <p style="color: var(--admin-text-secondary); font-size: 14px; margin: 4px 0 0 0;">System Overview & Management</p>
        </div>
        <div class="admin-header-actions">
            <a href="${pageContext.request.contextPath}/tasks" class="admin-btn admin-btn-primary">📋 Tasks</a>
            <a href="${pageContext.request.contextPath}/workers" class="admin-btn admin-btn-secondary">⚙️ Workers</a>
            <a href="${pageContext.request.contextPath}/home" class="admin-btn admin-btn-secondary">🏠 Home</a>
        </div>
    </div>

    <!-- Main Stats -->
    <div class="admin-stats-grid">
        <div class="admin-stat-card">
            <div class="admin-stat-label">Total Videos</div>
            <div class="admin-stat-value">${totalVideos}</div>
            <div class="admin-stat-subtitle">All videos in system</div>
        </div>

        <div class="admin-stat-card green">
            <div class="admin-stat-label">Active Jobs</div>
            <div class="admin-stat-value">${processingJobs}</div>
            <div class="admin-stat-subtitle">Currently processing</div>
        </div>

        <div class="admin-stat-card yellow">
            <div class="admin-stat-label">Online Workers</div>
            <div class="admin-stat-value">${onlineWorkers}/${totalWorkers}</div>
            <div class="admin-stat-subtitle">Active workers</div>
        </div>

        <div class="admin-stat-card green">
            <div class="admin-stat-label">Completed</div>
            <div class="admin-stat-value">${completedVideos}</div>
            <div class="admin-stat-subtitle">Videos processed</div>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="admin-quick-actions">
        <a href="${pageContext.request.contextPath}/tasks" class="admin-quick-btn">
            <span class="icon">📋</span>
            <span>Task List</span>
        </a>
        <a href="${pageContext.request.contextPath}/videos" class="admin-quick-btn">
            <span class="icon">📹</span>
            <span>All Videos</span>
        </a>
        <a href="${pageContext.request.contextPath}/workers" class="admin-quick-btn">
            <span class="icon">👷</span>
            <span>Workers</span>
        </a>
        <a href="${pageContext.request.contextPath}/users" class="admin-quick-btn">
            <span class="icon">👥</span>
            <span>Users</span>
        </a>
        <a href="${pageContext.request.contextPath}/dashboard" class="admin-quick-btn">
            <span class="icon">📊</span>
            <span>Full Dashboard</span>
        </a>
        <a href="${pageContext.request.contextPath}/upload" class="admin-quick-btn">
            <span class="icon">📤</span>
            <span>Upload Video</span>
        </a>
    </div>

    <!-- Detailed Status -->
    <div class="admin-section">
        <div class="admin-section-header">
            <h2 class="admin-section-title">Video Processing Status</h2>
        </div>
        <div class="admin-summary-grid">
            <div class="admin-summary-item green">
                <div class="admin-summary-label">Completed</div>
                <div class="admin-summary-count">${completedVideos}</div>
            </div>
            <div class="admin-summary-item yellow">
                <div class="admin-summary-label">Pending</div>
                <div class="admin-summary-count">${pendingVideos}</div>
            </div>
            <div class="admin-summary-item">
                <div class="admin-summary-label">Processing</div>
                <div class="admin-summary-count">${processingVideos}</div>
            </div>
            <div class="admin-summary-item red">
                <div class="admin-summary-label">Failed</div>
                <div class="admin-summary-count">${failedVideos}</div>
            </div>
        </div>
    </div>

    <!-- Job Statistics -->
    <div class="admin-section">
        <div class="admin-section-header">
            <h2 class="admin-section-title">Job Statistics</h2>
        </div>
        <div class="admin-summary-grid">
            <div class="admin-summary-item">
                <div class="admin-summary-label">Total Jobs</div>
                <div class="admin-summary-count">${totalJobs}</div>
            </div>
            <div class="admin-summary-item">
                <div class="admin-summary-label">Processing</div>
                <div class="admin-summary-count">${processingJobs}</div>
            </div>
            <div class="admin-summary-item green">
                <div class="admin-summary-label">Completed</div>
                <div class="admin-summary-count">${completedJobs}</div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="../includes/footer.jsp" />

<!-- Set global context path -->
<script>
    window.CONTEXT_PATH = '${pageContext.request.contextPath}';
</script>
<!-- Video.js Scripts -->
<script src="https://vjs.zencdn.net/8.3.0/video.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/hls.js@latest"></script>
<script src="https://cdn.jsdelivr.net/npm/videojs-hls-quality-selector@1.0.0/dist/videojs-hls-quality-selector.min.js"></script>
<!-- Video Player Modal -->
<script src="${pageContext.request.contextPath}/js/video-player-modal.js"></script>

</body>
</html>
