<!-- ============================================ -->
<!-- login.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Login - Video Processing</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <div class="login-box">
        <h1>Video Processing System</h1>
        <h2>Login</h2>

        <% if (request.getAttribute("error") != null) { %>
        <div class="error">
            <%= request.getAttribute("error") %>
        </div>
        <% } %>

        <form method="post" action="${pageContext.request.contextPath}/login">
            <div class="form-group">
                <label>Username:</label>
                <input type="text" name="username" required>
            </div>

            <div class="form-group">
                <label>Password:</label>
                <input type="password" name="password" required>
            </div>

            <button type="submit" class="btn btn-primary">Login</button>
        </form>

        <p class="help-text">
            Default accounts:<br>
            Admin: admin / admin123<br>
            User: testuser / user123
        </p>
        
        <div style="text-align: center; margin-top: 20px; color: #666;">
            Chưa có tài khoản? <a href="${pageContext.request.contextPath}/register" style="color: #667eea; text-decoration: none; font-weight: 500;">Đăng ký ngay</a>
        </div>
    </div>
</div>
</body>
</html>