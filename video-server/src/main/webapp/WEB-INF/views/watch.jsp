<!-- ============================================ -->
<!-- watch.jsp - Public Video Watch Page -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.video.model.Video" %>
<!DOCTYPE html>
<html>
<head>
    <title>Watch Video</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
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

        .watch-container {
            max-width: 1280px;
            margin: 0 auto;
            padding: 20px;
        }

        .watch-container.theater-mode {
            max-width: 100%;
            padding: 0;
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
            background: rgba(28, 28, 28, 0.95);
            border-radius: 8px;
            padding: 10px;
            min-width: 200px;
            display: none;
            backdrop-filter: blur(10px);
        }

        .settings-dropdown.show {
            display: block;
        }

        .settings-option {
            padding: 10px;
            cursor: pointer;
            border-radius: 5px;
            font-size: 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .settings-option:hover {
            background: rgba(255,255,255,0.1);
        }

        .settings-option.active {
            color: #ff0000;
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
    </style>
    <script>
        let currentQuality = '360';
        let currentSpeed = 1.0;

        document.addEventListener('DOMContentLoaded', function() {
            const video = document.getElementById('videoPlayer');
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
            playPauseBtn.addEventListener('click', togglePlay);
            video.addEventListener('click', togglePlay);

            function togglePlay() {
                if (video.paused) {
                    video.play();
                } else {
                    video.pause();
                }
            }

            video.addEventListener('play', () => {
                playPauseBtn.innerHTML = '⏸';
            });

            video.addEventListener('pause', () => {
                playPauseBtn.innerHTML = '▶';
            });

            // Progress Bar
            video.addEventListener('timeupdate', updateProgress);
            progressBar.addEventListener('click', seek);

            function updateProgress() {
                const percent = (video.currentTime / video.duration) * 100;
                progressFilled.style.width = percent + '%';
                currentTimeEl.textContent = formatTime(video.currentTime);
                if (video.duration) {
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
                    return `${h}:${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
                }
                return `${m}:${s.toString().padStart(2, '0')}`;
            }

            // Volume
            volumeBtn.addEventListener('click', toggleMute);
            volumeSlider.addEventListener('click', changeVolume);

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
                volumeFilled.style.width = (video.muted ? 0 : video.volume * 100) + '%';
                if (video.muted || video.volume === 0) {
                    volumeBtn.innerHTML = '🔇';
                } else if (video.volume < 0.5) {
                    volumeBtn.innerHTML = '🔉';
                } else {
                    volumeBtn.innerHTML = '🔊';
                }
            }

            video.addEventListener('volumechange', updateVolumeIcon);

            // Fullscreen
            fullscreenBtn.addEventListener('click', toggleFullscreen);

            function toggleFullscreen() {
                if (!document.fullscreenElement) {
                    video.parentElement.requestFullscreen();
                } else {
                    document.exitFullscreen();
                }
            }

            document.addEventListener('fullscreenchange', () => {
                fullscreenBtn.innerHTML = document.fullscreenElement ? '⛶' : '⛶';
            });

            // Settings Menu
            settingsBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                settingsDropdown.classList.toggle('show');
            });

            document.addEventListener('click', () => {
                settingsDropdown.classList.remove('show');
            });

            // Theater Mode
            theaterBtn.addEventListener('click', toggleTheaterMode);

            function toggleTheaterMode() {
                document.querySelector('.watch-container').classList.toggle('theater-mode');
                theaterBtn.classList.toggle('active');
            }

            // Loading Spinner
            video.addEventListener('waiting', () => {
                loadingSpinner.classList.add('show');
            });

            video.addEventListener('canplay', () => {
                loadingSpinner.classList.remove('show');
            });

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
        });

        function changeQuality(quality) {
            const video = document.getElementById('videoPlayer');
            const currentTime = video.currentTime;
            const isPlaying = !video.paused;

            currentQuality = quality;
            video.src = '${pageContext.request.contextPath}/stream?file=uploads/processed/' + quality + 'p/video_<%= video != null ? video.getId() : "" %>_' + quality + 'p.mp4';
            video.currentTime = currentTime;

            // Update active button
            document.querySelectorAll('.settings-option').forEach(opt => {
                opt.classList.remove('active');
            });
            event.target.classList.add('active');

            if (isPlaying) {
                video.play();
            }

            document.getElementById('settingsDropdown').classList.remove('show');
        }

        function changeSpeed(speed) {
            const video = document.getElementById('videoPlayer');
            video.playbackRate = speed;
            currentSpeed = speed;

            // Update active button
            document.querySelectorAll('.settings-option').forEach(opt => {
                opt.classList.remove('active');
            });
            event.target.classList.add('active');

            document.getElementById('settingsDropdown').classList.remove('show');
        }

        function copyShareLink() {
            const input = document.getElementById('shareLink');
            input.select();
            document.execCommand('copy');

            const btn = event.target;
            const originalText = btn.textContent;
            btn.textContent = '✓ Copied!';
            setTimeout(() => {
                btn.textContent = originalText;
            }, 2000);
        }
    </script>
</head>
<body>
<%
    Video video = (Video) request.getAttribute("video");
    if (video == null) {
%>
    <div class="container">
        <p>Video not found</p>
    </div>
<%
    } else {
%>
<div class="watch-container">
    <div class="video-player-wrapper">
        <video id="videoPlayer">
            <source src="${pageContext.request.contextPath}/stream?file=uploads/processed/360p/video_<%= video.getId() %>_360p.mp4" type="video/mp4">
            Your browser does not support the video tag.
        </video>

        <!-- Loading Spinner -->
        <div id="loadingSpinner" class="loading-spinner"></div>

        <!-- Custom Controls -->
        <div class="custom-controls">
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
                        <div style="padding: 5px 10px; font-weight: bold; border-bottom: 1px solid rgba(255,255,255,0.1); margin-bottom: 5px;">Quality</div>
                        <div class="settings-option" onclick="changeQuality('144')">
                            <span>144p</span>
                            <span>Low</span>
                        </div>
                        <div class="settings-option active" onclick="changeQuality('360')">
                            <span>360p</span>
                            <span>Standard</span>
                        </div>
                        <div class="settings-option" onclick="changeQuality('720')">
                            <span>720p</span>
                            <span>HD</span>
                        </div>

                        <div style="padding: 5px 10px; font-weight: bold; border-bottom: 1px solid rgba(255,255,255,0.1); margin: 10px 0 5px;">Playback Speed</div>
                        <div class="settings-option" onclick="changeSpeed(0.5)">
                            <span>0.5x</span>
                        </div>
                        <div class="settings-option" onclick="changeSpeed(0.75)">
                            <span>0.75x</span>
                        </div>
                        <div class="settings-option active" onclick="changeSpeed(1.0)">
                            <span>Normal</span>
                        </div>
                        <div class="settings-option" onclick="changeSpeed(1.25)">
                            <span>1.25x</span>
                        </div>
                        <div class="settings-option" onclick="changeSpeed(1.5)">
                            <span>1.5x</span>
                        </div>
                        <div class="settings-option" onclick="changeSpeed(2.0)">
                            <span>2x</span>
                        </div>
                    </div>
                </div>

                <button id="fullscreenBtn" class="control-btn" title="Fullscreen (F)">⛶</button>
            </div>
        </div>
    </div>

    <div class="video-details">
        <h1><%= video.getOriginalFilename() %></h1>

        <div class="video-meta">
            <strong>Size:</strong> <%= String.format("%.2f MB", video.getFileSize() / 1024.0 / 1024.0) %> |
            <strong>Uploaded:</strong> <%= video.getCreatedAt() %> |
            <strong>Status:</strong> <%= video.getStatus() %>
        </div>

        <div class="action-buttons">
            <button class="action-btn" onclick="document.getElementById('shareSection').scrollIntoView({behavior: 'smooth'})">
                <span>🔗</span>
                <span>Share</span>
            </button>
            <button class="action-btn" onclick="window.location.href='${pageContext.request.contextPath}/videos'">
                <span>📋</span>
                <span>My Videos</span>
            </button>
        </div>

        <div id="shareSection" class="share-section">
            <h3>📤 Share this video</h3>
            <div class="share-link">
                <input type="text" id="shareLink" readonly
                       value="<%= request.getRequestURL() %>?v=<%= video.getId() %>">
                <button onclick="copyShareLink()">Copy Link</button>
            </div>
        </div>

        <!-- Keyboard Shortcuts Help -->
        <div style="margin-top: 20px; padding: 15px; background: rgba(255,255,255,0.05); border-radius: 8px; font-size: 13px; color: #aaa;">
            <strong style="color: #fff;">⌨️ Keyboard Shortcuts:</strong><br>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 8px; margin-top: 10px;">
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">Space</kbd> Play/Pause</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">←/→</kbd> Seek ±5s</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">↑/↓</kbd> Volume</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">F</kbd> Fullscreen</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">M</kbd> Mute</div>
                <div><kbd style="background: rgba(255,255,255,0.1); padding: 2px 6px; border-radius: 3px;">T</kbd> Theater Mode</div>
            </div>
        </div>
    </div>
</div>

<% } %>
</body>
</html>
