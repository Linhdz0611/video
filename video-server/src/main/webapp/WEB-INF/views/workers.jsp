<!-- ============================================ -->
<!-- workers.jsp - Worker Management Dashboard -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.WorkerNode" %>
<!DOCTYPE html>
<html>
<head>
    <title>Worker Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .worker-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }

        .worker-table th {
            background: #667eea;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: bold;
        }

        .worker-table td {
            padding: 15px;
            border-bottom: 1px solid #ddd;
        }

        .worker-table tr:hover {
            background: #f5f5f5;
        }

        .status-indicator {
            display: inline-block;
            width: 12px;
            height: 12px;
            border-radius: 50%;
            margin-right: 8px;
        }

        .status-online {
            background: #28a745;
        }

        .status-busy {
            background: #ffc107;
        }

        .status-offline {
            background: #dc3545;
        }

        .worker-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 30px;
        }

        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }

        .stat-card h3 {
            color: #666;
            font-size: 14px;
            text-transform: uppercase;
            margin: 0 0 10px 0;
        }

        .stat-card .value {
            color: #667eea;
            font-size: 32px;
            font-weight: bold;
        }

        .refresh-btn {
            margin-bottom: 20px;
        }
    </style>
    <script>
        let refreshInterval;

        function loadWorkerData() {
            fetch('${pageContext.request.contextPath}/workers?action=json')
                .then(response => response.json())
                .then(data => {
                    let html = '';
                    let onlineCount = 0;
                    let totalJobs = 0;

                    data.forEach(worker => {
                        const isAlive = worker.isAlive;
                        const statusClass = isAlive ? (worker.status === 'BUSY' ? 'status-busy' : 'status-online') : 'status-offline';
                        const statusText = isAlive ? worker.status : 'OFFLINE';

                        if (isAlive) onlineCount++;
                        totalJobs += worker.totalJobs;

                        html += `
                            <tr>
                                <td>${worker.name}</td>
                                <td>${worker.ip}:${worker.port}</td>
                                <td>
                                    <span class="status-indicator ${statusClass}"></span>
                                    ${statusText}
                                </td>
                                <td>${worker.activeJobs}</td>
                                <td>${worker.totalJobs}</td>
                                <td>${worker.lastPing}</td>
                            </tr>
                        `;
                    });

                    document.getElementById('workerTableBody').innerHTML = html;
                    document.getElementById('onlineWorkers').textContent = onlineCount;
                    document.getElementById('totalJobs').textContent = totalJobs;
                })
                .catch(error => console.error('Error loading worker data:', error));
        }

        function toggleAutoRefresh() {
            if (refreshInterval) {
                clearInterval(refreshInterval);
                refreshInterval = null;
                document.getElementById('autoRefreshBtn').textContent = 'Enable Auto Refresh';
            } else {
                loadWorkerData();
                refreshInterval = setInterval(loadWorkerData, 5000);
                document.getElementById('autoRefreshBtn').textContent = 'Disable Auto Refresh';
            }
        }

        window.addEventListener('load', () => {
            loadWorkerData();
            toggleAutoRefresh();
        });
    </script>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
    <h1>Worker Management</h1>

    <div class="refresh-btn">
        <button class="btn btn-primary" onclick="loadWorkerData()">Refresh Now</button>
        <button class="btn btn-secondary" id="autoRefreshBtn">Enable Auto Refresh</button>
    </div>

    <div class="worker-stats">
        <div class="stat-card">
            <h3>Online Workers</h3>
            <div class="value" id="onlineWorkers">0</div>
        </div>
        <div class="stat-card">
            <h3>Total Jobs Processed</h3>
            <div class="value" id="totalJobs">0</div>
        </div>
    </div>

    <h2 style="margin-top: 30px;">Active Workers</h2>
    <table class="worker-table">
        <thead>
            <tr>
                <th>Worker Name</th>
                <th>Address</th>
                <th>Status</th>
                <th>Active Jobs</th>
                <th>Total Processed</th>
                <th>Last Ping</th>
            </tr>
        </thead>
        <tbody id="workerTableBody">
            <tr>
                <td colspan="6" style="text-align: center; color: #999;">Loading...</td>
            </tr>
        </tbody>
    </table>
</div>

<jsp:include page="../includes/footer.jsp" />
</body>
</html>
