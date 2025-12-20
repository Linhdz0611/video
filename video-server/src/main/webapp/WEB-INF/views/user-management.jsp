<!-- ============================================ -->
<!-- user-management.jsp - Admin User Management -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.User" %>
<!DOCTYPE html>
<html>
<head>
    <title>Quản Lý Người Dùng</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .user-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .user-table th {
            background: #4A90E2;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: bold;
        }

        .user-table td {
            padding: 15px;
            border-bottom: 1px solid #ddd;
        }

        .user-table tr:hover {
            background: #f5f5f5;
        }

        .user-table tr:last-child td {
            border-bottom: none;
        }

        .user-id {
            font-weight: bold;
            color: #4A90E2;
            font-size: 16px;
        }

        .role-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: bold;
            text-transform: uppercase;
        }

        .role-user {
            background: #e3f2fd;
            color: #1976d2;
        }

        .role-admin {
            background: #fff3e0;
            color: #f57c00;
        }

        .action-buttons {
            display: flex;
            gap: 8px;
        }

        .btn-small {
            padding: 6px 12px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 12px;
            transition: all 0.3s;
        }

        .btn-change-role {
            background: #ffc107;
            color: #333;
        }

        .btn-change-role:hover {
            background: #ffb300;
        }

        .btn-delete {
            background: #dc3545;
            color: white;
        }

        .btn-delete:hover {
            background: #c82333;
        }

        .search-box {
            margin-bottom: 20px;
            padding: 15px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .search-box input {
            width: 100%;
            padding: 10px;
            border: 2px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
        }

        .stats-summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-box {
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }

        .stat-box .value {
            font-size: 32px;
            font-weight: bold;
            color: #4A90E2;
            margin: 10px 0;
        }

        .stat-box .label {
            color: #666;
            font-size: 14px;
            text-transform: uppercase;
        }
    </style>
    <script>
        // Event delegation for user management actions
        document.addEventListener('DOMContentLoaded', function() {
            // Handle change role button clicks
            document.addEventListener('click', function(e) {
                const changeRoleBtn = e.target.closest('.btn-change-role-action');
                if (changeRoleBtn) {
                    const userId = changeRoleBtn.getAttribute('data-user-id');
                    const currentRole = changeRoleBtn.getAttribute('data-current-role');
                    changeRole(userId, currentRole);
                }
                
                // Handle delete button clicks
                const deleteBtn = e.target.closest('.btn-delete-user-action');
                if (deleteBtn) {
                    const userId = deleteBtn.getAttribute('data-user-id');
                    const username = deleteBtn.getAttribute('data-username');
                    deleteUser(userId, username);
                }
            });
        });
        
        function changeRole(userId, currentRole) {
            const newRole = currentRole === 'ADMIN' ? 'USER' : 'ADMIN';
            if (confirm(`Bạn có chắc muốn đổi quyền người dùng này thành ${newRole}?`)) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/users';
                
                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'updateRole';
                form.appendChild(actionInput);
                
                const userIdInput = document.createElement('input');
                userIdInput.type = 'hidden';
                userIdInput.name = 'userId';
                userIdInput.value = userId;
                form.appendChild(userIdInput);
                
                const roleInput = document.createElement('input');
                roleInput.type = 'hidden';
                roleInput.name = 'role';
                roleInput.value = newRole;
                form.appendChild(roleInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        function deleteUser(userId, username) {
            if (confirm(`Bạn có chắc muốn xóa người dùng "${username}"?`)) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/users';
                
                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'delete';
                form.appendChild(actionInput);
                
                const userIdInput = document.createElement('input');
                userIdInput.type = 'hidden';
                userIdInput.name = 'userId';
                userIdInput.value = userId;
                form.appendChild(userIdInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        function searchUsers() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const rows = document.querySelectorAll('.user-table tbody tr');
            
            rows.forEach(row => {
                const username = row.cells[1].textContent.toLowerCase();
                const role = row.cells[3].textContent.toLowerCase();
                
                if (username.includes(searchTerm) || role.includes(searchTerm)) {
                    row.style.display = '';
                } else {
                    row.style.display = 'none';
                }
            });
        }
    </script>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
    <h1>Quản Lý Người Dùng</h1>
    
    <% if (request.getAttribute("message") != null) { %>
    <div style="background: #d4edda; color: #155724; padding: 12px; border-radius: 6px; margin-bottom: 20px; border-left: 4px solid #28a745;">
        <%= request.getAttribute("message") %>
    </div>
    <% } %>
    
    <% if (request.getAttribute("error") != null) { %>
    <div style="background: #f8d7da; color: #721c24; padding: 12px; border-radius: 6px; margin-bottom: 20px; border-left: 4px solid #dc3545;">
        <%= request.getAttribute("error") %>
    </div>
    <% } %>

    <%
        List<User> users = (List<User>) request.getAttribute("users");
        if (users == null) users = new java.util.ArrayList<>();
        
        int totalUsers = users.size();
        int adminCount = 0;
        int userCount = 0;
        for (User u : users) {
            if ("ADMIN".equals(u.getRole())) adminCount++;
            else userCount++;
        }
    %>

    <div class="stats-summary">
        <div class="stat-box">
            <div class="label">Tổng Người Dùng</div>
            <div class="value"><%= totalUsers %></div>
        </div>
        <div class="stat-box">
            <div class="label">Admin</div>
            <div class="value"><%= adminCount %></div>
        </div>
        <div class="stat-box">
            <div class="label">Người Dùng</div>
            <div class="value"><%= userCount %></div>
        </div>
    </div>

    <div class="search-box">
        <input type="text" id="searchInput" placeholder="Tìm kiếm theo tên đăng nhập hoặc quyền..." 
               onkeyup="searchUsers()">
    </div>

    <table class="user-table">
        <thead>
            <tr>
                <th>ID</th>
                <th>Tên Đăng Nhập</th>
                <th>Email</th>
                <th>Quyền</th>
                <th>Ngày Tạo</th>
                <th>Thao Tác</th>
            </tr>
        </thead>
        <tbody>
            <% if (users.isEmpty()) { %>
            <tr>
                <td colspan="6" style="text-align: center; color: #999; padding: 40px;">
                    Chưa có người dùng nào
                </td>
            </tr>
            <% } else {
                Integer currentUserId = (Integer) session.getAttribute("userId");
                for (User user : users) {
            %>
            <tr>
                <td>
                    <span class="user-id">#<%= user.getId() %></span>
                </td>
                <td><strong><%= user.getUsername() %></strong></td>
                <td><%= user.getEmail() != null ? user.getEmail() : "-" %></td>
                <td>
                    <span class="role-badge role-<%= user.getRole().toLowerCase() %>">
                        <%= user.getRole() %>
                    </span>
                </td>
                <td>
                    <%= user.getCreatedAt() != null ? user.getCreatedAt().toString() : "-" %>
                </td>
                <td>
                    <div class="action-buttons">
                        <% if (user.getId() != currentUserId) { %>
                        <button class="btn-small btn-change-role btn-change-role-action" 
                                data-user-id="<%= user.getId() %>" 
                                data-current-role="<%= user.getRole() %>">
                            Đổi quyền
                        </button>
                        <button class="btn-small btn-delete btn-delete-user-action" 
                                data-user-id="<%= user.getId() %>" 
                                data-username="<%= user.getUsername().replace("\"", "&quot;") %>">
                            Xóa
                        </button>
                        <% } else { %>
                        <span style="color: #999; font-size: 12px;">Tài khoản của bạn</span>
                        <% } %>
                    </div>
                </td>
            </tr>
            <% }
            } %>
        </tbody>
    </table>
</div>

<jsp:include page="../includes/footer.jsp" />
</body>
</html>
