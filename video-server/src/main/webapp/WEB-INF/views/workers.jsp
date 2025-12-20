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
            background: #4A90E2;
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
            color: #4A90E2;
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
                                <td>
                                    <div style="display: flex; align-items: center; gap: 10px;">
                                        <div style="background: #4A90E2; color: white; width: 40px; height: 40px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-weight: bold; font-size: 18px;">
                                            #\${worker.id}
                                        </div>
                                        <div>
                                            <div style="font-weight: bold; color: #333; font-size: 16px;">\${worker.name || 'Worker ' + worker.id}</div>
                                            <div style="color: #999; font-size: 12px; margin-top: 2px;">Worker ID: <strong style="color: #4A90E2;">\${worker.id}</strong></div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div style="font-family: monospace; font-weight: bold; color: #333; font-size: 14px;">\${worker.ip || 'N/A'}</div>
                                    <div style="color: #666; font-size: 12px; margin-top: 5px;">
                                        <span style="font-weight: bold;">Port:</span> <span style="color: #4A90E2; font-family: monospace;">\${worker.port || 'N/A'}</span>
                                    </div>
                                    <div style="color: #999; font-size: 11px; margin-top: 3px;">\${worker.ip && worker.port ? worker.ip + ':' + worker.port : ''}</div>
                                </td>
                                <td>
                                    <span class="status-indicator \${statusClass}"></span>
                                    <strong>\${statusText}</strong>
                                </td>
                                <td><strong style="color: #4A90E2; font-size: 18px;">\${worker.activeJobs || 0}</strong></td>
                                <td><strong style="color: #28a745; font-size: 18px;">\${worker.totalJobs || 0}</strong></td>
                                <td style="font-size: 12px; color: #666;">
                                    <div>\${worker.lastPing || 'Never'}</div>
                                    \${isAlive ? '<div style="color: #28a745; font-size: 11px; margin-top: 3px;">● Online</div>' : '<div style="color: #dc3545; font-size: 11px; margin-top: 3px;">● Offline</div>'}
                                </td>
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

    <h2 style="margin-top: 30px;">Worker List</h2>
    <div style="background: white; border-radius: 10px; overflow: hidden; box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
        <table class="worker-table">
            <thead>
                <tr>
                    <th style="width: 200px;">Worker ID & Name</th>
                    <th style="width: 180px;">IP Address & Port</th>
                    <th style="width: 120px;">Status</th>
                    <th style="width: 100px;">Active Jobs</th>
                    <th style="width: 120px;">Total Processed</th>
                    <th style="width: 150px;">Last Ping</th>
                </tr>
            </thead>
            <tbody id="workerTableBody">
                <tr>
                    <td colspan="6" style="text-align: center; color: #999; padding: 40px;">
                        <div style="font-size: 18px; margin-bottom: 10px;">⏳ Loading workers...</div>
                        <div style="font-size: 14px; color: #ccc;">Please wait</div>
                    </td>
                </tr>
            </tbody>
        </table>
    </div>
    
    <div style="margin-top: 30px; padding: 20px; background: #f8f9fa; border-radius: 8px; border-left: 4px solid #4A90E2;">
        <h3 style="margin-top: 0; color: #333;">📋 Worker Information</h3>
        <div style="color: #666; line-height: 1.8;">
            <p><strong>Worker ID:</strong> Unique identifier for each worker node in the system.</p>
            <p><strong>Port:</strong> TCP port number used for communication between server and worker.</p>
            <p><strong>Status:</strong> 
                <span style="color: #28a745;">● Online</span> - Worker is connected and ready,
                <span style="color: #ffc107;">● Busy</span> - Worker is processing a job,
                <span style="color: #dc3545;">● Offline</span> - Worker is disconnected or not responding.
            </p>
        </div>
    </div>
</div>

<jsp:include page="../includes/footer.jsp" />
</body>
</html>
