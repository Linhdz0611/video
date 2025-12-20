<!-- ============================================ -->
<!-- includes/header.jsp - Modern Header -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  // Get or generate CSRF token
  String csrfToken = (String) session.getAttribute("csrfToken");
  if (csrfToken == null) {
    csrfToken = com.video.util.CSRFTokenUtil.generateToken();
    session.setAttribute("csrfToken", csrfToken);
  }
%>

<style>
    :root {
        /* Palette theo mockup: xanh dương chủ đạo */
        --primary-color: #4A90E2;   /* Xanh dương */
        --secondary-color: #5BA3F5; /* Xanh dương nhạt */
        --accent-color: #3B82F6;    /* Xanh bright */
        --bg-page: #F5F7FA;         /* Xám rất nhạt */
        --header-bg: #ffffff;       /* Header trắng */
        --text-primary: #1F2937;    /* Chữ đen đậm */
        --text-secondary: #6B7280;  /* Xám */
        --border-color: #E5E7EB;
        --success: #10B981;
        --danger: #EF4444;
        --warning: #F59E0B;
        --info: #3B82F6;
    }

    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }

    body {
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif;
        background: var(--bg-page);
        color: var(--text-primary);
        min-height: 100vh;
    }

    .modern-header {
        background: var(--header-bg);
        border-bottom: 1px solid var(--border-color);
        position: sticky;
        top: 0;
        z-index: 1000;
        box-shadow: 0 1px 3px rgba(15, 23, 42, 0.06);
    }

    .header-container {
        max-width: 1400px;
        margin: 0 auto;
        padding: 0.75rem 2rem;
        display: flex;
        align-items: center;
        justify-content: space-between;
    }

    .logo {
        font-size: 1.5rem;
        font-weight: 800;
        color: var(--primary-color);
        text-decoration: none;
    }

    .navbar-menu {
        display: flex;
        align-items: center;
        gap: 1.25rem;
    }

    .navbar-menu a {
        color: var(--text-secondary);
        text-decoration: none;
        font-weight: 500;
        transition: all 0.2s ease;
        padding: 0.4rem 0.9rem;
        border-radius: 999px;
    }

    .navbar-menu a:hover {
        color: #ffffff;
        background: var(--primary-color);
    }

    .user-info {
        color: #ffffff;
        font-weight: 600;
        padding: 0.4rem 0.9rem;
        background: var(--primary-color);
        border-radius: 999px;
    }

    .btn-logout {
        background: transparent !important;
        color: var(--danger) !important;
        border: 2px solid var(--danger) !important;
        padding: 0.4rem 1.4rem !important;
        border-radius: 999px !important;
        font-weight: 600 !important;
        transition: all 0.2s ease !important;
    }

    .btn-logout:hover {
        background: var(--danger) !important;
        color: #ffffff !important;
    }
</style>

<header class="modern-header">
    <div class="header-container">
        <a href="${pageContext.request.contextPath}/home" class="logo">
            ▶ VideoStream
        </a>

        <nav class="navbar-menu">
            <a href="${pageContext.request.contextPath}/home">🏠 Trang chủ</a>
            <a href="${pageContext.request.contextPath}/videos">🎬 Video của tôi</a>
            <a href="${pageContext.request.contextPath}/upload">📤 Tải lên</a>
            <a href="${pageContext.request.contextPath}/tasks">📋 Nhiệm vụ</a>

            <%
                String role = (String) session.getAttribute("role");
                if ("ADMIN".equals(role)) {
            %>
            <a href="${pageContext.request.contextPath}/dashboard">📊 Bảng điều khiển</a>
            <a href="${pageContext.request.contextPath}/workers">⚙️ Worker</a>
            <a href="${pageContext.request.contextPath}/users">👥 Người dùng</a>
            <% } %>

            <span class="user-info">
                👤 <%= session.getAttribute("username") %>
            </span>

            <a href="${pageContext.request.contextPath}/logout" class="btn-logout">🚪 Đăng xuất</a>
        </nav>
    </div>
</header>

<!-- Make CSRF token available to JavaScript -->
<script>
  window.csrfToken = '<%= csrfToken %>';
  window.CONTEXT_PATH = '<%= request.getContextPath() %>';
</script>
