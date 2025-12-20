<!-- ============================================ -->
<!-- movie-home.jsp - Modern Video Streaming Platform Homepage -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.video.model.Video" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>VideoStream - Nền tảng xem video trực tuyến</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/movie-style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login-modal.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/video-player-modal.css">
    <link href="https://vjs.zencdn.net/8.3.0/video-js.css" rel="stylesheet"/>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        :root {
            --primary-color: #4A90E2;
            --primary-dark: #5568d3;
            --secondary-color: #5BA3F5;
            --accent-color: #f093fb;
            --bg-dark: #0f0f23;
            --bg-darker: #0a0a15;
            --card-bg: #1a1a2e;
            --text-primary: #ffffff;
            --text-secondary: #a0a0b0;
            --border-color: #2a2a3e;
            --success: #10b981;
            --danger: #ef4444;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: linear-gradient(135deg, var(--bg-darker) 0%, var(--bg-dark) 100%);
            color: var(--text-primary);
            min-height: 100vh;
            line-height: 1.6;
        }

        /* Modern Header */
        .modern-header {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            background: rgba(10, 10, 21, 0.95);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--border-color);
            z-index: 1000;
            transition: all 0.3s ease;
        }

        .modern-header.scrolled {
            background: rgba(10, 10, 21, 0.98);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.5);
        }

        .header-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 1rem 2rem;
            display: flex;
            align-items: center;
            gap: 2rem;
        }

        .logo {
            font-size: 1.8rem;
            font-weight: 800;
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            transition: transform 0.3s ease;
        }

        .logo:hover {
            transform: scale(1.05);
        }

        .logo::before {
            content: '▶';
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .search-container {
            flex: 1;
            max-width: 500px;
        }

        .search-form {
            position: relative;
            display: flex;
        }

        .search-input {
            width: 100%;
            padding: 0.75rem 3rem 0.75rem 1.25rem;
            background: var(--card-bg);
            border: 2px solid var(--border-color);
            border-radius: 50px;
            color: var(--text-primary);
            font-size: 0.95rem;
            outline: none;
            transition: all 0.3s ease;
        }

        .search-input:focus {
            border-color: var(--primary-color);
            box-shadow: 0 0 20px rgba(102, 126, 234, 0.2);
        }

        .search-button {
            position: absolute;
            right: 5px;
            top: 50%;
            transform: translateY(-50%);
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            border: none;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            color: white;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .search-button:hover {
            transform: translateY(-50%) scale(1.1);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }

        .header-actions {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .btn-upload, .btn-login, .btn-register, .btn-logout {
            padding: 0.75rem 1.5rem;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
            cursor: pointer;
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }

        .btn-upload {
            background: linear-gradient(135deg, var(--success), #059669);
            color: white;
        }

        .btn-upload:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 20px rgba(16, 185, 129, 0.4);
        }

        .btn-login {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
        }

        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 25px rgba(102, 126, 234, 0.5);
        }

        .btn-register {
            background: transparent;
            color: var(--primary-color);
            border: 2px solid var(--primary-color);
        }

        .btn-register:hover {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            border-color: transparent;
            transform: translateY(-2px);
            box-shadow: 0 5px 20px rgba(102, 126, 234, 0.4);
        }

        .btn-logout {
            background: transparent;
            color: var(--text-secondary);
            border: 2px solid var(--border-color);
        }

        .btn-logout:hover {
            color: var(--danger);
            border-color: var(--danger);
        }

        .user-name {
            color: var(--text-primary);
            font-weight: 600;
        }

        /* Hero Banner Section */
        .hero-banner {
            margin-top: 80px;
            height: 600px;
            position: relative;
            overflow: hidden;
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
        }

        .hero-content {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 4rem;
            max-width: 1400px;
            margin: 0 auto;
            z-index: 2;
        }

        .hero-title {
            font-size: 4rem;
            font-weight: 900;
            margin-bottom: 1rem;
            text-shadow: 0 4px 20px rgba(0, 0, 0, 0.5);
            animation: fadeInUp 0.8s ease;
        }

        .hero-subtitle {
            font-size: 1.5rem;
            color: rgba(255, 255, 255, 0.9);
            margin-bottom: 2rem;
            max-width: 600px;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
            animation: fadeInUp 0.8s ease 0.2s both;
        }

        .hero-actions {
            display: flex;
            gap: 1rem;
            animation: fadeInUp 0.8s ease 0.4s both;
        }

        .btn-hero {
            padding: 1rem 2.5rem;
            border-radius: 50px;
            font-size: 1.1rem;
            font-weight: 700;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.75rem;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
        }

        .btn-hero-primary {
            background: white;
            color: var(--primary-color);
        }

        .btn-hero-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(255, 255, 255, 0.3);
        }

        .btn-hero-secondary {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: 2px solid white;
        }

        .btn-hero-secondary:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: translateY(-3px);
        }

        .hero-background {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            opacity: 0.8;
        }

        .hero-pattern {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-image: 
                radial-gradient(circle at 20% 50%, rgba(255, 255, 255, 0.1) 0%, transparent 50%),
                radial-gradient(circle at 80% 80%, rgba(255, 255, 255, 0.1) 0%, transparent 50%);
        }

        /* Main Container */
        .main-container {
            max-width: 1400px;
            margin: 3rem auto;
            padding: 0 2rem;
        }

        /* Section */
        .section {
            margin-bottom: 4rem;
        }

        .section-header {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .section-icon {
            font-size: 2rem;
            filter: drop-shadow(0 0 10px rgba(102, 126, 234, 0.5));
        }

        .section-title {
            font-size: 1.8rem;
            font-weight: 700;
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        /* Video Grid */
        .video-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 2rem;
        }

        .video-card {
            background: var(--card-bg);
            border-radius: 16px;
            overflow: hidden;
            transition: all 0.3s ease;
            cursor: pointer;
            border: 1px solid var(--border-color);
        }

        .video-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(102, 126, 234, 0.3);
            border-color: var(--primary-color);
        }

        .video-thumbnail {
            position: relative;
            width: 100%;
            padding-top: 56.25%;
            overflow: hidden;
            background: var(--bg-dark);
        }

        .video-thumbnail img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .video-card:hover .video-thumbnail img {
            transform: scale(1.1);
        }

        .play-overlay {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 60px;
            height: 60px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: var(--primary-color);
            opacity: 0;
            transition: all 0.3s ease;
        }

        .video-card:hover .play-overlay {
            opacity: 1;
            transform: translate(-50%, -50%) scale(1.1);
        }

        .video-badge {
            position: absolute;
            top: 10px;
            right: 10px;
            padding: 0.3rem 0.8rem;
            background: var(--danger);
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }

        .video-info {
            padding: 1.25rem;
        }

        .video-title {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 0.5rem;
            color: var(--text-primary);
            display: -webkit-box;
            -webkit-line-clamp: 2;
            line-clamp: 2;
            line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .video-meta {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            color: var(--text-secondary);
            font-size: 0.9rem;
        }

        .video-rating {
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }

        /* Trending Section */
        .trending-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
        }

        .trending-card {
            background: linear-gradient(135deg, var(--card-bg), var(--bg-dark));
            border-radius: 20px;
            padding: 1.5rem;
            border: 2px solid var(--border-color);
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .trending-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary-color), var(--accent-color));
        }

        .trending-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(102, 126, 234, 0.3);
            border-color: var(--primary-color);
        }

        .trending-number {
            position: absolute;
            top: 1rem;
            right: 1rem;
            font-size: 4rem;
            font-weight: 900;
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
            opacity: 0.2;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 5rem 2rem;
            background: var(--card-bg);
            border-radius: 20px;
            border: 2px dashed var(--border-color);
        }

        .empty-icon {
            font-size: 5rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }

        .empty-state h2 {
            font-size: 2rem;
            margin-bottom: 0.5rem;
        }

        .empty-state p {
            color: var(--text-secondary);
            margin-bottom: 2rem;
        }

        /* Animations */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .header-container {
                flex-wrap: wrap;
                padding: 1rem;
            }

            .search-container {
                order: 3;
                width: 100%;
                max-width: none;
            }

            .hero-banner {
                height: 400px;
            }

            .hero-content {
                padding: 2rem;
            }

            .hero-title {
                font-size: 2.5rem;
            }

            .hero-subtitle {
                font-size: 1.1rem;
            }

            .video-grid {
                grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
                gap: 1rem;
            }

            .main-container {
                padding: 0 1rem;
            }
        }

        /* ============================================ */
        /* Management Panel Styles */
        /* ============================================ */
        .manage-panel {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.9);
            backdrop-filter: blur(10px);
            z-index: 9999;
            overflow-y: auto;
            padding: 80px 20px 20px;
        }

        .manage-panel-content {
            max-width: 1200px;
            margin: 0 auto;
            background: var(--card-bg);
            border-radius: 20px;
            border: 1px solid var(--border-color);
            overflow: hidden;
        }

        .manage-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 30px 40px;
            border-bottom: 2px solid var(--border-color);
            background: linear-gradient(135deg, rgba(74, 144, 226, 0.1), rgba(91, 163, 245, 0.05));
        }

        .manage-header h2 {
            font-size: 2rem;
            font-weight: 700;
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .btn-close-panel {
            background: var(--danger);
            color: white;
            border: none;
            width: 45px;
            height: 45px;
            border-radius: 50%;
            font-size: 24px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .btn-close-panel:hover {
            transform: rotate(90deg) scale(1.1);
            box-shadow: 0 4px 15px rgba(239, 68, 68, 0.4);
        }

        .manage-tabs {
            display: flex;
            gap: 0;
            background: var(--bg-darker);
            border-bottom: 2px solid var(--border-color);
        }

        .manage-tab {
            flex: 1;
            padding: 20px 30px;
            background: transparent;
            border: none;
            color: var(--text-secondary);
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            border-bottom: 3px solid transparent;
            position: relative;
        }

        .manage-tab:hover {
            background: rgba(74, 144, 226, 0.1);
            color: var(--primary-color);
        }

        .manage-tab.active {
            color: var(--primary-color);
            border-bottom-color: var(--primary-color);
            background: rgba(74, 144, 226, 0.15);
        }

        .manage-content {
            padding: 40px;
            min-height: 500px;
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
            animation: fadeIn 0.4s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .tab-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .tab-header h3 {
            font-size: 1.8rem;
            font-weight: 700;
        }

        .btn-refresh {
            padding: 10px 20px;
            background: var(--primary-color);
            color: white;
            border: none;
            border-radius: 10px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .btn-refresh:hover {
            background: var(--secondary-color);
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(74, 144, 226, 0.3);
        }

        .my-videos-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
        }

        .loading-text {
            text-align: center;
            color: var(--text-secondary);
            padding: 60px 20px;
            font-size: 1.2rem;
        }

        /* Upload Form Styles */
        .upload-section {
            max-width: 700px;
            margin: 0 auto;
        }

        .upload-section h3 {
            font-size: 1.8rem;
            margin-bottom: 30px;
            text-align: center;
        }

        .form-group {
            margin-bottom: 25px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: var(--text-primary);
            font-weight: 600;
            font-size: 1rem;
        }

        .form-group input[type="text"],
        .form-group input[type="file"],
        .form-group textarea,
        .form-group select {
            width: 100%;
            padding: 12px 15px;
            background: var(--bg-darker);
            border: 2px solid var(--border-color);
            border-radius: 10px;
            color: var(--text-primary);
            font-size: 1rem;
            transition: all 0.3s ease;
        }

        .form-group input[type="text"]:focus,
        .form-group textarea:focus,
        .form-group select:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(74, 144, 226, 0.1);
        }

        .form-group input[type="file"] {
            cursor: pointer;
        }

        .form-group small {
            display: block;
            margin-top: 5px;
            color: var(--text-secondary);
            font-size: 0.9rem;
        }

        .progress-bar {
            width: 100%;
            height: 30px;
            background: var(--bg-darker);
            border-radius: 15px;
            overflow: hidden;
            margin-bottom: 15px;
        }

        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--primary-color), var(--accent-color));
            transition: width 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
        }

        #uploadStatus {
            text-align: center;
            color: var(--text-secondary);
            margin-top: 10px;
        }

        .btn-submit-upload {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 1.2rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 20px;
        }

        .btn-submit-upload:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(74, 144, 226, 0.4);
        }

        .btn-submit-upload:active {
            transform: translateY(0);
        }

        /* Stats Styles */
        .stats-section {
            max-width: 1000px;
            margin: 0 auto;
        }

        .stats-section h3 {
            font-size: 1.8rem;
            margin-bottom: 40px;
            text-align: center;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 25px;
        }

        .stat-card {
            background: linear-gradient(135deg, rgba(74, 144, 226, 0.1), rgba(91, 163, 245, 0.05));
            border: 2px solid var(--border-color);
            border-radius: 15px;
            padding: 30px;
            text-align: center;
            transition: all 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            border-color: var(--primary-color);
            box-shadow: 0 8px 25px rgba(74, 144, 226, 0.2);
        }

        .stat-icon {
            font-size: 3rem;
            margin-bottom: 15px;
        }

        .stat-value {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary-color);
            margin-bottom: 8px;
        }

        .stat-label {
            color: var(--text-secondary);
            font-size: 1rem;
            font-weight: 500;
        }
    </style>
