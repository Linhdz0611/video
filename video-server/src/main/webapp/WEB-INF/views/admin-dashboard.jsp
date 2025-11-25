<!-- ============================================ -->
<!-- admin-dashboard.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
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
            color: #667eea;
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
            border: 2px solid #667eea;
            border-radius: 8px;
            text-align: center;
            text-decoration: none;
            color: #667eea;
            font-weight: bold;
            transition: all 0.3s;
            display: block;
        }

        .quick-link-btn:hover {
            background: #667eea;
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
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
    <div class="dashboard-header">
        <h1>Admin Dashboard</h1>
        <p style="color: #666; font-size: 14px;">System Overview</p>
    </div>

    <!-- Main Stats -->
    <div class="stats-grid">
        <div class="stat-card">
            <h3>Total Videos</h3>
            <p class="value">${totalVideos}</p>
            <p class="subtitle">All videos in system</p>
        </div>

        <div class="stat-card">
            <h3>Active Jobs</h3>
            <p class="value">${processingJobs}</p>
            <p class="subtitle">Currently processing</p>
        </div>

        <div class="stat-card">
            <h3>Online Workers</h3>
            <p class="value">${onlineWorkers}/${totalWorkers}</p>
            <p class="subtitle">Active workers</p>
        </div>

        <div class="stat-card">
            <h3>Completed</h3>
            <p class="value">${completedVideos}</p>
            <p class="subtitle">Videos processed</p>
        </div>
    </div>

    <!-- Quick Links -->
    <div class="quick-links">
        <a href="${pageContext.request.contextPath}/videos" class="quick-link-btn">
            📹 All Videos
        </a>
        <a href="${pageContext.request.contextPath}/workers" class="quick-link-btn">
            👷 Workers
        </a>
        <a href="${pageContext.request.contextPath}/dashboard" class="quick-link-btn">
            📊 Full Dashboard
        </a>
    </div>

    <!-- Detailed Status -->
    <div class="status-summary">
        <h2>Detailed Status</h2>
        
        <h3 style="margin-top: 20px; color: #666;">Video Processing Status</h3>
        <div class="summary-grid">
            <div class="summary-item completed">
                <label>Completed</label>
                <div class="count">${completedVideos}</div>
            </div>
            <div class="summary-item pending">
                <label>Pending</label>
                <div class="count">${pendingVideos}</div>
            </div>
            <div class="summary-item processing">
                <label>Processing</label>
                <div class="count">${processingVideos}</div>
            </div>
            <div class="summary-item failed">
                <label>Failed</label>
                <div class="count">${failedVideos}</div>
            </div>
        </div>

        <h3 style="margin-top: 20px; color: #666;">Job Statistics</h3>
        <div class="summary-grid">
            <div class="summary-item completed">
                <label>Total Jobs</label>
                <div class="count">${totalJobs}</div>
            </div>
            <div class="summary-item processing">
                <label>Processing</label>
                <div class="count">${processingJobs}</div>
            </div>
            <div class="summary-item completed">
                <label>Completed</label>
                <div class="count">${completedJobs}</div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="../includes/footer.jsp" />
</body>
</html>
