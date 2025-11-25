<!-- ============================================ -->
<!-- dashboard.jsp (Admin only) - Enhanced with Statistics -->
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
    .stats-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
      gap: 20px;
      margin-bottom: 30px;
    }
    .stat-card {
      background: white;
      padding: 20px;
      border-radius: 8px;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
      text-align: center;
    }
    .stat-value {
      font-size: 36px;
      font-weight: bold;
      color: #1976d2;
      margin: 10px 0;
    }
    .stat-label {
      color: #666;
      font-size: 14px;
      text-transform: uppercase;
    }
    .filter-bar {
      background: white;
      padding: 15px;
      border-radius: 8px;
      margin-bottom: 20px;
      display: flex;
      gap: 10px;
      align-items: center;
    }
    .filter-bar select, .filter-bar input {
      padding: 8px;
      border: 1px solid #ddd;
      border-radius: 4px;
    }
    .refresh-indicator {
      position: fixed;
      top: 20px;
      right: 20px;
      background: #4caf50;
      color: white;
      padding: 10px 20px;
      border-radius: 4px;
      display: none;
    }
  </style>
  <script>
    let autoRefresh = true;
    let refreshInterval;

    function toggleAutoRefresh() {
      autoRefresh = !autoRefresh;
      const btn = document.getElementById('refreshBtn');
      if (autoRefresh) {
        btn.textContent = '⏸ Pause Refresh';
        startAutoRefresh();
      } else {
        btn.textContent = '▶ Resume Refresh';
        clearInterval(refreshInterval);
      }
    }

    function startAutoRefresh() {
      refreshInterval = setInterval(function() {
        if (autoRefresh) {
          showRefreshIndicator();
          loadStatistics();
          setTimeout(() => location.reload(), 500);
        }
      }, 10000); // Refresh every 10 seconds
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

    window.onload = function() {
      startAutoRefresh();
      loadStatistics();
    };
  </script>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div id="refreshIndicator" class="refresh-indicator">
  🔄 Refreshing...
</div>

<div class="container">
  <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
    <h1>System Dashboard</h1>
    <button id="refreshBtn" onclick="toggleAutoRefresh()" class="btn">⏸ Pause Refresh</button>
  </div>

  <!-- Statistics Cards -->
  <div class="stats-grid">
    <div class="stat-card">
      <div class="stat-label">Total Videos</div>
      <div class="stat-value" id="totalVideos">-</div>
    </div>
    <div class="stat-card">
      <div class="stat-label">Total Jobs</div>
      <div class="stat-value" id="totalJobs">-</div>
    </div>
    <div class="stat-card">
      <div class="stat-label">Active Workers</div>
      <div class="stat-value" id="totalWorkers">-</div>
    </div>
    <div class="stat-card">
      <div class="stat-label">System Status</div>
      <div class="stat-value" style="font-size: 24px; color: #4caf50;">🟢 Online</div>
    </div>
  </div>

  <!-- Filter Bar -->
  <div class="filter-bar">
    <label>Filter by Status:</label>
    <select id="statusFilter" onchange="filterWorkers()">
      <option value="all">All Workers</option>
      <option value="ONLINE">Online</option>
      <option value="BUSY">Busy</option>
      <option value="OFFLINE">Offline</option>
    </select>
    <label style="margin-left: 20px;">Search:</label>
    <input type="text" id="searchInput" placeholder="Worker name..." onkeyup="filterWorkers()">
  </div>

  <h2>Worker Nodes</h2>

  <%
    List<WorkerNode> workers = (List<WorkerNode>) request.getAttribute("workers");

    if (workers == null || workers.isEmpty()) {
  %>
  <div class="alert alert-warning">
    No workers registered. Start a worker to see it here.
  </div>
  <%
  } else {
  %>
  <table class="table" id="workerTable">
    <thead>
    <tr>
      <th>ID</th>
      <th>Name</th>
      <th>IP Address</th>
      <th>Status</th>
      <th>Jobs Processed</th>
      <th>Last Ping</th>
      <th>Health</th>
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
    %>
    <tr data-status="<%= worker.getStatus() %>" data-name="<%= worker.getWorkerName() %>">
      <td><%= worker.getId() %></td>
      <td><strong><%= worker.getWorkerName() %></strong></td>
      <td><%= worker.getIpAddress() %>:<%= worker.getTcpPort() %></td>
      <td>
        <span class="status-badge status-<%= worker.getStatus().toLowerCase() %>">
          <%= worker.getStatus() %>
        </span>
      </td>
      <td><%= worker.getTotalJobsProcessed() %></td>
      <td><%= worker.getLastPing() %></td>
      <td><%= healthStatus %></td>
    </tr>
    <% } %>
    </tbody>
  </table>
  <%
    }
  %>
</div>

<script>
  function filterWorkers() {
    const statusFilter = document.getElementById('statusFilter').value;
    const searchInput = document.getElementById('searchInput').value.toLowerCase();
    const table = document.getElementById('workerTable');

    if (!table) return;

    const rows = table.getElementsByTagName('tr');

    for (let i = 1; i < rows.length; i++) {
      const row = rows[i];
      const status = row.getAttribute('data-status');
      const name = row.getAttribute('data-name').toLowerCase();

      let showRow = true;

      // Filter by status
      if (statusFilter !== 'all' && status !== statusFilter) {
        showRow = false;
      }

      // Filter by search
      if (searchInput && !name.includes(searchInput)) {
        showRow = false;
      }

      row.style.display = showRow ? '' : 'none';
    }
  }
</script>

</body>
</html>