</head>
<body>

    <!-- Modern Header -->
    <header class="modern-header" id="mainHeader">
        <div class="header-container">
            <a href="${pageContext.request.contextPath}/home" class="logo">
                VideoStream
            </a>
            
            <div class="search-container">
                <form action="${pageContext.request.contextPath}/home" method="GET" class="search-form">
                    <input type="text" name="q" placeholder="Tìm kiếm video..." class="search-input" 
                           value="${param.q != null ? param.q : ''}">
                    <button type="submit" class="search-button">🔍</button>
                </form>
            </div>
            
            <div class="header-actions">
                <% if (session.getAttribute("username") != null) { %>
                    <a href="${pageContext.request.contextPath}/upload" class="btn-upload">� Upload</a>
                    <span class="user-name"><%= session.getAttribute("username") %></span>
                    <button class="btn-logout" onclick="handleLogout()">Đăng xuất</button>
                <% } else { %>
                    <button class="btn-login" onclick="loginModal.open('login')">🔐 Đăng nhập</button>
                    <button class="btn-register" onclick="loginModal.open('register')">✨ Đăng ký</button>
                <% } %>
            </div>
        </div>
    </header>

    <%
        List<Video> trendingVideos = (List<Video>) request.getAttribute("trendingVideos");
        List<Video> popularVideos = (List<Video>) request.getAttribute("popularVideos");
        List<Video> recentVideos = (List<Video>) request.getAttribute("recentVideos");
        
        if (trendingVideos == null) trendingVideos = new java.util.ArrayList<>();
        if (popularVideos == null) popularVideos = new java.util.ArrayList<>();
        if (recentVideos == null) recentVideos = new java.util.ArrayList<>();
        
        boolean isEmpty = trendingVideos.isEmpty() && popularVideos.isEmpty() && recentVideos.isEmpty();
    %>

    <!-- Hero Banner -->
    <% if (!isEmpty) { %>
    <section class="hero-banner">
        <div class="hero-background"></div>
        <div class="hero-pattern"></div>
        <div class="hero-content">
            <h1 class="hero-title">Khám phá thế giới video</h1>
            <p class="hero-subtitle">Hàng ngàn video chất lượng cao đang chờ bạn khám phá. Xem, chia sẻ và tận hưởng trải nghiệm giải trí tuyệt vời.</p>
            <div class="hero-actions">
                <a href="#trending" class="btn-hero btn-hero-primary">▶ Khám phá ngay</a>
                <% if (session.getAttribute("username") == null) { %>
                <button class="btn-hero btn-hero-secondary" onclick="loginModal.open('register')">✨ Đăng ký ngay</button>
                <% } else { %>
                <a href="${pageContext.request.contextPath}/upload" class="btn-hero btn-hero-secondary">📤 Upload video</a>
                <% } %>
            </div>
        </div>
    </section>
    <% } %>

    <!-- Main Container -->
    <div class="main-container">
        
        <!-- Trending Section -->
        <% if (!trendingVideos.isEmpty()) { %>
        <section class="section" id="trending">
            <div class="section-header">
                <span class="section-icon">🔥</span>
                <h2 class="section-title">Video Thịnh Hành</h2>
            </div>
            
            <div class="trending-grid">
                <% 
                    int index = 1;
                    for (Video video : trendingVideos) {
                        if (index > 4) break;
                        String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                            ? video.getTitle() 
                            : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                        double rating = calculateRating(video);
                %>
                <div class="trending-card video-clickable" data-video-id="<%= video.getId() %>" data-video-title="<%= videoTitle.replace("\"", "&quot;") %>">
                    <div class="trending-number"><%= index %></div>
                    <div class="video-thumbnail">
                        <% if (video.getThumbnailPath() != null) { %>
                        <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                             alt="<%= videoTitle %>"
                             onerror="this.src='${pageContext.request.contextPath}/uploads/thumbnails/default-thumbnail.svg';">
                        <% } else { %>
                        <img src="${pageContext.request.contextPath}/uploads/thumbnails/default-thumbnail.svg" 
                             alt="<%= videoTitle %>">
                        <% } %>
                        <% if ("PROCESSING".equals(video.getStatus())) { %>
                        <div class="video-badge">Đang xử lý</div>
                        <% } %>
                        <div class="play-overlay">▶</div>
                    </div>
                    <div class="video-info">
                        <h3 class="video-title"><%= videoTitle %></h3>
                        <div class="video-meta">
                            <span class="video-rating">
                                <span>⭐</span>
                                <span><%= String.format("%.1f", rating) %></span>
                            </span>
                            <span>•</span>
                            <span><%= formatViews(video.getViews()) %> lượt xem</span>
                        </div>
                    </div>
                </div>
                <% 
                        index++;
                    } 
                %>
            </div>
        </section>
        <% } %>

        <!-- Popular Videos Section -->
        <% if (!popularVideos.isEmpty()) { %>
        <section class="section">
            <div class="section-header">
                <span class="section-icon">🏆</span>
                <h2 class="section-title">Video Phổ Biến</h2>
            </div>
            
            <div class="video-grid">
                <% for (Video video : popularVideos) {
                    if (video.getViews() <= 0) continue;
                    String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                        ? video.getTitle() 
                        : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                    double rating = calculateRating(video);
                %>
                <div class="video-card video-clickable" data-video-id="<%= video.getId() %>" data-video-title="<%= videoTitle.replace("\"", "&quot;") %>">
                    <div class="video-thumbnail">
                        <% if (video.getThumbnailPath() != null) { %>
                        <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                             alt="<%= videoTitle %>">
                        <% } else { %>
                        <div style="width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; background: var(--bg-dark); color: var(--text-secondary);">
                            No Thumbnail
                        </div>
                        <% } %>
                        <% if ("PROCESSING".equals(video.getStatus())) { %>
                        <div class="video-badge">Đang xử lý</div>
                        <% } %>
                        <div class="play-overlay">▶</div>
                    </div>
                    <div class="video-info">
                        <h3 class="video-title"><%= videoTitle %></h3>
                        <div class="video-meta">
                            <span class="video-rating">
                                <span>⭐</span>
                                <span><%= String.format("%.1f", rating) %></span>
                            </span>
                            <span>•</span>
                            <span><%= formatViews(video.getViews()) %> lượt xem</span>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </section>
        <% } %>

        <!-- Recent Videos Section -->
        <% if (!recentVideos.isEmpty()) { %>
        <section class="section">
            <div class="section-header">
                <span class="section-icon">🆕</span>
                <h2 class="section-title">Video Mới Cập Nhật</h2>
            </div>
            
            <div class="video-grid">
                <% for (Video video : recentVideos) {
                    String videoTitle = video.getTitle() != null && !video.getTitle().isEmpty() 
                        ? video.getTitle() 
                        : (video.getOriginalFilename() != null ? video.getOriginalFilename() : "Untitled");
                    double rating = calculateRating(video);
                    String timeAgo = video.getCreatedAt() != null ? getTimeAgo(video.getCreatedAt()) : "";
                %>
                <div class="video-card video-clickable" data-video-id="<%= video.getId() %>" data-video-title="<%= videoTitle.replace("\"", "&quot;") %>">
                    <div class="video-thumbnail">
                        <% if (video.getThumbnailPath() != null) { %>
                        <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                             alt="<%= videoTitle %>"
                             onerror="this.src='${pageContext.request.contextPath}/uploads/thumbnails/default-thumbnail.svg';">
                        <% } else { %>
                        <img src="${pageContext.request.contextPath}/uploads/thumbnails/default-thumbnail.svg" 
                             alt="<%= videoTitle %>">
                        <% } %>
                        <% if ("PROCESSING".equals(video.getStatus())) { %>
                        <div class="video-badge">Đang xử lý</div>
                        <% } %>
                        <div class="play-overlay">▶</div>
                    </div>
                    <div class="video-info">
                        <h3 class="video-title"><%= videoTitle %></h3>
                        <div class="video-meta">
                            <span class="video-rating">
                                <span>⭐</span>
                                <span><%= String.format("%.1f", rating) %></span>
                            </span>
                            <% if (!timeAgo.isEmpty()) { %>
                            <span>•</span>
                            <span><%= timeAgo %></span>
                            <% } %>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </section>
        <% } %>

        <!-- Empty State -->
        <% if (isEmpty) { %>
        <div class="empty-state">
            <div class="empty-icon">📹</div>
            <h2>Chưa có video nào</h2>
            <p>Hãy là người đầu tiên chia sẻ video của bạn!</p>
            <% if (session.getAttribute("username") != null) { %>
            <a href="${pageContext.request.contextPath}/upload" class="btn-hero btn-hero-primary">📤 Upload Video</a>
            <% } else { %>
            <button class="btn-hero btn-hero-primary" onclick="loginModal.open()">Đăng nhập để upload</button>
            <% } %>
        </div>
        <% } %>
    </div>

