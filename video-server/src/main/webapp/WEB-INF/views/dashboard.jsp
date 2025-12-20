<!-- ============================================ -->
<!-- dashboard.jsp - System Dashboard with Modern Theme -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.WorkerNode" %>
<!DOCTYPE html>
<html>
<head>
  <title>System Dashboard</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
  <style>
    /* Dashboard Specific Styles */
    body {
      background: #ffffff;
      min-height: 100vh;
    }

    .dashboard-container {
      max-width: 1400px;
      margin: 0 auto;
      padding: var(--spacing-2xl) var(--spacing-lg);
    }

    .dashboard-header {
      margin-bottom: var(--spacing-2xl);
      display: flex;
      justify-content: space-between;
      align-items: center;
      flex-wrap: wrap;
      gap: var(--spacing-lg);
    }

    .dashboard-title {
      font-size: var(--font-size-3xl);
      background: var(--gradient-primary);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
      margin-bottom: var(--spacing-xs);
    }

    .dashboard-subtitle {
      color: var(--text-secondary);
      font-size: var(--font-size-base);
    }

    .dashboard-actions {
      display: flex;
      gap: var(--spacing-md);
      flex-wrap: wrap;
    }

    /* Stats Grid */
    .stats-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
      gap: var(--spacing-lg);
      margin-bottom: var(--spacing-2xl);
    }

    .stat-card {
      background: var(--bg-primary);
      border-radius: var(--radius-xl);
      padding: var(--spacing-xl);
      box-shadow: var(--shadow-md);
      transition: all var(--transition-base);
      border-top: 4px solid var(--primary-color);
      position: relative;
      overflow: hidden;
    }

    .stat-card::before {
      content: '';
      position: absolute;
      top: 0;
      right: 0;
      width: 100px;
      height: 100px;
      background: var(--gradient-primary);
      opacity: 0.05;
      border-radius: 50%;
      transform: translate(30%, -30%);
    }

    .stat-card:hover {
      box-shadow: var(--shadow-xl);
      transform: translateY(-4px);
    }

    .stat-card.success {
      border-top-color: var(--success-color);
    }

    .stat-card.warning {
      border-top-color: var(--warning-color);
    }

    .stat-card.info {
      border-top-color: var(--info-color);
    }

    .stat-label {
      font-size: var(--font-size-sm);
      color: var(--text-muted);
      text-transform: uppercase;
      letter-spacing: 0.5px;
      font-weight: var(--font-weight-semibold);
      margin-bottom: var(--spacing-sm);
    }

    .stat-value {
      font-size: 2.5rem;
      font-weight: var(--font-weight-bold);
      background: var(--gradient-primary);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
      margin: var(--spacing-md) 0;
      line-height: 1;
    }

    .stat-subtitle {
      font-size: var(--font-size-xs);
      color: var(--text-secondary);
      margin-top: var(--spacing-sm);
    }

    /* Filter Bar */
    .filter-bar {
      background: var(--bg-primary);
      padding: var(--spacing-lg);
      border-radius: var(--radius-xl);
      margin-bottom: var(--spacing-xl);
      display: flex;
      gap: var(--spacing-lg);
      align-items: center;
      flex-wrap: wrap;
      box-shadow: var(--shadow-sm);
    }

    .filter-bar label {
      font-size: var(--font-size-sm);
      font-weight: var(--font-weight-semibold);
      color: var(--text-primary);
    }

    /* Table Section */
    .table-section {
      background: var(--bg-primary);
      border-radius: var(--radius-xl);
      padding: var(--spacing-xl);
      box-shadow: var(--shadow-md);
    }

    .section-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: var(--spacing-xl);
      padding-bottom: var(--spacing-lg);
      border-bottom: 2px solid var(--border-light);
    }

    .section-title {
      font-size: var(--font-size-2xl);
      font-weight: var(--font-weight-bold);
      color: var(--text-primary);
    }

    /* Data Table */
    .data-table {
      width: 100%;
      border-collapse: collapse;
      margin-top: var(--spacing-lg);
    }

    .data-table thead {
      background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
    }

    .data-table th {
      padding: var(--spacing-md);
      text-align: left;
      font-size: var(--font-size-sm);
      font-weight: var(--font-weight-semibold);
      color: var(--text-primary);
      text-transform: uppercase;
      letter-spacing: 0.5px;
      border-bottom: 2px solid var(--border-light);
    }

    .data-table td {
      padding: var(--spacing-md);
      font-size: var(--font-size-sm);
      color: var(--text-primary);
      border-bottom: 1px solid var(--border-light);
    }

    .data-table tbody tr {
      transition: background-color var(--transition-fast);
    }

    .data-table tbody tr:hover {
      background-color: var(--bg-secondary);
    }

    /* Status Badges */
    .status-badge {
      display: inline-block;
      padding: var(--spacing-xs) var(--spacing-md);
      font-size: var(--font-size-xs);
      font-weight: var(--font-weight-semibold);
      border-radius: var(--radius-full);
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }

    .status-badge.online {
      background-color: var(--success-light);
      color: var(--success-color);
    }

    .status-badge.busy {
      background-color: var(--warning-light);
      color: var(--warning-color);
    }

    .status-badge.offline {
      background-color: var(--error-light);
      color: var(--error-color);
    }

    /* Refresh Indicator */
    .refresh-indicator {
      position: fixed;
      top: var(--spacing-xl);
      right: var(--spacing-xl);
      background: var(--gradient-primary);
      color: var(--text-light);
      padding: var(--spacing-md) var(--spacing-xl);
      border-radius: var(--radius-lg);
      box-shadow: var(--shadow-xl);
      display: none;
      z-index: var(--z-tooltip);
      font-size: var(--font-size-sm);
      font-weight: var(--font-weight-semibold);
      animation: slideInDown 0.3s ease-out;
    }

    @keyframes slideInDown {
      from {
        opacity: 0;
        transform: translateY(-20px);
      }
      to {
        opacity: 1;
        transform: translateY(0);
      }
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

    .empty-state-title {
      font-size: var(--font-size-xl);
      font-weight: var(--font-weight-semibold);
      color: var(--text-primary);
      margin-bottom: var(--spacing-sm);
    }

    .empty-state-message {
      font-size: var(--font-size-base);
      color: var(--text-secondary);
    }

    /* Responsive */
    @media (max-width: 768px) {
      .dashboard-header {
        flex-direction: column;
        align-items: flex-start;
      }

      .stats-grid {
        grid-template-columns: 1fr;
      }

      .filter-bar {
        flex-direction: column;
        align-items: stretch;
      }

      .data-table {
        font-size: var(--font-size-xs);
      }

      .data-table th,
      .data-table td {
        padding: var(--spacing-sm);
      }
    }
  </style>
  </style>
  <script>
    let autoRefresh = true;
    let refreshInterval;

    function toggleAutoRefresh() {
      autoRefresh = !autoRefresh;
      const btn = document.getElementById('refreshBtn');
      if (autoRefresh) {
        btn.innerHTML = '⏸ Pause Refresh';
        btn.className = 'btn btn-secondary';
        startAutoRefresh();
      } else {
        btn.innerHTML = '▶ Resume Refresh';
        btn.className = 'btn btn-success';
        clearInterval(refreshInterval);
      }
    }

    function startAutoRefresh() {
      refreshInterval = setInterval(function() {
        if (autoRefresh) {
          showRefreshIndicator();
          loadStatistics();
          loadWorkers();
        }
      }, 5000);
    }
    
    function loadWorkers() {
      fetch('${pageContext.request.contextPath}/api/workers')
        .then(response => response.json())
        .then(data => {
          if (data.workers) {
            updateWorkerTable(data.workers);
          }
        })
        .catch(err => console.error('Failed to load workers:', err));
    }
    
    function updateWorkerTable(workers) {
      const tbody = document.querySelector('#workerTable tbody');
      if (!tbody) return;
      
      tbody.innerHTML = workers.map(worker => {
        const secondsSincePing = worker.secondsSincePing || 0;
        const healthStatus = secondsSincePing < 30 ? "🟢 Healthy" :
                           secondsSincePing < 60 ? "🟡 Warning" : "🔴 Offline";
        const statusClass = worker.status.toLowerCase();
        return `
          <tr data-status="${worker.status}" data-name="${worker.workerName}">
            <td><strong>${worker.id}</strong></td>
            <td><strong>${worker.workerName}</strong></td>
            <td>${worker.ipAddress}:${worker.tcpPort}</td>
            <td><span class="status-badge ${statusClass}">${worker.status}</span></td>
            <td>${worker.totalJobsProcessed != null ? worker.totalJobsProcessed : 0}</td>
            <td>${worker.lastPing != null ? new Date(worker.lastPing).toLocaleString() : 'N/A'}</td>
            <td>${healthStatus}</td>
          </tr>
        `;
      }).join('');
    }

    function showRefreshIndicator() {
      const indicator = document.getElementById('refreshIndicator');
      indicator.style.display = 'block';
      setTimeout(() => indicator.style.display = 'none', 1000);
    }

    function loadStatistics() {
      fetch('${pageContext.request.contextPath}/api/statistics?type=overview')
        .then(response => response.json())
        .then(data => {
          if (data.overview) {
            document.getElementById('totalVideos').textContent = data.overview.totalVideos || 0;
            document.getElementById('totalJobs').textContent = data.overview.totalJobs || 0;
            document.getElementById('totalWorkers').textContent = data.overview.totalWorkers || 0;
          }
        })
        .catch(err => console.error('Failed to load statistics:', err));
    }

    function filterWorkers() {
      const statusFilter = document.getElementById('statusFilter').value;
      const searchInput = document.getElementById('searchInput').value.toLowerCase();
      const table = document.getElementById('workerTable');

      if (!table) return;

      const rows = table.querySelectorAll('tbody tr');

      rows.forEach(row => {
        const status = row.getAttribute('data-status');
        const name = row.getAttribute('data-name').toLowerCase();

        let showRow = true;

        if (statusFilter !== 'all' && status !== statusFilter) {
          showRow = false;
        }

        if (searchInput && !name.includes(searchInput)) {
          showRow = false;
        }

        row.style.display = showRow ? '' : 'none';
      });
    }

    window.onload = function() {
      loadStatistics();
      loadWorkers();
      startAutoRefresh();
    };
  </script>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div id="refreshIndicator" class="refresh-indicator">
  🔄 Refreshing data...
</div>

<div class="dashboard-container">
  <div class="dashboard-header">
    <div>
            <h1 class="dashboard-title">Bảng Điều Khiển Hệ Thống</h1>
            <p class="dashboard-subtitle">Quản lý Worker & Giám sát Thời gian Thực</p>
        </div>
        <div class="dashboard-actions">
            <button id="refreshBtn" onclick="toggleAutoRefresh()" class="btn btn-secondary">⏸ Tạm dừng</button>
            <a href="${pageContext.request.contextPath}/home" class="btn btn-outline">🏠 Trang chủ</a>

  <!-- Statistics Cards -->
  <div class="stats-grid">
    <div class="stat-card">
            <div class="stat-label">Tổng số Video</div>
            <div class="stat-value" id="totalVideos">-</div>
            <div class="stat-subtitle">Tất cả video trong hệ thống</div>
        </div>
        <div class="stat-card success">
            <div class="stat-label">Tổng số Job</div>
            <div class="stat-value" id="totalJobs">-</div>
            <div class="stat-subtitle">Nhiệm vụ xử lý hoàn thành</div>
        </div>
        <div class="stat-card warning">
            <div class="stat-label">Worker Hoạt động</div>
            <div class="stat-value" id="totalWorkers">-</div>
            <div class="stat-subtitle">Worker đang trực tuyến</div>
        </div>
        <div class="stat-card info">
            <div class="stat-label">Trạng thái Hệ thống</div>
            <div class="stat-value" style="font-size: 2rem;">🟢</div>
            <div class="stat-subtitle">Tất cả hoạt động bình thường</div>

  <!-- Filter Bar -->
  <div class="filter-bar">
        <label for="statusFilter">Lọc theo trạng thái:</label>
        <select id="statusFilter" class="form-select" onchange="filterWorkers()" style="width: auto;">
            <option value="all">Tất cả Worker</option>
            <option value="ONLINE">Trực tuyến</option>
            <option value="BUSY">Bận</option>
            <option value="OFFLINE">Ngoại tuyến</option>
        </select>
        <label for="searchInput">Tìm kiếm:</label>
        <input type="text" id="searchInput" class="form-input" placeholder="Tên worker..." onkeyup="filterWorkers()" style="width: auto; min-width: 250px;">

  <div class="table-section">
    <div class="section-header">
            <h2 class="section-title">Các Worker Node</h2>
        </div>

  <%
    List<WorkerNode> workers = (List<WorkerNode>) request.getAttribute("workers");

    if (workers == null || workers.isEmpty()) {
  %>
    <div class="empty-state">
        <div class="empty-state-icon">⚙️</div>
        <div class="empty-state-title">Chưa có Worker đăng ký</div>
        <div class="empty-state-message">Khởi động một worker để bắt đầu xử lý video.</div>
    </div>
    <%
    } else {
    %>
    <table class="data-table" id="workerTable">
      <thead>
      <tr>
        <th>ID</th>
        <th>Tên Worker</th>
        <th>Địa chỉ</th>
        <th>Trạng thái</th>
        <th>Job đã xử lý</th>
        <th>Ping cuối</th>
        <th>Sức khỏe</th>
      </tr>
      </thead>
      <tbody>
      <% for (WorkerNode worker : workers) {
         long secondsSincePing = 0;
         if (worker.getLastPing() != null) {
           secondsSincePing = (System.currentTimeMillis() - worker.getLastPing().getTime()) / 1000;
         }
         String healthStatus = secondsSincePing < 30 ? "🟢 Healthy" :
                              secondsSincePing < 60 ? "🟡 Warning" : "🔴 Offline";
         String statusClass = worker.getStatus().toLowerCase();
      %>
      <tr data-status="<%= worker.getStatus() %>" data-name="<%= worker.getWorkerName() %>">
        <td><strong><%= worker.getId() %></strong></td>
        <td><strong><%= worker.getWorkerName() %></strong></td>
        <td><%= worker.getIpAddress() %>:<%= worker.getTcpPort() %></td>
        <td>
          <span class="status-badge <%= statusClass %>">
            <%= worker.getStatus() %>
          </span>
        </td>
        <td><%= worker.getTotalJobsProcessed() %></td>
        <td><%= worker.getLastPing() != null ? worker.getLastPing().toString() : "N/A" %></td>
        <td><%= healthStatus %></td>
      </tr>
      <% } %>
      </tbody>
    </table>
    <%
      }
    %>
  </div>
</div>

</body>
</html>