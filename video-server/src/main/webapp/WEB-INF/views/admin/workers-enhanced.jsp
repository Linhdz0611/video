<!DOCTYPE html>
<html>
<head>
    <title>Worker Management</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f0f2f5;
            padding: 20px;
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 25px 30px;
            border-radius: 8px 8px 0 0;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        .header h1 {
            font-size: 28px;
            margin-bottom: 5px;
        }
        .header p {
            opacity: 0.9;
            font-size: 14px;
        }
        .container {
            max-width: 1600px;
            margin: 0 auto;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .controls {
            padding: 20px 30px;
            background: #fff;
            border-bottom: 1px solid #e0e0e0;
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
            align-items: center;
        }
        .search-box {
            flex: 1;
            min-width: 250px;
        }
        .search-box input {
            width: 100%;
            padding: 10px 15px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
        }
        .filter-group {
            display: flex;
            gap: 10px;
        }
        .filter-btn {
            padding: 10px 20px;
            border: 1px solid #ddd;
            background: white;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            transition: all 0.3s;
        }
        .filter-btn:hover {
            background: #f5f5f5;
        }
        .filter-btn.active {
            background: #667eea;
            color: white;
            border-color: #667eea;
        }
        .stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            padding: 20px 30px;
            background: #f9fafb;
            border-bottom: 1px solid #e0e0e0;
        }
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            border-left: 4px solid #667eea;
        }
        .stat-card h3 {
            font-size: 14px;
            color: #666;
            margin-bottom: 8px;
        }
        .stat-card .value {
            font-size: 32px;
            font-weight: bold;
            color: #333;
        }
        .table-container {
            padding: 30px;
            overflow-x: auto;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 15px;
            text-align: left;
            border-bottom: 1px solid #e0e0e0;
        }
        th {
            background: #f9fafb;
            color: #333;
            font-weight: 600;
            font-size: 13px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        tbody tr {
            transition: background 0.2s;
            cursor: pointer;
        }
        tbody tr:hover {
            background: #f9fafb;
        }
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
        }
        .status-online {
            background: #d4edda;
            color: #155724;
        }
        .status-offline {
            background: #f8d7da;
            color: #721c24;
        }
        .metrics {
            display: flex;
            gap: 8px;
            font-size: 12px;
        }
        .metric-badge {
            padding: 4px 8px;
            border-radius: 4px;
            background: #e3f2fd;
            color: #1976d2;
        }
        .metric-badge.warning {
            background: #fff3e0;
            color: #e65100;
        }
        .metric-badge.danger {
            background: #ffebee;
            color: #c62828;
        }
        .actions {
            display: flex;
            gap: 5px;
        }
        .btn {
            padding: 6px 12px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 11px;
            font-weight: 500;
            transition: all 0.2s;
        }
        .btn-drain {
            background: #ff9800;
            color: white;
        }
        .btn-undrain {
            background: #4CAF50;
            color: white;
        }
        .btn-restart {
            background: #2196F3;
            color: white;
        }
        .btn-shutdown {
            background: #f44336;
            color: white;
        }
        .btn-detail {
            background: #9c27b0;
            color: white;
        }
        .btn:hover {
            transform: translateY(-1px);
            box-shadow: 0 2px 4px rgba(0,0,0,0.2);
        }
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
            overflow-y: auto;
        }
        .modal-content {
            background: white;
            max-width: 1200px;
            margin: 50px auto;
            border-radius: 8px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.3);
        }
        .modal-header {
            padding: 20px 30px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 8px 8px 0 0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .modal-header h2 {
            font-size: 22px;
        }
        .close {
            font-size: 28px;
            cursor: pointer;
            color: white;
            opacity: 0.8;
        }
        .close:hover {
            opacity: 1;
        }
        .modal-body {
            padding: 30px;
        }
        .tabs {
            display: flex;
            border-bottom: 2px solid #e0e0e0;
            margin-bottom: 20px;
        }
        .tab {
            padding: 12px 24px;
            cursor: pointer;
            border: none;
            background: none;
            font-size: 14px;
            font-weight: 500;
            color: #666;
            transition: all 0.3s;
        }
        .tab.active {
            color: #667eea;
            border-bottom: 2px solid #667eea;
            margin-bottom: -2px;
        }
        .tab-content {
            display: none;
        }
        .tab-content.active {
            display: block;
        }
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .info-item {
            padding: 15px;
            background: #f9fafb;
            border-radius: 6px;
        }
        .info-item label {
            display: block;
            font-size: 12px;
            color: #666;
            margin-bottom: 5px;
        }
        .info-item .value {
            font-size: 16px;
            font-weight: 600;
            color: #333;
        }
        .chart-container {
            position: relative;
            height: 300px;
            margin: 20px 0;
        }
        .jobs-table {
            margin-top: 20px;
        }
        .jobs-table table {
            width: 100%;
            font-size: 13px;
        }
        .refresh-btn {
            background: #667eea;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
        }
        .refresh-btn:hover {
            background: #5568d3;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Worker Management Dashboard</h1>
            <p>Monitor and manage your video processing workers</p>
        </div>
        
        <div class="controls">
            <div class="search-box">
                <input type="text" id="searchInput" placeholder="🔍 Search by name or IP address..." onkeyup="filterWorkers()">
            </div>
            <div class="filter-group">
                <button class="filter-btn active" onclick="filterByStatus('all')">All Workers</button>
                <button class="filter-btn" onclick="filterByStatus('online')">Online</button>
                <button class="filter-btn" onclick="filterByStatus('offline')">Offline</button>
            </div>
            <button class="refresh-btn" onclick="location.reload()">⟳ Refresh</button>
        </div>
        
        <div class="stats">
            <div class="stat-card">
                <h3>Total Workers</h3>
                <div class="value" id="totalWorkers">-</div>
            </div>
            <div class="stat-card" style="border-left-color: #4CAF50;">
                <h3>Online Workers</h3>
                <div class="value" id="onlineWorkers" style="color: #4CAF50;">-</div>
            </div>
            <div class="stat-card" style="border-left-color: #f44336;">
                <h3>Offline Workers</h3>
                <div class="value" id="offlineWorkers" style="color: #f44336;">-</div>
            </div>
            <div class="stat-card" style="border-left-color: #ff9800;">
                <h3>Active Jobs</h3>
                <div class="value" id="activeJobs" style="color: #ff9800;">-</div>
            </div>
        </div>
        
        <div class="table-container">
            <table id="workersTable">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>IP Address</th>
                        <th>Port</th>
                        <th>Status</th>
                        <th>Metrics</th>
                        <th>Active Jobs</th>
                        <th>Last Ping</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="workersBody">
                    <!-- Workers will be loaded here -->
                </tbody>
            </table>
        </div>
    </div>

    <!-- Worker Detail Modal -->
    <div id="workerModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2 id="modalTitle">Worker Details</h2>
                <span class="close" onclick="closeModal()">&times;</span>
            </div>
            <div class="modal-body">
                <div class="tabs">
                    <button class="tab active" onclick="switchTab('info')">Information</button>
                    <button class="tab" onclick="switchTab('metrics')">Metrics</button>
                    <button class="tab" onclick="switchTab('jobs')">Jobs</button>
                </div>
                
                <div id="infoTab" class="tab-content active">
                    <div class="info-grid" id="workerInfo">
                        <!-- Worker info will be loaded here -->
                    </div>
                </div>
                
                <div id="metricsTab" class="tab-content">
                    <button class="filter-btn" onclick="loadMetrics(currentWorkerId, '1m')">1 Minute</button>
                    <button class="filter-btn active" onclick="loadMetrics(currentWorkerId, '5m')">5 Minutes</button>
                    <button class="filter-btn" onclick="loadMetrics(currentWorkerId, '1h')">1 Hour</button>
                    <button class="filter-btn" onclick="loadMetrics(currentWorkerId, '24h')">24 Hours</button>
                    <div class="chart-container">
                        <canvas id="metricsChart"></canvas>
                    </div>
                </div>
                
                <div id="jobsTab" class="tab-content">
                    <div class="jobs-table">
                        <table>
                            <thead>
                                <tr>
                                    <th>Job ID</th>
                                    <th>Video ID</th>
                                    <th>Status</th>
                                    <th>Created At</th>
                                    <th>Started At</th>
                                </tr>
                            </thead>
                            <tbody id="jobsBody">
                                <!-- Jobs will be loaded here -->
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        let workers = [];
        let currentFilter = 'all';
        let currentWorkerId = null;
        let metricsChart = null;

        // Load workers on page load
        window.onload = function() {
            loadWorkers();
            // Auto-refresh every 10 seconds
            setInterval(loadWorkers, 10000);
        };

        function loadWorkers() {
            fetch('<%=request.getContextPath()%>/api/workers')
                .then(response => response.json())
                .then(data => {
                    workers = data;
                    updateStats();
                    renderWorkers();
                })
                .catch(error => console.error('Error loading workers:', error));
        }

        function updateStats() {
            const total = workers.length;
            const online = workers.filter(w => w.isAlive).length;
            const offline = total - online;
            const jobs = workers.reduce((sum, w) => sum + (w.activeJobs || 0), 0);

            document.getElementById('totalWorkers').textContent = total;
            document.getElementById('onlineWorkers').textContent = online;
            document.getElementById('offlineWorkers').textContent = offline;
            document.getElementById('activeJobs').textContent = jobs;
        }

        function renderWorkers() {
            const tbody = document.getElementById('workersBody');
            const filtered = getFilteredWorkers();
            
            tbody.innerHTML = filtered.map(worker => `
                <tr onclick="showWorkerDetail(\${worker.id})">
                    <td>\${worker.id}</td>
                    <td><strong>\${worker.name}</strong></td>
                    <td>\${worker.ipAddress}</td>
                    <td>\${worker.tcpPort}</td>
                    <td>
                        <span class="status-badge \${worker.isAlive ? 'status-online' : 'status-offline'}">
                            \${worker.isAlive ? 'ONLINE' : 'OFFLINE'}
                        </span>
                    </td>
                    <td>
                        <div class="metrics">
                            \${worker.cpuUsage != null ? getMetricBadge('CPU', worker.cpuUsage) : ''}
                            \${worker.ramUsage != null ? getMetricBadge('RAM', worker.ramUsage) : ''}
                            \${worker.diskUsage != null ? getMetricBadge('Disk', worker.diskUsage) : ''}
                        </div>
                    </td>
                    <td><strong>\${worker.activeJobs != null ? worker.activeJobs : 0}</strong></td>
                    <td>\${formatDate(worker.lastPing)}</td>
                    <td onclick="event.stopPropagation()">
                        <div class="actions">
                            <button class="btn btn-detail" onclick="showWorkerDetail(\${worker.id})">Detail</button>
                            <button class="btn btn-drain" onclick="control(\${worker.id}, 'DRAIN')">Drain</button>
                            <button class="btn btn-restart" onclick="control(\${worker.id}, 'RESTART')">Restart</button>
                        </div>
                    </td>
                </tr>
            `).join('');
        }

        function getMetricBadge(label, value) {
            let className = 'metric-badge';
            if (value > 80) className += ' danger';
            else if (value > 60) className += ' warning';
            return `<span class="${className}">${label}: ${value.toFixed(0)}%</span>`;
        }

        function getFilteredWorkers() {
            let filtered = workers;
            
            // Filter by status
            if (currentFilter === 'online') {
                filtered = filtered.filter(w => w.isAlive);
            } else if (currentFilter === 'offline') {
                filtered = filtered.filter(w => !w.isAlive);
            }
            
            // Filter by search
            const search = document.getElementById('searchInput').value.toLowerCase();
            if (search) {
                filtered = filtered.filter(w => 
                    w.name.toLowerCase().includes(search) ||
                    w.ipAddress.toLowerCase().includes(search)
                );
            }
            
            return filtered;
        }

        function filterByStatus(status) {
            currentFilter = status;
            document.querySelectorAll('.filter-btn').forEach(btn => btn.classList.remove('active'));
            event.target.classList.add('active');
            renderWorkers();
        }

        function filterWorkers() {
            renderWorkers();
        }

        function control(workerId, action) {
            if (!confirm(`Are you sure you want to ${action} worker ${workerId}?`)) {
                return;
            }

            fetch('<%=request.getContextPath()%>/admin/worker/action', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: `workerId=${workerId}&action=${action}`
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Action executed successfully');
                    loadWorkers();
                } else {
                    alert('Error: ' + data.message);
                }
            })
            .catch(error => {
                alert('Network error: ' + error);
            });
        }

        function showWorkerDetail(workerId) {
            currentWorkerId = workerId;
            
            fetch(`<%=request.getContextPath()%>/api/workers/${workerId}`)
                .then(response => response.json())
                .then(worker => {
                    document.getElementById('modalTitle').textContent = `Worker: \${worker.name}`;
                    
                    document.getElementById('workerInfo').innerHTML = `
                        <div class="info-item">
                            <label>Worker ID</label>
                            <div class="value">\${worker.id}</div>
                        </div>
                        <div class="info-item">
                            <label>Name</label>
                            <div class="value">\${worker.name}</div>
                        </div>
                        <div class="info-item">
                            <label>IP Address</label>
                            <div class="value">\${worker.ipAddress}</div>
                        </div>
                        <div class="info-item">
                            <label>TCP Port</label>
                            <div class="value">\${worker.tcpPort}</div>
                        </div>
                        <div class="info-item">
                            <label>Status</label>
                            <div class="value">
                                <span class="status-badge \${worker.isAlive ? 'status-online' : 'status-offline'}">
                                    \${worker.isAlive ? 'ONLINE' : 'OFFLINE'}
                                </span>
                            </div>
                        </div>
                        <div class="info-item">
                            <label>Active Jobs</label>
                            <div class="value">\${worker.activeJobs || 0}</div>
                        </div>
                        <div class="info-item">
                            <label>Total Jobs Processed</label>
                            <div class="value">\${worker.totalJobsProcessed}</div>
                        </div>
                        <div class="info-item">
                            <label>Last Ping</label>
                            <div class="value">\${formatDate(worker.lastPing)}</div>
                        </div>
                    `;
                    
                    document.getElementById('workerModal').style.display = 'block';
                    loadMetrics(workerId, '5m');
                    loadJobs(workerId);
                });
        }

        function loadMetrics(workerId, period) {
            fetch(`<%=request.getContextPath()%>/api/workers/${workerId}/metrics?period=${period}`)
                .then(response => response.json())
                .then(data => {
                    renderMetricsChart(data);
                });
        }

        function renderMetricsChart(metrics) {
            const ctx = document.getElementById('metricsChart').getContext('2d');
            
            if (metricsChart) {
                metricsChart.destroy();
            }
            
            metricsChart = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: metrics.map(m => new Date(m.timestamp).toLocaleTimeString()),
                    datasets: [
                        {
                            label: 'CPU Usage (%)',
                            data: metrics.map(m => m.cpuUsage),
                            borderColor: '#2196F3',
                            backgroundColor: 'rgba(33, 150, 243, 0.1)',
                            tension: 0.4
                        },
                        {
                            label: 'RAM Usage (%)',
                            data: metrics.map(m => m.ramUsage),
                            borderColor: '#4CAF50',
                            backgroundColor: 'rgba(76, 175, 80, 0.1)',
                            tension: 0.4
                        },
                        {
                            label: 'Disk Usage (%)',
                            data: metrics.map(m => m.diskUsage),
                            borderColor: '#ff9800',
                            backgroundColor: 'rgba(255, 152, 0, 0.1)',
                            tension: 0.4
                        }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'top',
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            max: 100
                        }
                    }
                }
            });
        }

        function loadJobs(workerId) {
            fetch(`<%=request.getContextPath()%>/api/workers/\${workerId}/jobs`)
                .then(response => response.json())
                .then(jobs => {
                    document.getElementById('jobsBody').innerHTML = jobs.length > 0 ? jobs.map(job => `
                        <tr>
                            <td>\${job.jobId}</td>
                            <td>\${job.videoId}</td>
                            <td><span class="status-badge">\${job.status}</span></td>
                            <td>\${formatDate(job.createdAt)}</td>
                            <td>\${formatDate(job.startedAt)}</td>
                        </tr>
                    `).join('') : '<tr><td colspan="5" style="text-align:center">No active jobs</td></tr>';
                });
        }

        function switchTab(tabName) {
            document.querySelectorAll('.tab').forEach(tab => tab.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(content => content.classList.remove('active'));
            
            event.target.classList.add('active');
            document.getElementById(tabName + 'Tab').classList.add('active');
        }

        function closeModal() {
            document.getElementById('workerModal').style.display = 'none';
        }

        function formatDate(timestamp) {
            if (!timestamp) return 'Never';
            const date = new Date(timestamp);
            return date.toLocaleString();
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('workerModal');
            if (event.target == modal) {
                closeModal();
            }
        }
    </script>
</body>
</html>