<%!
    private double calculateRating(com.video.model.Video video) {
        // Calculate rating from likes/dislikes
        int likes = video.getLikes() > 0 ? video.getLikes() : 0;
        int dislikes = video.getDislikes() > 0 ? video.getDislikes() : 0;
        int total = likes + dislikes;
        
        if (total == 0) {
            // Default rating if no interactions
            return 4.0 + (Math.random() * 1.0); // Random between 4.0-5.0
        }
        
        // Rating based on like ratio (0-5 scale)
        double likeRatio = (double) likes / total;
        return 3.0 + (likeRatio * 2.0); // Scale to 3.0-5.0
    }

    private String formatViews(int views) {
        if (views < 1000) return String.valueOf(views);
        if (views < 1000000) return String.format("%.1fK", views / 1000.0);
        return String.format("%.1fM", views / 1000000.0);
    }

    private String getTimeAgo(java.sql.Timestamp timestamp) {
        if (timestamp == null) return "";
        long diff = System.currentTimeMillis() - timestamp.getTime();
        long diffMins = diff / 60000;
        long diffHours = diff / 3600000;
        long diffDays = diff / 86400000;
        long diffWeeks = diffDays / 7;
        long diffMonths = diffDays / 30;
        long diffYears = diffDays / 365;

        if (diffMins < 1) return "vừa xong";
        if (diffMins < 60) return diffMins + " phút trước";
        if (diffHours < 24) return diffHours + " giờ trước";
        if (diffDays < 7) return diffDays + " ngày trước";
        if (diffWeeks < 4) return diffWeeks + " tuần trước";
        if (diffMonths < 12) return diffMonths + " tháng trước";
        return diffYears + " năm trước";
    }
