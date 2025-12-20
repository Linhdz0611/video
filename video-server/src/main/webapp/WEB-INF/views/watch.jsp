<!-- ============================================ -->
<!-- watch.jsp - Modern Video Watch Page -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.video.model.Video" %>
<%
    Video video = (Video) request.getAttribute("video");
    String videoTitleJS = video != null && video.getTitle() != null ? 
        video.getTitle().replace("\\", "\\\\").replace("'", "\\'").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "\\r") : "";
    String videoThumbJS = video != null && video.getThumbnailPath() != null ? 
        video.getThumbnailPath() : "";
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= video != null ? video.getTitle() : "Video Player" %> - Video Player</title>
    <!-- Video.js CSS -->
    <link href="https://vjs.zencdn.net/8.3.0/video-js.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="${pageContext.request.contextPath}/js/video-player-enhanced.js"></script>
    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 0;
            background: #0f0f0f;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        /* Improved Loading State */
        .loading-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.8);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            z-index: 100;
        }

        .loading-spinner {
            border: 4px solid rgba(255,255,255,0.1);
            border-top: 4px solid #4A90E2;
            border-radius: 50%;
            width: 50px;
            height: 50px;
            animation: spin 1s linear infinite;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .loading-text {
            color: #fff;
            margin-top: 15px;
            font-size: 14px;
        }

        /* Playback position indicator */
        .watched-progress {
            position: absolute;
            bottom: 0;
            left: 0;
            height: 4px;
            background: #4A90E2;
            transition: width 0.3s;
        }

        .watch-container {
            max-width: 1280px;
            margin: 0 auto;
            padding: 20px;
            display: grid;
            grid-template-columns: 1fr 350px;
            gap: 20px;
        }

        .watch-container.theater-mode {
            max-width: 100%;
            padding: 0;
            grid-template-columns: 1fr;
        }
        
        .main-content {
            min-width: 0;
        }
        
        .sidebar {
            position: sticky;
            top: 20px;
            align-self: start;
            max-height: calc(100vh - 40px);
            overflow-y: auto;
        }
        
        .watch-container.theater-mode .sidebar {
            display: none;
        }
        
        /* Related Videos Sidebar */
        .related-videos {
            background: #1f1f1f;
            border-radius: 12px;
            padding: 15px;
            color: #fff;
        }
        
        .related-videos h3 {
            margin: 0 0 15px 0;
            font-size: 16px;
            color: #fff;
            border-bottom: 1px solid #333;
            padding-bottom: 10px;
        }
        
        .related-video-item {
            display: flex;
            gap: 10px;
            margin-bottom: 15px;
            cursor: pointer;
            transition: background 0.2s;
            padding: 8px;
            border-radius: 8px;
            text-decoration: none;
            color: inherit;
        }
        
        .related-video-item:hover {
            background: rgba(255,255,255,0.1);
        }
        
        .related-video-thumb {
            position: relative;
            width: 120px;
            height: 68px;
            flex-shrink: 0;
            background: #000;
            border-radius: 6px;
            overflow: hidden;
        }
        
        .related-video-thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .related-video-duration {
            position: absolute;
            bottom: 4px;
            right: 4px;
            background: rgba(0,0,0,0.8);
            color: #fff;
            padding: 2px 6px;
            border-radius: 3px;
            font-size: 11px;
            font-weight: bold;
        }
        
        .related-video-info {
            flex: 1;
            min-width: 0;
        }
        
        .related-video-title {
            font-size: 13px;
            font-weight: 500;
            margin: 0 0 5px 0;
            color: #fff;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            line-clamp: 2;
            -webkit-box-orient: vertical;
            line-height: 1.4;
        }
        
        .related-video-meta {
            font-size: 12px;
            color: #aaa;
        }

        .video-player-wrapper {
            position: relative;
            background: #000;
            border-radius: 12px;
            overflow: hidden;
            margin-bottom: 20px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.5);
        }

        .watch-container.theater-mode .video-player-wrapper {
            border-radius: 0;
            margin-bottom: 0;
        }

        .video-player-wrapper video {
            width: 100%;
            height: auto;
            display: block;
        }

        /* Custom Video Controls */
        .custom-controls {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: linear-gradient(to top, rgba(0,0,0,0.9), transparent);
            padding: 40px 15px 15px;
            opacity: 0;
            transition: opacity 0.3s;
        }

        .video-player-wrapper:hover .custom-controls,
        .custom-controls.show {
            opacity: 1;
        }

        .progress-bar {
            width: 100%;
            height: 5px;
            background: rgba(255,255,255,0.3);
            border-radius: 3px;
            cursor: pointer;
            margin-bottom: 10px;
            position: relative;
        }

        .progress-bar:hover {
            height: 7px;
        }

        .progress-filled {
            height: 100%;
            background: #ff0000;
            border-radius: 3px;
            position: relative;
        }

        .progress-filled::after {
            content: '';
            position: absolute;
            right: -6px;
            top: 50%;
            transform: translateY(-50%);
            width: 12px;
            height: 12px;
            background: #ff0000;
            border-radius: 50%;
            opacity: 0;
            transition: opacity 0.2s;
        }

        .progress-bar:hover .progress-filled::after {
            opacity: 1;
        }

        .controls-row {
            display: flex;
            align-items: center;
            gap: 10px;
            color: white;
        }

        .control-btn {
            background: none;
            border: none;
            color: white;
            font-size: 20px;
            cursor: pointer;
            padding: 5px 10px;
            transition: transform 0.2s;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .control-btn:hover {
            transform: scale(1.1);
        }

        .time-display {
            font-size: 13px;
            color: #fff;
            min-width: 100px;
        }

        .volume-control {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .volume-slider {
            width: 0;
            height: 3px;
            background: rgba(255,255,255,0.3);
            border-radius: 3px;
            cursor: pointer;
            transition: width 0.3s;
            overflow: hidden;
        }

        .volume-control:hover .volume-slider {
            width: 60px;
        }

        .volume-filled {
            height: 100%;
            background: white;
            border-radius: 3px;
        }

        .spacer {
            flex: 1;
        }

        .settings-menu {
            position: relative;
        }

        .settings-dropdown {
            position: absolute;
            bottom: 40px;
            right: 0;
            background: rgba(28, 28, 28, 0.98);
            border-radius: 8px;
            padding: 8px 0;
            min-width: 220px;
            max-width: 280px;
            display: none;
            backdrop-filter: blur(10px);
            box-shadow: 0 4px 20px rgba(0,0,0,0.5);
            border: 1px solid rgba(255,255,255,0.1);
            max-height: 400px;
            overflow-y: auto;
            animation: slideUp 0.2s ease-out;
        }
        
        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .settings-dropdown.show {
            display: block;
        }
        
        .settings-dropdown::-webkit-scrollbar {
            width: 8px;
        }
        
        .settings-dropdown::-webkit-scrollbar-track {
            background: rgba(255,255,255,0.05);
            border-radius: 4px;
        }
        
        .settings-dropdown::-webkit-scrollbar-thumb {
            background: rgba(255,255,255,0.2);
            border-radius: 4px;
        }
        
        .settings-dropdown::-webkit-scrollbar-thumb:hover {
            background: rgba(255,255,255,0.3);
        }

        .settings-option {
            padding: 10px 16px;
            cursor: pointer;
            font-size: 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            transition: background 0.15s ease;
            color: #fff;
        }

        .settings-option:hover {
            background: rgba(74, 144, 226, 0.15);
        }

        .settings-option.active {
            background: rgba(74, 144, 226, 0.25);
            color: #4A90E2;
            font-weight: 600;
        }
        
        .settings-option.active::after {
            content: '✓';
            color: #4A90E2;
            font-weight: bold;
            margin-left: 10px;
        }

        .video-details {
            background: #1f1f1f;
            padding: 20px;
            border-radius: 12px;
            color: #fff;
        }

        .watch-container.theater-mode .video-details {
            max-width: 1280px;
            margin: 20px auto;
        }

        .video-details h1 {
            margin: 0 0 15px 0;
            color: #fff;
            font-size: 20px;
            font-weight: 600;
        }

        .video-meta {
            color: #aaa;
            font-size: 14px;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px solid #333;
        }

        .action-buttons {
            display: flex;
            gap: 10px;
            margin: 15px 0;
            flex-wrap: wrap;
        }

        .action-btn {
            padding: 10px 20px;
            background: rgba(255,255,255,0.1);
            color: white;
            border: none;
            border-radius: 20px;
            cursor: pointer;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s;
        }

        .action-btn:hover {
            background: rgba(255,255,255,0.2);
        }

        .action-btn.active {
            background: #ff0000;
        }

        .share-section {
            margin-top: 20px;
            padding: 15px;
            background: rgba(255,255,255,0.05);
            border-radius: 8px;
        }

        .share-section h3 {
            margin-top: 0;
            color: #fff;
            font-size: 16px;
        }

        .share-link {
            display: flex;
            gap: 10px;
            align-items: center;
        }

        .share-link input {
            flex: 1;
            padding: 10px;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            border-radius: 5px;
            font-family: monospace;
            font-size: 12px;
            color: #fff;
        }

        .share-link button {
            padding: 10px 20px;
            background: #ff0000;
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            transition: background 0.3s;
        }

        .share-link button:hover {
            background: #cc0000;
        }

        /* Loading Spinner */
        .loading-spinner {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 50px;
            height: 50px;
            border: 5px solid rgba(255,255,255,0.3);
            border-top-color: #ff0000;
            border-radius: 50%;
            animation: spin 1s linear infinite;
            display: none;
        }

        .loading-spinner.show {
            display: block;
        }

        @keyframes spin {
            to { transform: translate(-50%, -50%) rotate(360deg); }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .watch-container {
                padding: 0;
            }

            .video-player-wrapper {
                border-radius: 0;
            }

            .video-details {
                border-radius: 0;
            }

            .control-btn {
                font-size: 16px;
                padding: 5px;
            }

            .time-display {
                font-size: 11px;
                min-width: 80px;
            }
        }
        
        /* Video.js Custom Styling - YouTube-like */
        .video-js {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        .video-js .vjs-big-play-button {
            background-color: rgba(74, 144, 226, 0.9);
            border: none;
            border-radius: 50%;
            width: 80px;
            height: 80px;
            line-height: 80px;
            font-size: 50px;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            transition: all 0.3s;
        }
        
        .video-js:hover .vjs-big-play-button,
        .video-js .vjs-big-play-button:hover {
            background-color: rgba(74, 144, 226, 1);
            transform: translate(-50%, -50%) scale(1.1);
        }
        
        .video-js .vjs-control-bar {
            background: linear-gradient(to top, rgba(0,0,0,0.9), rgba(0,0,0,0.6), transparent);
            height: 70px;
            padding: 10px 15px;
        }
        
        .video-js .vjs-progress-control {
            position: absolute;
            top: -8px;
            left: 0;
            right: 0;
            width: 100%;
            height: 8px;
        }
        
        .video-js .vjs-progress-holder {
            height: 5px;
            margin: 0;
        }
        
        .video-js:hover .vjs-progress-holder {
            height: 8px;
        }
        
        .video-js .vjs-play-progress {
            background-color: #4A90E2;
        }
        
        .video-js .vjs-play-progress:before {
            display: none;
        }
        
        .video-js .vjs-load-progress {
            background: rgba(255,255,255,0.3);
        }
        
        .video-js .vjs-slider {
            background-color: rgba(255,255,255,0.2);
        }
        
        .video-js .vjs-volume-panel {
            order: 5;
        }
        
        .video-js .vjs-current-time,
        .video-js .vjs-duration,
        .video-js .vjs-time-divider {
            display: block;
            padding: 0;
        }
        
        .video-js .vjs-remaining-time {
            display: none;
        }
        
        /* Quality selector button styling */
        .vjs-quality-selector .vjs-menu-button {
            font-family: inherit;
        }
        
        .vjs-quality-selector .vjs-menu {
            background-color: rgba(28, 28, 28, 0.95);
            backdrop-filter: blur(10px);
        }
        
        .vjs-quality-selector .vjs-menu-item {
            padding: 8px 12px;
            font-size: 14px;
        }
        
        .vjs-quality-selector .vjs-menu-item:hover {
            background-color: rgba(74, 144, 226, 0.2);
        }
        
        .vjs-quality-selector .vjs-menu-item.vjs-selected {
            background-color: rgba(74, 144, 226, 0.3);
            color: #4A90E2;
        }
        
        /* Playback rate menu */
        .vjs-playback-rate .vjs-menu {
            background-color: rgba(28, 28, 28, 0.95);
            backdrop-filter: blur(10px);
        }
        
        .vjs-playback-rate .vjs-menu-item {
            padding: 8px 12px;
            font-size: 14px;
        }
        
        .vjs-playback-rate .vjs-menu-item:hover {
            background-color: rgba(74, 144, 226, 0.2);
        }
        
        .vjs-playback-rate .vjs-menu-item.vjs-selected {
            background-color: rgba(74, 144, 226, 0.3);
            color: #4A90E2;
        }
        
        /* Hide default controls that we don't need */
        .video-js .vjs-picture-in-picture-control {
            order: 8;
        }
        
        .video-js .vjs-fullscreen-control {
            order: 9;
        }
    </style>
    <!-- Video.js + HLS.js + Quality Selector -->
    <script src="https://vjs.zencdn.net/8.3.0/video.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/hls.js@latest"></script>
    <script src="https://cdn.jsdelivr.net/npm/videojs-hls-quality-selector@1.0.0/dist/videojs-hls-quality-selector.min.js"></script>
    <!-- Custom HLS setup script -->
    <script src="${pageContext.request.contextPath}/js/videojs-hls-setup.js"></script>
    <%
        // Prepare video data for JavaScript (outside script tag)
        // Note: video variable will be declared later in body section
        Video videoForJS = (Video) request.getAttribute("video");
        int jsVideoId = 0;
        String defaultQuality = request.getParameter("quality");
        if (defaultQuality == null || defaultQuality.isEmpty()) {
            defaultQuality = "480p"; // Default to 480p when viewing from View button
        }
        if (videoForJS != null && videoForJS.getId() > 0) {
            jsVideoId = videoForJS.getId();
        }
    %>
    <!-- Pass video ID and default quality to JavaScript via data attribute -->
    <div id="video-data" data-video-id="<%= jsVideoId %>" data-default-quality="<%= defaultQuality %>" style="display:none;"></div>
    
    <script>
        let currentSpeed = 1.0;
        let videojsPlayer = null;
        
        function toggleTheaterMode() {
            const container = document.querySelector('.watch-container');
            if (container) {
                container.classList.toggle('theater-mode');
                // Save preference
                localStorage.setItem('theaterMode', container.classList.contains('theater-mode'));
            }
        }
        
        function handleVideoKeyboard(e, player) {
            // Prevent if typing in input
            if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;
            
            const key = e.key.toLowerCase();
            
            switch(key) {
                case ' ':
                case 'k':
                    e.preventDefault();
                    if (player.paused()) {
                        player.play();
                    } else {
                        player.pause();
                    }
                    break;
                case 'j':
                    e.preventDefault();
                    player.currentTime(Math.max(0, player.currentTime() - 10));
                    showSeekIndicator('-10s');
                    break;
                case 'l':
                    e.preventDefault();
                    player.currentTime(Math.min(player.duration(), player.currentTime() + 10));
                    showSeekIndicator('+10s');
                    break;
                case 'arrowleft':
                    e.preventDefault();
                    player.currentTime(Math.max(0, player.currentTime() - 5));
                    break;
                case 'arrowright':
                    e.preventDefault();
                    player.currentTime(Math.min(player.duration(), player.currentTime() + 5));
                    break;
                case 'arrowup':
                    e.preventDefault();
                    player.volume(Math.min(1, player.volume() + 0.05));
                    break;
                case 'arrowdown':
                    e.preventDefault();
                    player.volume(Math.max(0, player.volume() - 0.05));
                    break;
                case 'm':
                    e.preventDefault();
                    player.muted(!player.muted());
                    break;
                case 'f':
                    e.preventDefault();
                    if (player.isFullscreen()) {
                        player.exitFullscreen();
                    } else {
                        player.requestFullscreen();
                    }
                    break;
                case 't':
                    e.preventDefault();
                    toggleTheaterMode();
                    break;
                case 'i':
                    e.preventDefault();
                    if (document.pictureInPictureElement) {
                        document.exitPictureInPicture();
                    } else if (player.el().querySelector('video').requestPictureInPicture) {
                        player.el().querySelector('video').requestPictureInPicture();
                    }
                    break;
                case '0':
                case 'home':
                    e.preventDefault();
                    player.currentTime(0);
                    break;
                case 'end':
                    e.preventDefault();
                    player.currentTime(player.duration());
                    break;
                case '<':
                case ',':
                    e.preventDefault();
                    const slower = Math.max(0.25, player.playbackRate() - 0.25);
                    player.playbackRate(slower);
                    showSpeedIndicator(slower + 'x');
                    break;
                case '>':
                case '.':
                    e.preventDefault();
                    const faster = Math.min(2, player.playbackRate() + 0.25);
                    player.playbackRate(faster);
                    showSpeedIndicator(faster + 'x');
                    break;
                default:
                    // Number keys 1-9 jump to 10%-90%
                    if (key >= '1' && key <= '9') {
                        e.preventDefault();
                        const percent = parseInt(key) / 10;
                        player.currentTime(player.duration() * percent);
                    }
                    break;
            }
        }
        
        function showSeekIndicator(text) {
            let indicator = document.getElementById('seekIndicator');
            if (!indicator) {
                indicator = document.createElement('div');
                indicator.id = 'seekIndicator';
                indicator.style.cssText = 'position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); background: rgba(0,0,0,0.8); color: white; padding: 15px 25px; border-radius: 8px; font-size: 24px; z-index: 1000; pointer-events: none;';
                document.querySelector('.video-player-wrapper').appendChild(indicator);
            }
            indicator.textContent = text;
            indicator.style.display = 'block';
            clearTimeout(indicator.timeout);
            indicator.timeout = setTimeout(() => {
                indicator.style.display = 'none';
            }, 500);
        }
        
        function showSpeedIndicator(text) {
            let indicator = document.getElementById('speedIndicator');
            if (!indicator) {
                indicator = document.createElement('div');
                indicator.id = 'speedIndicator';
                indicator.style.cssText = 'position: absolute; top: 20px; right: 20px; background: rgba(0,0,0,0.8); color: white; padding: 10px 20px; border-radius: 8px; font-size: 18px; z-index: 1000; pointer-events: none;';
                document.querySelector('.video-player-wrapper').appendChild(indicator);
            }
            indicator.textContent = 'Speed: ' + text;
            indicator.style.display = 'block';
            clearTimeout(indicator.timeout);
            indicator.timeout = setTimeout(() => {
                indicator.style.display = 'none';
            }, 1000);
        }

        document.addEventListener('DOMContentLoaded', function() {
            // Restore theater mode preference
            const theaterMode = localStorage.getItem('theaterMode') === 'true';
            if (theaterMode) {
                document.querySelector('.watch-container')?.classList.add('theater-mode');
            }
            
            // Get video ID and default quality from data attribute
            const videoDataEl = document.getElementById('video-data');
            const videoId = videoDataEl ? parseInt(videoDataEl.getAttribute('data-video-id')) || 0 : 0;
            const defaultQuality = videoDataEl ? videoDataEl.getAttribute('data-default-quality') || '480p' : '480p';
            const contextPath = '${pageContext.request.contextPath}';
            
            if (videoId === 0) {
                console.error('Video ID is 0, cannot load video');
                return;
            }
            
            console.log('Loading video:', videoId, 'with quality:', defaultQuality);
            const hlsMasterUrl = contextPath + '/hls?videoId=' + videoId + '&file=master.m3u8';
            
            // Check if HLS master playlist exists
            fetch(hlsMasterUrl, { method: 'HEAD' })
                .then(response => {
                    if (response.ok) {
                        console.log('HLS available, using Video.js player');
                        // Use Video.js with HLS Quality Selector
                        initVideoJSPlayer(videoId, contextPath, hlsMasterUrl, defaultQuality);
                    } else {
                        // Fallback to MP4 with custom player
                        console.log('HLS not available (status:', response.status, '), using MP4 fallback');
                        initMP4Fallback(videoId, contextPath, defaultQuality);
                    }
                })
                .catch(error => {
                    console.warn('HLS check failed, using MP4 fallback:', error);
                    initMP4Fallback(videoId, contextPath, defaultQuality);
                });
        });
        
        function initVideoJSPlayer(videoId, contextPath, hlsMasterUrl, defaultQuality) {
            // Hide fallback player and custom controls
            const fallback = document.getElementById('videoPlayerFallback');
            if (fallback) fallback.style.display = 'none';
            const customControls = document.getElementById('customControls');
            if (customControls) customControls.style.display = 'none';
            
            // Show main video player
            const mainPlayer = document.getElementById('videoPlayer');
            if (mainPlayer) mainPlayer.style.display = 'block';
            
            // Initialize Video.js player
            videojsPlayer = videojs('videoPlayer', {
                controls: true,
                responsive: true,
                fluid: true,
                playbackRates: [0.25, 0.5, 0.75, 1, 1.25, 1.5, 1.75, 2],
                html5: {
                    vhs: {
                        overrideNative: true,
                        enableLowInitialPlaylist: true,
                        smoothQualityChange: true,
                        useBandwidthFromLocalStorage: true
                    }
                },
                controlBar: {
                    children: [
                        'playToggle',
                        'currentTimeDisplay',
                        'timeDivider',
                        'durationDisplay',
                        'progressControl',
                        'volumePanel',
                        'qualitySelector',
                        'playbackRateMenuButton',
                        'pictureInPictureToggle',
                        'fullscreenToggle'
                    ]
                }
            }, function() {
                // Player ready
                console.log('Video.js player ready');
                
                // Enable HLS Quality Selector with auto mode
                if (typeof videojsPlayer.hlsQualitySelector === 'function') {
                    videojsPlayer.hlsQualitySelector({
                        displayCurrentQuality: true,
                        placementIndex: 1
                    });
                    console.log('HLS Quality Selector enabled');
                } else {
                    console.warn('HLS Quality Selector plugin not loaded');
                }
                
                // Load HLS source
                videojsPlayer.src({
                    src: hlsMasterUrl,
                    type: 'application/x-mpegURL'
                });
                
                // Add custom theater mode button
                const theaterButton = videojsPlayer.controlBar.addChild('button', {
                    className: 'vjs-theater-button vjs-control vjs-button',
                    clickHandler: function() {
                        toggleTheaterMode();
                    }
                });
                theaterButton.el().innerHTML = '<i class="fas fa-tv" title="Theater Mode (T)"></i>';
                theaterButton.el().style.order = '7';
                
                // Enable keyboard shortcuts
                videojsPlayer.on('keydown', function(e) {
                    handleVideoKeyboard(e, videojsPlayer);
                });
                
                // Initialize enhanced features
                enhanceVideoJSPlayer(videojsPlayer, videoId);
            });
            
            // Store globally
            window.videojsPlayer = videojsPlayer;
        }
        
        function initMP4Fallback(videoId, contextPath, defaultQuality) {
            console.log('Setting up MP4 fallback for video:', videoId);
            
            // Hide Video.js player
            const videojsEl = document.getElementById('videoPlayer');
            if (videojsEl) {
                videojsEl.style.display = 'none';
                // Destroy Video.js if initialized
                if (videojsPlayer) {
                    videojsPlayer.dispose();
                    videojsPlayer = null;
                }
            }
            
            // Show fallback MP4 player and custom controls
            const fallback = document.getElementById('videoPlayerFallback');
            const customControls = document.getElementById('customControls');
            if (fallback && customControls) {
                fallback.style.display = 'block';
                customControls.style.display = 'block';
                
                // Set MP4 source with default quality (480p or specified)
                const quality = defaultQuality || '480p';
                const mp4Url = contextPath + '/stream?file=uploads/processed/' + quality + '/video_' + videoId + '_' + quality + '.mp4';
                fallback.src = mp4Url;
                console.log('MP4 fallback URL:', mp4Url, 'with quality:', quality);
                
                // Get video element reference
                const video = fallback;
                
                // Load custom player script if available
                if (typeof VideoPlayerController !== 'undefined') {
                    playerController = new VideoPlayerController(videoId, contextPath);
                }
                
                // Setup controls
                const playPauseBtn = document.getElementById('playPauseBtn');
                const progressBar = document.getElementById('progressBar');
                const progressFilled = document.getElementById('progressFilled');
                const currentTimeEl = document.getElementById('currentTime');
                const durationEl = document.getElementById('duration');
                const volumeBtn = document.getElementById('volumeBtn');
                const volumeSlider = document.getElementById('volumeSlider');
                const volumeFilled = document.getElementById('volumeFilled');
                const fullscreenBtn = document.getElementById('fullscreenBtn');
                const settingsBtn = document.getElementById('settingsBtn');
                const settingsDropdown = document.getElementById('settingsDropdown');
                const theaterBtn = document.getElementById('theaterBtn');
                const loadingSpinner = document.getElementById('loadingSpinner');

                // Play/Pause
                if (playPauseBtn) {
                    playPauseBtn.addEventListener('click', togglePlay);
                }
                video.addEventListener('click', togglePlay);

                function togglePlay() {
                    if (video.paused) {
                        video.play();
                    } else {
                        video.pause();
                    }
                }

                video.addEventListener('play', () => {
                    if (playPauseBtn) playPauseBtn.innerHTML = '⏸';
                });

                video.addEventListener('pause', () => {
                    if (playPauseBtn) playPauseBtn.innerHTML = '▶';
                });

                // Progress Bar
                if (progressBar) {
                    video.addEventListener('timeupdate', updateProgress);
                    progressBar.addEventListener('click', seek);
                }

                function updateProgress() {
                    const percent = (video.currentTime / video.duration) * 100;
                    if (progressFilled) progressFilled.style.width = percent + '%';
                    if (currentTimeEl) currentTimeEl.textContent = formatTime(video.currentTime);
                    if (video.duration && durationEl) {
                        durationEl.textContent = formatTime(video.duration);
                    }
                }

                function seek(e) {
                    const rect = progressBar.getBoundingClientRect();
                    const percent = (e.clientX - rect.left) / rect.width;
                    video.currentTime = percent * video.duration;
                }

                function formatTime(seconds) {
                    const h = Math.floor(seconds / 3600);
                    const m = Math.floor((seconds % 3600) / 60);
                    const s = Math.floor(seconds % 60);
                    if (h > 0) {
                        return h + ':' + m.toString().padStart(2, '0') + ':' + s.toString().padStart(2, '0');
                    }
                    return m + ':' + s.toString().padStart(2, '0');
                }

                // Volume
                if (volumeBtn) volumeBtn.addEventListener('click', toggleMute);
                if (volumeSlider) volumeSlider.addEventListener('click', changeVolume);

                function toggleMute() {
                    video.muted = !video.muted;
                    updateVolumeIcon();
                }

                function changeVolume(e) {
                    const rect = volumeSlider.getBoundingClientRect();
                    const percent = (e.clientX - rect.left) / rect.width;
                    video.volume = Math.max(0, Math.min(1, percent));
                    video.muted = false;
                    updateVolumeIcon();
                }

                function updateVolumeIcon() {
                    if (volumeFilled) volumeFilled.style.width = (video.muted ? 0 : video.volume * 100) + '%';
                    if (volumeBtn) {
                        if (video.muted || video.volume === 0) {
                            volumeBtn.innerHTML = '🔇';
                        } else if (video.volume < 0.5) {
                            volumeBtn.innerHTML = '🔉';
                        } else {
                            volumeBtn.innerHTML = '🔊';
                        }
                    }
                }

                video.addEventListener('volumechange', updateVolumeIcon);

                // Fullscreen
                if (fullscreenBtn) {
                    fullscreenBtn.addEventListener('click', toggleFullscreen);
                }

                function toggleFullscreen() {
                    if (!document.fullscreenElement) {
                        video.parentElement.requestFullscreen();
                    } else {
                        document.exitFullscreen();
                    }
                }

                document.addEventListener('fullscreenchange', () => {
                    if (fullscreenBtn) fullscreenBtn.innerHTML = document.fullscreenElement ? '⛶' : '⛶';
                });

                // Settings Menu
                if (settingsBtn && settingsDropdown) {
                    settingsBtn.addEventListener('click', (e) => {
                        e.stopPropagation();
                        settingsDropdown.classList.toggle('show');
                    });

                    document.addEventListener('click', () => {
                        settingsDropdown.classList.remove('show');
                    });
                }

                // Theater Mode
                if (theaterBtn) {
                    theaterBtn.addEventListener('click', toggleTheaterMode);
                }

                function toggleTheaterMode() {
                    const container = document.querySelector('.watch-container');
                    if (container) container.classList.toggle('theater-mode');
                    if (theaterBtn) theaterBtn.classList.toggle('active');
                }

                // Loading Spinner
                if (loadingSpinner) {
                    video.addEventListener('waiting', () => {
                        loadingSpinner.classList.add('show');
                    });

                    video.addEventListener('canplay', () => {
                        loadingSpinner.classList.remove('show');
                    });
                }

                // Keyboard Shortcuts
                document.addEventListener('keydown', (e) => {
                    if (e.target.tagName === 'INPUT') return;

                    switch(e.key) {
                        case ' ':
                        case 'k':
                            e.preventDefault();
                            togglePlay();
                            break;
                        case 'ArrowLeft':
                            video.currentTime -= 5;
                            break;
                        case 'ArrowRight':
                            video.currentTime += 5;
                            break;
                        case 'ArrowUp':
                            e.preventDefault();
                            video.volume = Math.min(1, video.volume + 0.1);
                            break;
                        case 'ArrowDown':
                            e.preventDefault();
                            video.volume = Math.max(0, video.volume - 0.1);
                            break;
                        case 'f':
                            toggleFullscreen();
                            break;
                        case 'm':
                            toggleMute();
                            break;
                        case 't':
                            toggleTheaterMode();
                            break;
                    }
                });
                
                // Initialize enhanced features
                if (typeof KeyboardShortcuts !== 'undefined') {
                    KeyboardShortcuts.init(video);
                }
                
                if (typeof SeekPreview !== 'undefined' && progressBar) {
                    const thumbnail = '<%= video.getThumbnailPath() != null ? request.getContextPath() + "/" + video.getThumbnailPath() : "" %>';
                    SeekPreview.init(progressBar, video, thumbnail);
                }
                
                // Save watch position every 5 seconds
                const videoId = '<%= video.getId() %>';
                if (typeof VideoMemory !== 'undefined') {
                    setInterval(() => {
                        if (!video.paused && !video.ended) {
                            VideoMemory.savePosition(videoId, video.currentTime, video.duration);
                        }
                    }, 5000);
                    
                    // Clear position when video ends
                    video.addEventListener('ended', () => {
                        VideoMemory.clearPosition(videoId);
                    });
                    
                    // Restore position on load
                    video.addEventListener('loadedmetadata', () => {
                        const savedTime = VideoMemory.loadPosition(videoId);
                        if (savedTime > 0) {
                            const minutes = Math.floor(savedTime / 60);
                            const seconds = Math.floor(savedTime % 60).toString().padStart(2, '0');
                            const confirmResume = confirm('Tiếp tục xem từ ' + minutes + ':' + seconds + '?');
                            if (confirmResume) {
                                video.currentTime = savedTime;
                            }
                        }
                    });
                }
                
                // Add to watch history
                if (typeof WatchHistory !== 'undefined') {
                    const videoTitle = '<%= videoTitleJS %>';
                    const videoThumb = '<%= videoThumbJS %>';
                    WatchHistory.add(videoId, videoTitle, videoThumb);
                }
            }
        }
        
        // Initialize enhanced features for Video.js player
        function enhanceVideoJSPlayer(player, videoId) {
            const videoEl = player.el().querySelector('video');
            if (!videoEl) return;
            
            // Save position
            if (typeof VideoMemory !== 'undefined') {
                setInterval(() => {
                    if (!player.paused() && !player.ended()) {
                        VideoMemory.savePosition(videoId, player.currentTime(), player.duration());
                    }
                }, 5000);
                
                player.on('ended', () => {
                    VideoMemory.clearPosition(videoId);
                });
                
                player.on('loadedmetadata', () => {
                    const savedTime = VideoMemory.loadPosition(videoId);
                    if (savedTime > 0) {
                        const minutes = Math.floor(savedTime / 60);
                        const seconds = Math.floor(savedTime % 60).toString().padStart(2, '0');
                        const confirmResume = confirm('Tiếp tục xem từ ' + minutes + ':' + seconds + '?');
                        if (confirmResume) {
                            player.currentTime(savedTime);
                        }
                    }
                });
            }
            
            // Enhanced keyboard shortcuts
            if (typeof KeyboardShortcuts !== 'undefined') {
                KeyboardShortcuts.init(videoEl);
            }
            
            // Add to watch history
            if (typeof WatchHistory !== 'undefined') {
                const videoTitle = '<%= videoTitleJS %>';
                const videoThumb = '<%= videoThumbJS %>';
                WatchHistory.add(videoId, videoTitle, videoThumb);
            }
        }

        // Quality change is now handled by playerController
        // This function is kept for backward compatibility
        function changeQuality(quality) {
            if (playerController) {
                playerController.setQuality(quality + 'p');
            }
        }
        
        // Update auto quality indicator
        setInterval(() => {
            if (playerController && playerController.qualityMode === 'auto') {
                const current = playerController.getCurrentPlayingQuality();
                const indicator = document.getElementById('auto-quality-indicator');
                if (indicator && current) {
                    indicator.textContent = 'Auto (' + current + ')';
                }
            }
        }, 2000);

        function changeSpeed(speed, targetElement) {
            const video = document.getElementById('videoPlayer') || document.getElementById('videoPlayerFallback');
            if (video) {
                video.playbackRate = speed;
                currentSpeed = speed;
            }

            // Update active button
            document.querySelectorAll('.settings-option').forEach(opt => {
                opt.classList.remove('active');
            });
            if (targetElement) {
                targetElement.classList.add('active');
            }

            const settingsDropdown = document.getElementById('settingsDropdown');
            if (settingsDropdown) {
                settingsDropdown.classList.remove('show');
            }
        }

        function copyShareLink() {
            const input = document.getElementById('shareLink');
            input.select();
            document.execCommand('copy');

            const btn = event.target;
            const originalText = btn.textContent;
            btn.textContent = '✓ Đã sao chép!';
            setTimeout(() => {
                btn.textContent = originalText;
            }, 2000);
        }
        
        // Load related videos
        function loadRelatedVideos(videoId) {
            const contextPath = '<%= request.getContextPath() %>';
            fetch(contextPath + '/api/related-videos?videoId=' + videoId + '&limit=10')
                .then(response => response.json())
                .then(data => {
                    const container = document.getElementById('relatedVideosContainer');
                    if (!container) return;
                    
                    if (data.videos && data.videos.length > 0) {
                        container.innerHTML = data.videos.map(v => 
                            '<a href="<%= request.getContextPath() %>/watch?v=' + v.id + '" class="related-video-item">' +
                                '<div class="related-video-thumb">' +
                                    '<img src="<%= request.getContextPath() %>/' + v.thumbnail + '" ' +
                                         'onerror="this.style.display=\'none\'" ' +
                                         'alt="' + v.title + '">' +
                                    '<div class="related-video-duration">' + formatDuration(v.duration) + '</div>' +
                                '</div>' +
                                '<div class="related-video-info">' +
                                    '<div class="related-video-title">' + v.title + '</div>' +
                                    '<div class="related-video-meta">' + v.views + ' lượt xem</div>' +
                                '</div>' +
                            '</a>'
                        ).join('');
                    } else {
                        container.innerHTML = '<p style="color: #aaa; text-align: center;">Không có video liên quan</p>';
                    }
                })
                .catch(err => {
                    console.error('Failed to load related videos:', err);
                });
        }
        
        function formatDuration(seconds) {
            if (!seconds || seconds <= 0) return '0:00';
            const h = Math.floor(seconds / 3600);
            const m = Math.floor((seconds % 3600) / 60);
            const s = Math.floor(seconds % 60);
            if (h > 0) {
                return h + ':' + m.toString().padStart(2, '0') + ':' + s.toString().padStart(2, '0');
            }
            return m + ':' + s.toString().padStart(2, '0');
        }
    </script>
</head>
<body>
<%
    if (video == null) {
%>
    <div class="container">
        <p>Không tìm thấy video</p>
    </div>
<%
    } else {
%>
<div class="watch-container" id="watchContainer">
    <div class="main-content">
    <div class="video-player-wrapper">
        <!-- Video.js Player with HLS Quality Selector -->
        <video id="videoPlayer" class="video-js vjs-default-skin vjs-big-play-centered" 
               controls preload="auto" width="100%" height="auto" data-setup='{"fluid": true, "responsive": true}'>
            <p class="vjs-no-js">
                Để xem video này, vui lòng bật JavaScript và nâng cấp trình duyệt hỗ trợ
                <a href="https://videojs.com/html5-video-support/" target="_blank">HTML5 video</a>.
            </p>
        </video>
        
        <!-- Fallback for browsers without HLS support -->
        <video id="videoPlayerFallback" style="display: none;" controls preload="auto" width="100%">
            <source src="${pageContext.request.contextPath}/stream?file=uploads/processed/480p/video_<%= video.getId() %>_480p.mp4" type="video/mp4">
            <source src="${pageContext.request.contextPath}/stream?file=uploads/processed/360p/video_<%= video.getId() %>_360p.mp4" type="video/mp4">
            Your browser does not support the video tag.
        </video>

        <!-- Loading Spinner -->
        <div id="loadingSpinner" class="loading-spinner"></div>

        <!-- Custom Controls (only shown for MP4 fallback) -->
        <div class="custom-controls" id="customControls" style="display: none;">
            <!-- Progress Bar -->
            <div id="progressBar" class="progress-bar">
                <div id="progressFilled" class="progress-filled"></div>
            </div>

            <!-- Control Buttons -->
            <div class="controls-row">
                <button id="playPauseBtn" class="control-btn">▶</button>

                <div class="volume-control">
                    <button id="volumeBtn" class="control-btn">🔊</button>
                    <div id="volumeSlider" class="volume-slider">
                        <div id="volumeFilled" class="volume-filled" style="width: 100%"></div>
                    </div>
                </div>

                <span id="currentTime" class="time-display">0:00</span>
                <span class="time-display">/</span>
                <span id="durationEl" class="time-display">0:00</span>

                <div class="spacer"></div>

                <button id="theaterBtn" class="control-btn" title="Theater Mode (T)">🎬</button>

                <div class="settings-menu">
                    <button id="settingsBtn" class="control-btn" title="Settings">⚙️</button>
                    <div id="settingsDropdown" class="settings-dropdown">
                        <div style="padding: 5px 10px; font-weight: bold; border-bottom: 1px solid rgba(255,255,255,0.1); margin-bottom: 5px; color: #4A90E2;">
                            <i class="fas fa-cog"></i> Cài đặt
                        </div>
                        <div style="padding: 5px 10px; font-size: 12px; color: #aaa; margin-bottom: 5px;">Chất lượng</div>
                        <div class="settings-option quality-option active btn-set-quality" data-quality="auto">
                            <span><i class="fas fa-magic"></i> Tự động</span>
                            <span id="auto-quality-indicator" style="color: #4A90E2; font-size: 12px;">Auto</span>
                        </div>
                        <div class="settings-option quality-option btn-set-quality" data-quality="1080p">
                            <span>1080p</span>
                            <span style="color: #888; font-size: 12px;">Full HD</span>
                        </div>
                        <div class="settings-option quality-option btn-set-quality" data-quality="720p">
                            <span>720p</span>
                            <span style="color: #888; font-size: 12px;">HD</span>
                        </div>
                        <div class="settings-option quality-option btn-set-quality" data-quality="480p">
                            <span>480p</span>
                            <span style="color: #888; font-size: 12px;">SD</span>
                        </div>
                        <div class="settings-option quality-option btn-set-quality" data-quality="360p">
                            <span>360p</span>
                        </div>
                        <div class="settings-option quality-option btn-set-quality" data-quality="240p">
                            <span>240p</span>
                        </div>
                        <div class="settings-option quality-option btn-set-quality" data-quality="144p">
                            <span>144p</span>
                        </div>

                        <div style="padding: 5px 10px; font-size: 12px; color: #aaa; margin: 10px 0 5px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 10px;">Tốc độ phát</div>
                        <div class="settings-option btn-change-speed" data-speed="0.25">
                            <span>0.25x</span>
                        </div>
                        <div class="settings-option btn-change-speed" data-speed="0.5">
                            <span>0.5x</span>
                        </div>
                        <div class="settings-option btn-change-speed" data-speed="0.75">
                            <span>0.75x</span>
                        </div>
                        <div class="settings-option active btn-change-speed" data-speed="1.0">
                            <span>Bình thường</span>
                            <span style="color: #4A90E2;">✓</span>
                        </div>
                        <div class="settings-option btn-change-speed" data-speed="1.25">
                            <span>1.25x</span>
                        </div>
                        <div class="settings-option btn-change-speed" data-speed="1.5">
                            <span>1.5x</span>
                        </div>
                        <div class="settings-option btn-change-speed" data-speed="1.75">
                            <span>1.75x</span>
                        </div>
                        <div class="settings-option btn-change-speed" data-speed="2.0">
                            <span>2x</span>
                        </div>
                    </div>
                </div>

                <button id="fullscreenBtn" class="control-btn" title="Fullscreen (F)">⛶</button>
            </div>
        </div>
    </div>

    <!-- Loading Overlay -->
    <div class="loading-overlay" id="loadingOverlay" style="display:none;">
        <div class="loading-spinner"></div>
        <div class="loading-text">Đang tải video...</div>
    </div>

    <div class="video-details">
        <h1><%= video.getTitle() != null && !video.getTitle().isEmpty() ? video.getTitle() : video.getOriginalFilename() %></h1>

        <!-- Video Metadata Section (like veoh.com) -->
        <div style="background: rgba(255,255,255,0.05); padding: 20px; border-radius: 8px; margin: 20px 0;">
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; color: #fff;">
                <div>
                    <div style="color: #aaa; font-size: 12px; margin-bottom: 5px;">Maker:</div>
                    <div style="font-weight: bold;">
                        <% 
                            String ownerName = video.getOwnerUsername() != null ? video.getOwnerUsername() : 
                                             (video.getOwnerDisplayName() != null ? video.getOwnerDisplayName() : "Unknown");
                        %>
                        <a href="#" style="color: #4A90E2; text-decoration: underline;"><%= ownerName %></a>
                    </div>
                </div>
                <div>
                    <div style="color: #aaa; font-size: 12px; margin-bottom: 5px;">Listing date:</div>
                    <div style="font-weight: bold;">
                        <%= video.getCreatedAt() != null ? 
                            new java.text.SimpleDateFormat("dd-MM-yyyy").format(video.getCreatedAt()) : 
                            "N/A" %>
                    </div>
                </div>
                <div>
                    <div style="color: #aaa; font-size: 12px; margin-bottom: 5px;">Duration:</div>
                    <div style="font-weight: bold;">
                        <% 
                            int duration = video != null ? video.getDuration() : 0;
                            if (duration > 0) {
                                int hours = duration / 3600;
                                int minutes = (duration % 3600) / 60;
                                int seconds = duration % 60;
                                if (hours > 0) {
                                    out.print(String.format("%02d:%02d:%02d", hours, minutes, seconds));
                                } else {
                                    out.print(String.format("%02d:%02d", minutes, seconds));
                                }
                            } else {
                                out.print("N/A");
                            }
                        %>
                    </div>
                </div>
                <div>
                    <div style="color: #aaa; font-size: 12px; margin-bottom: 5px;">Product no:</div>
                    <div style="font-weight: bold;">#<%= video.getId() %></div>
                </div>
                <div>
                    <div style="color: #aaa; font-size: 12px; margin-bottom: 5px;">Tag:</div>
                    <div style="font-weight: bold;">
                        <% 
                            String tags = video.getTags();
                            if (tags != null && !tags.isEmpty()) {
                                String[] tagArray = tags.split(",");
                                for (int i = 0; i < tagArray.length; i++) {
                                    String tag = tagArray[i].trim();
                                    if (!tag.isEmpty()) {
                        %>
                        <a href="${pageContext.request.contextPath}/home?category=<%= java.net.URLEncoder.encode(tag, "UTF-8") %>" 
                           style="color: #4A90E2; text-decoration: underline; margin-right: 8px;">
                            <%= tag %>
                        </a>
                        <%
                                    }
                                }
                            } else {
                                out.print("N/A");
                            }
                        %>
                    </div>
                </div>
            </div>
        </div>

        <!-- Video Description -->
        <% if (video.getDescription() != null && !video.getDescription().trim().isEmpty()) { %>
        <div style="margin: 20px 0; padding: 15px; background: rgba(255,255,255,0.05); border-radius: 8px;">
            <h3 style="color: #fff; margin: 0 0 10px 0; font-size: 16px;">Mô tả:</h3>
            <p style="color: #ccc; line-height: 1.6; white-space: pre-wrap; margin: 0;"><%= video.getDescription() %></p>
        </div>
        <% } %>

        <!-- Video Statistics -->
        <div style="display: flex; gap: 20px; margin: 20px 0; padding: 15px; background: rgba(255,255,255,0.05); border-radius: 8px;">
            <div>
                <span style="color: #aaa; font-size: 14px;">👁️ Views:</span>
                <strong style="color: #fff; margin-left: 5px;"><%= video.getViews() > 0 ? video.getViews() : 0 %></strong>
            </div>
            <div>
                <span style="color: #aaa; font-size: 14px;">👍 Likes:</span>
                <strong style="color: #fff; margin-left: 5px;"><%= video.getLikes() > 0 ? video.getLikes() : 0 %></strong>
            </div>
            <div>
                <span style="color: #aaa; font-size: 14px;">📁 Category:</span>
                <strong style="color: #fff; margin-left: 5px;">
                    <%= video.getCategory() != null && !video.getCategory().isEmpty() ? video.getCategory() : "General" %>
                </strong>
            </div>
            <div>
                <span style="color: #aaa; font-size: 14px;">📦 Size:</span>
                <strong style="color: #fff; margin-left: 5px;"><%= String.format("%.2f MB", video.getFileSize() / 1024.0 / 1024.0) %></strong>
            </div>
        </div>

        <div class="action-buttons">
            <button class="action-btn btn-scroll-share">
                <span>🔗</span>
                <span>Share</span>
            </button>
            <% if (session.getAttribute("userId") != null && 
                  (session.getAttribute("userId").equals(video.getOwnerId()) || "ADMIN".equals(session.getAttribute("role")))) { %>
            <a class="action-btn" href="${pageContext.request.contextPath}/edit-video?id=<%= video.getId() %>" style="text-decoration: none;">
                <span>✏️</span>
                <span>Edit</span>
            </a>
            <% } %>
            <a class="action-btn" href="${pageContext.request.contextPath}/videos" style="text-decoration: none;">
                <span>📋</span>
                <span>My Videos</span>
            </a>
        </div>

        <div id="shareSection" class="share-section">
            <h3>📤 Share this video</h3>
            <div class="share-link">
                <input type="text" id="shareLink" readonly
                       value="${pageContext.request.requestURL}?v=<%= video.getId() %>">
                <button onclick="copyShareLink()">Copy Link</button>
            </div>
        </div>

        <!-- Keyboard Shortcuts Help -->
        <div style="margin-top: 20px; padding: 15px; background: rgba(255,255,255,0.05); border-radius: 8px; font-size: 13px; color: #aaa;">
            <strong style="color: #fff;">⌨️ Phím tắt:</strong><br>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 8px; margin-top: 10px;">
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">Space/K</kbd> Phát/Tạm dừng</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">J</kbd> Lùi 10 giây</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">L</kbd> Tới 10 giây</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">←/→</kbd> Tua ±5 giây</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">↑/↓</kbd> Âm lượng</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">F</kbd> Toàn màn hình</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">M</kbd> Tắt tiếng</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">T</kbd> Chế độ rạp</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">I</kbd> Picture-in-Picture</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">1-9</kbd> Chuyển đến 10%-90%</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">0/Home</kbd> Về đầu video</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">&lt;/&gt;</kbd> Tốc độ phát</div>
            </div>
        </div>
    </div>
    </div>
    
    <!-- Sidebar with Related Videos -->
    <div class="sidebar">
        <div class="related-videos">
            <h3>📺 Video liên quan</h3>
            <div id="relatedVideosContainer">
                <p style="color: #aaa; text-align: center;">Đang tải...</p>
            </div>
        </div>
    </div>
</div>

<script>
    // Load related videos when page loads
    document.addEventListener('DOMContentLoaded', function() {
        const videoId = '<%= video.getId() %>';
        loadRelatedVideos(videoId);
        
        // Add event listener for share button
        const shareButton = document.querySelector('.btn-scroll-share');
        const shareSection = document.getElementById('shareSection');
        
        if (shareButton && shareSection) {
            shareButton.addEventListener('click', function(e) {
                e.preventDefault();
                shareSection.scrollIntoView({ 
                    behavior: 'smooth', 
                    block: 'nearest' 
                });
                
                // Optional: Highlight the share section briefly
                shareSection.style.transition = 'background 0.3s';
                shareSection.style.background = 'rgba(74, 144, 226, 0.2)';
                setTimeout(function() {
                    shareSection.style.background = '';
                }, 1000);
            });
        }
    });
</script>

<% } %>
</body>
</html>
