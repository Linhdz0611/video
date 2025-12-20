<!-- ============================================ -->
<!-- task-list.jsp - Task/Job List Page with Modern Theme -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.Job" %>
<%@ page import="com.video.model.Video" %>
<%@ page import="com.video.bo.VideoBO" %>
<!DOCTYPE html>
<html>
<head>
    <title>Task List - Video Processing Jobs</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        body {
            background: #ffffff;
            min-height: 100vh;
        }

        .task-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: var(--spacing-2xl) var(--spacing-lg);
        }
        
        .task-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: var(--spacing-2xl);
            flex-wrap: wrap;
            gap: var(--spacing-lg);
        }

        .task-title {
            font-size: var(--font-size-3xl);
            background: var(--gradient-primary);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .filter-bar {
            display: flex;
            gap: var(--spacing-lg);
            margin-bottom: var(--spacing-xl);
            padding: var(--spacing-lg);
            background: var(--bg-primary);
            border-radius: var(--radius-xl);
            box-shadow: var(--shadow-sm);
            flex-wrap: wrap;
            align-items: center;
        }
        
        .filter-bar label {
            font-size: var(--font-size-sm);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: var(--spacing-lg);
            margin-bottom: var(--spacing-2xl);
        }
        
        .stat-card {
            background: var(--bg-primary);
            padding: var(--spacing-xl);
            border-radius: var(--radius-xl);
            box-shadow: var(--shadow-md);
            text-align: center;
            border-top: 4px solid var(--primary-color);
            transition: all var(--transition-base);
        }

        .stat-card:hover {
            box-shadow: var(--shadow-xl);
            transform: translateY(-4px);
        }

        .stat-card.pending {
            border-top-color: var(--info-color);
        }

        .stat-card.running {
            border-top-color: var(--warning-color);
        }

        .stat-card.done {
            border-top-color: var(--success-color);
        }

        .stat-card.failed {
            border-top-color: var(--error-color);
        }
        
        .stat-card h3 {
            color: var(--text-secondary);
            font-size: var(--font-size-sm);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin: 0 0 var(--spacing-sm) 0;
            font-weight: var(--font-weight-semibold);
        }
        
        .stat-card .value {
            font-size: 2.5rem;
            font-weight: var(--font-weight-bold);
            background: var(--gradient-primary);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin: var(--spacing-md) 0;
            line-height: 1;
        }
        
        .task-table-wrapper {
            background: var(--bg-primary);
            border-radius: var(--radius-xl);
            overflow: hidden;
            box-shadow: var(--shadow-md);
        }
        
        .task-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .task-table thead {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
        }

        .task-table th {
            padding: var(--spacing-md);
            text-align: left;
            font-size: var(--font-size-sm);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--border-light);
        }
        
        .task-table td {
            padding: var(--spacing-md);
            font-size: var(--font-size-sm);
            color: var(--text-primary);
            border-bottom: 1px solid var(--border-light);
        }
        
        .task-table tbody tr {
            transition: background-color var(--transition-fast);
        }

        .task-table tbody tr:hover {
            background-color: var(--bg-secondary);
        }
        
        .progress-bar {
            width: 100%;
            height: 8px;
            background: var(--bg-tertiary);
            border-radius: var(--radius-full);
            overflow: hidden;
            margin-top: var(--spacing-xs);
        }
        
        .progress-fill {
            height: 100%;
            background: var(--gradient-primary);
            transition: width var(--transition-slow);
            border-radius: var(--radius-full);
        }
        
        .action-buttons {
            display: flex;
            gap: var(--spacing-sm);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: var(--spacing-3xl) var(--spacing-lg);
            color: var(--text-secondary);
        }
        
        .empty-state-icon {
            font-size: 4rem;
            margin-bottom: var(--spacing-lg);
            opacity: 0.5;
        }

        .empty-state h2 {
            font-size: var(--font-size-xl);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
            margin-bottom: var(--spacing-sm);
        }

        .empty-state p {
            font-size: var(--font-size-base);
            color: var(--text-secondary);
        }

        /* Responsive */
        @media (max-width: 768px) {
            .task-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .filter-bar {
                flex-direction: column;
                align-items: stretch;
            }

            .task-table-wrapper {
                overflow-x: auto;
            }
        }
    </style>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="task-container">
    <div class="task-header">
        <div>
            <h1 class="task-title">📋 Danh Sách Nhiệm Vụ</h1>
            <p style="color: var(--text-secondary); margin: var(--spacing-xs) 0 0 0;">Giám sát và quản lý tất cả nhiệm vụ xử lý video</p>
        </div>
        <div>
            <a href="${pageContext.request.contextPath}/videos" class="btn btn-secondary">← Quay lại</a>
        </div>
    </div>

    <!-- Statistics Cards -->
    <div class="stats-grid">
        <div class="stat-card">
            <h3>Tổng số Job</h3>
            <div class="value">${totalJobs}</div>
        </div>
        <div class="stat-card pending">
            <h3>Chờ xử lý</h3>
            <div class="value">${pendingJobs}</div>
        </div>
        <div class="stat-card running">
            <h3>Đang chạy</h3>
            <div class="value">${runningJobs}</div>
        </div>
        <div class="stat-card done">
            <h3>Hoàn thành</h3>
            <div class="value">${doneJobs}</div>
        </div>
        <div class="stat-card failed">
            <h3>Thất bại</h3>
            <div class="value">${failedJobs}</div>
        </div>
    </div>

    <!-- Filter Bar -->
    <div class="filter-bar">
        <label for="statusFilter">Lọc theo trạng thái:</label>
        <select id="statusFilter" class="form-select" onchange="filterTasks()" style="width: auto; min-width: 150px;">
            <option value="all" <%= "all".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>Tất cả</option>
            <option value="PENDING" <%= "PENDING".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>Chờ xử lý</option>
            <option value="RUNNING" <%= "RUNNING".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>Đang chạy</option>
            <option value="DONE" <%= "DONE".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>Hoàn thành</option>
            <option value="FAILED" <%= "FAILED".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>Thất bại</option>
        </select>
        <button onclick="refreshTasks()" class="btn btn-primary">🔄 Làm mới</button>
        <button onclick="startAutoRefresh()" id="autoRefreshBtn" class="btn btn-secondary">▶️ Tự động làm mới</button>
    </div>

    <!-- Task Table -->
    <% 
    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
    VideoBO videoBO = new VideoBO();
    boolean isAdmin = (Boolean) (request.getAttribute("isAdmin") != null ? request.getAttribute("isAdmin") : false);
    
    if (jobs == null || jobs.isEmpty()) {
    %>
    <div class="empty-state">
        <div class="empty-state-icon">📭</div>
        <h2>Không tìm thấy nhiệm vụ</h2>
        <p>Không có job nào phù hợp với bộ lọc đã chọn.</p>
    </div>
    <% } else { %>
    <div class="task-table-wrapper">
        <table class="task-table">
            <thead>
                <tr>
                    <th>Job ID</th>
                    <th>Video</th>
                    <th>Status</th>
                    <th>Progress</th>
                    <th>Worker</th>
                    <th>Created At</th>
                    <th>Started At</th>
                    <th>Completed At</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% for (Job job : jobs) { 
                    Video video = videoBO.getVideo(job.getVideoId());
                    String videoTitle = video != null ? (video.getTitle() != null ? video.getTitle() : video.getOriginalFilename()) : "Unknown";
                %>
                <tr data-job-id="<%= job.getId() %>" data-status="<%= job.getStatus() %>">
                    <td><strong>#<%= job.getId() %></strong></td>
                    <td>
                        <div>
                            <strong><%= videoTitle %></strong><br>
                            <small style="color: var(--text-muted);">Video ID: <%= job.getVideoId() %></small>
                        </div>
                    </td>
                    <td>
                        <%
                            String statusClass = "";
                            if ("PENDING".equals(job.getStatus())) statusClass = "badge-info";
                            else if ("RUNNING".equals(job.getStatus())) statusClass = "badge-warning";
                            else if ("DONE".equals(job.getStatus())) statusClass = "badge-success";
                            else if ("FAILED".equals(job.getStatus())) statusClass = "badge-error";
                        %>
                        <span class="badge <%= statusClass %>">
                            <%= job.getStatus() %>
                        </span>
                        <% if (job.getRetryCount() > 0) { %>
                        <br><small style="color: var(--text-muted); font-size: var(--font-size-xs);">Retries: <%= job.getRetryCount() %></small>
                        <% } %>
                    </td>
                    <td>
                        <%
                            String progressWidth = getProgressWidth(job.getStatus());
                            String progressText = getProgressText(job.getStatus());
                        %>
                        <div class="progress-bar">
                            <div class="progress-fill" id="progress-<%= job.getId() %>" data-width="<%= progressWidth %>"></div>
                        </div>
                        <small style="color: var(--text-secondary); font-size: var(--font-size-xs);"><%= progressText %></small>
                    </td>
                    <td>
                        <% if (job.getWorkerId() > 0) { %>
                        <strong>Worker #<%= job.getWorkerId() %></strong>
                        <% } else { %>
                        <span style="color: var(--text-muted);">Server</span>
                        <% } %>
                    </td>
                    <td>
                        <small><%= job.getCreatedAt() != null ? job.getCreatedAt().toString().substring(0, 19) : "N/A" %></small>
                    </td>
                    <td>
                        <small><%= job.getStartedAt() != null ? job.getStartedAt().toString().substring(0, 19) : "-" %></small>
                    </td>
                    <td>
                        <small><%= job.getCompletedAt() != null ? job.getCompletedAt().toString().substring(0, 19) : "-" %></small>
                    </td>
                    <td>
                        <div class="action-buttons">
                            <% if (video != null) { %>
                            <a href="${pageContext.request.contextPath}/watch?id=<%= job.getVideoId() %>&quality=480p" 
                               class="btn btn-primary btn-sm" target="_blank">👁️ View</a>
                            <% } %>
                            <% if ("FAILED".equals(job.getStatus()) && isAdmin) { %>
                            <button class="btn btn-warning btn-sm btn-retry-job" 
                                    data-job-id="<%= job.getId() %>">🔄 Retry</button>
                            <% } %>
                        </div>
                        <% if (job.getErrorMessage() != null && !job.getErrorMessage().isEmpty()) { %>
                        <div style="margin-top: var(--spacing-xs);">
                            <small style="color: var(--error-color); font-size: var(--font-size-xs);" title="<%= job.getErrorMessage() %>">
                                ⚠️ <%= job.getErrorMessage().length() > 50 ? 
                                    job.getErrorMessage().substring(0, 50) + "..." : job.getErrorMessage() %>
                            </small>
                        </div>
                        <% } %>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
        <% } %>
    </div>
</div>

<script>
    let autoRefreshInterval = null;
    
    // Event delegation for retry job button
    document.addEventListener('DOMContentLoaded', function() {
        // Set progress bar widths from data attributes (avoids JSP expression in style attribute)
        document.querySelectorAll('.progress-fill[data-width]').forEach(function(bar) {
            const width = bar.getAttribute('data-width');
            if (width) {
                bar.style.width = width + '%';
            }
        });
        
        document.addEventListener('click', function(e) {
            const retryBtn = e.target.closest('.btn-retry-job');
            if (retryBtn) {
                const jobId = retryBtn.getAttribute('data-job-id');
                if (jobId) {
                    retryJob(parseInt(jobId));
                }
            }
        });
    });
    
    function filterTasks() {
        const status = document.getElementById('statusFilter').value;
        window.location.href = '${pageContext.request.contextPath}/tasks?status=' + status;
    }
    
    function refreshTasks() {
        window.location.reload();
    }
    
    function startAutoRefresh() {
        const btn = document.getElementById('autoRefreshBtn');
        if (autoRefreshInterval) {
            clearInterval(autoRefreshInterval);
            autoRefreshInterval = null;
            btn.textContent = '▶️ Auto Refresh';
            btn.classList.remove('active');
        } else {
            autoRefreshInterval = setInterval(refreshTasks, 5000);
            btn.textContent = '⏸️ Stop Auto Refresh';
            btn.classList.add('active');
        }
    }
    
    function retryJob(jobId) {
        if (!confirm('Are you sure you want to retry this failed job?')) {
            return;
        }
        
        fetch('${pageContext.request.contextPath}/api/job-retry?jobId=' + jobId, {
            method: 'POST'
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('Job retried successfully!');
                refreshTasks();
            } else {
                alert('Failed to retry job: ' + (data.error || 'Unknown error'));
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Failed to retry job');
        });
    }
    
    // Auto-refresh progress for running jobs
    function updateProgresses() {
        document.querySelectorAll('tr[data-status="RUNNING"]').forEach(row => {
            const jobId = row.getAttribute('data-job-id');
            fetch('${pageContext.request.contextPath}/api/job-progress?jobId=' + jobId)
                .then(response => response.json())
                .then(data => {
                    if (data.progress !== undefined) {
                        const progressBar = document.getElementById('progress-' + jobId);
                        if (progressBar) {
                            progressBar.style.width = data.progress + '%';
                        }
                    }
                })
                .catch(err => console.log('Failed to update progress for job ' + jobId));
        });
    }
    
    // Update progress every 3 seconds for running jobs
    setInterval(updateProgresses, 3000);
</script>

<%!
    private String getProgressWidth(String status) {
        switch (status) {
            case "PENDING": return "0";
            case "RUNNING": return "50";
            case "DONE": return "100";
            case "FAILED": return "0";
            default: return "0";
        }
    }
    
    private String getProgressText(String status) {
        switch (status) {
            case "PENDING": return "Waiting to start";
            case "RUNNING": return "Processing...";
            case "DONE": return "Completed";
            case "FAILED": return "Failed";
            default: return "Unknown";
        }
    }
%>
</body>
</html>