%>

<!-- Video Details Modal -->
<div id="videoDetailsModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.8); z-index: 10000; overflow-y: auto; backdrop-filter: blur(10px);">
    <div style="max-width: 800px; margin: 50px auto; background: var(--card-bg); border-radius: 20px; padding: 40px; position: relative; border: 1px solid var(--border-color);">
        <button onclick="closeVideoDetails()" style="position: absolute; top: 20px; right: 20px; background: var(--danger); border: none; font-size: 24px; cursor: pointer; color: white; width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; transition: all 0.3s;">&times;</button>
        <div id="videoDetailsContent">
            <p style="text-align: center; color: var(--text-secondary);">Đang tải thông tin...</p>
        </div>
    </div>
</div>

<script>
    window.CONTEXT_PATH = '${pageContext.request.contextPath}';
    
    // Header scroll effect
    window.addEventListener('scroll', function() {
        const header = document.getElementById('mainHeader');
        if (window.scrollY > 50) {
            header.classList.add('scrolled');
        } else {
            header.classList.remove('scrolled');
        }
    });
    
    // Event delegation for video clicks
    document.addEventListener('DOMContentLoaded', function() {
        document.addEventListener('click', function(e) {
            const clickable = e.target.closest('.video-clickable');
            if (clickable) {
                const videoId = clickable.getAttribute('data-video-id');
                if (videoId) {
                    window.location.href = window.CONTEXT_PATH + '/watch?id=' + videoId;
                }
            }
        });
        
        // Smooth scroll for hero button
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) {
                    target.scrollIntoView({
                        behavior: 'smooth',
                        block: 'start'
                    });
                }
            });
        });
    });
    
    function closeVideoDetails() {
        document.getElementById('videoDetailsModal').style.display = 'none';
    }
    
    function escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }
    
    // Close modal when clicking outside
    document.getElementById('videoDetailsModal')?.addEventListener('click', function(e) {
        if (e.target === this) {
            closeVideoDetails();
        }
    });
    
    // Handle logout
    function handleLogout() {
        if (confirm('Bạn có chắc muốn đăng xuất?')) {
            window.location.href = '${pageContext.request.contextPath}/logout';
        }
    }
</script>
<!-- Video.js Scripts (load before video-player-modal) -->
<script src="https://vjs.zencdn.net/8.3.0/video.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/hls.js@latest"></script>
<script src="https://cdn.jsdelivr.net/npm/videojs-hls-quality-selector@1.0.0/dist/videojs-hls-quality-selector.min.js"></script>
<!-- Video Player Modal -->
<script src="${pageContext.request.contextPath}/js/video-player-modal.js"></script>
<!-- Login Modal Script -->
<script src="${pageContext.request.contextPath}/js/login-modal.js"></script>
<script>
    // Fix context path in login modal
    if (typeof loginModal !== 'undefined' && loginModal.handleSubmit) {
        const originalHandleSubmit = loginModal.handleSubmit;
        loginModal.handleSubmit = async function(event) {
            event.preventDefault();
            
            const username = document.getElementById('loginUsername').value.trim();
            const password = document.getElementById('loginPassword').value;
            const submitBtn = document.getElementById('loginSubmitBtn');
            const originalText = submitBtn.textContent;
            
            if (!username || !password) {
                this.showError('Vui lòng nhập đầy đủ thông tin');
                return;
            }
            
            submitBtn.disabled = true;
            submitBtn.textContent = 'Đang đăng nhập...';
            this.hideError();
            
            try {
                // Use URLSearchParams and ensure proper encoding
                const params = new URLSearchParams();
                params.append('username', username);
                params.append('password', password);
                
                const contextPath = '${pageContext.request.contextPath}';
                const requestBody = params.toString();
                
                console.log('Login attempt:', { 
                    contextPath, 
                    username, 
                    passwordLength: password.length,
                    url: contextPath + '/login',
                    body: requestBody
                });
                
                const response = await fetch(contextPath + '/login', {
                    method: 'POST',
                    headers: {
                        'X-Requested-With': 'XMLHttpRequest',
                        'Accept': 'application/json',
                        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                    },
                    body: requestBody
                });
                
                console.log('Response status:', response.status);
                console.log('Response headers:', response.headers);
                
                const responseText = await response.text();
                console.log('Response text:', responseText);
                
                let data;
                try {
                    data = JSON.parse(responseText);
                } catch (e) {
                    console.error('JSON parse error:', e, 'Response:', responseText);
                    throw new Error('Invalid JSON response from server: ' + responseText.substring(0, 100));
                }
                
                if (data.success) {
                    this.close();
                    this.updateHeader(data.user);
                    this.showSuccess('Đăng nhập thành công!');
                    setTimeout(() => {
                        window.location.reload();
                    }, 500);
                } else {
                    this.showError(data.message || 'Đăng nhập thất bại');
                    submitBtn.disabled = false;
                    submitBtn.textContent = originalText;
                }
            } catch (error) {
                console.error('Login error:', error);
                this.showError('Lỗi kết nối. Vui lòng thử lại.');
                submitBtn.disabled = false;
                submitBtn.textContent = originalText;
            }
        };
        
        // Update header function
        loginModal.updateHeader = function(user) {
            const userActions = document.querySelector('.user-actions');
            if (userActions && user) {
                const contextPath = '${pageContext.request.contextPath}';
                userActions.innerHTML = `
                    <a href="\${contextPath}/upload" class="btn-upload">📤 Upload</a>
                    <span class="user-name">\${user.username}</span>
                    <a href="\${contextPath}/logout" class="btn-logout" onclick="event.preventDefault(); handleLogout();">Đăng xuất</a>
                `;
            }
        };
    }
    
    // Handle logout
    function handleLogout() {
        if (confirm('Bạn có chắc muốn đăng xuất?')) {
            window.location.href = '${pageContext.request.contextPath}/logout';
        }
    }
</script>

</body>
</html>

