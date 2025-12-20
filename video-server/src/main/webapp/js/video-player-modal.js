/**
 * Video Player Modal - Reusable video player for homepage and admin
 */

class VideoPlayerModal {
    constructor() {
        this.modal = null;
        this.player = null;
        this.init();
    }

    init() {
        // Create modal HTML
        const modalHTML = `
            <div id="videoPlayerModal" class="video-player-modal" style="display: none;">
                <div class="video-player-modal-overlay" onclick="videoPlayerModal.close()"></div>
                <div class="video-player-modal-content">
                    <div class="video-player-modal-header">
                        <h2 id="videoPlayerTitle">Video Player</h2>
                        <button class="video-player-modal-close" onclick="videoPlayerModal.close()">&times;</button>
                    </div>
                    <div class="video-player-modal-body">
                        <div id="videoPlayerContainer" class="video-player-container">
                            <!-- Video.js Player -->
                            <video id="modalVideoPlayer" class="video-js vjs-default-skin vjs-big-play-centered" 
                                   controls preload="auto" width="100%" height="auto" data-setup='{"fluid": true, "responsive": true}'>
                                <p class="vjs-no-js">
                                    To view this video please enable JavaScript, and consider upgrading to a web browser that
                                    <a href="https://videojs.com/html5-video-support/" target="_blank">supports HTML5 video</a>.
                                </p>
                            </video>
                        </div>
                        <!-- Video Details Section -->
                        <div id="videoPlayerDetails" class="video-player-details" style="margin-top: 20px; padding: 20px; background: #f5f5f5; border-radius: 8px;">
                            <div id="videoDetailsContent">
                                <p style="color: #999; text-align: center;">Đang tải thông tin video...</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        `;
        
        // Append to body
        document.body.insertAdjacentHTML('beforeend', modalHTML);
        this.modal = document.getElementById('videoPlayerModal');
        
        // Load Video.js scripts if not already loaded
        this.loadVideoJS();
    }

    loadVideoJS() {
        if (document.querySelector('link[href*="video-js.css"]')) {
            // Already loaded
            return;
        }
        
        // Load CSS
        const cssLink = document.createElement('link');
        cssLink.rel = 'stylesheet';
        cssLink.href = 'https://vjs.zencdn.net/8.3.0/video-js.css';
        document.head.appendChild(cssLink);
        
        // Load JS
        const jsScript = document.createElement('script');
        jsScript.src = 'https://vjs.zencdn.net/8.3.0/video.min.js';
        jsScript.onload = () => {
            // Load HLS.js
            const hlsScript = document.createElement('script');
            hlsScript.src = 'https://cdn.jsdelivr.net/npm/hls.js@latest';
            hlsScript.onload = () => {
                // Load quality selector
                const qualityScript = document.createElement('script');
                qualityScript.src = 'https://cdn.jsdelivr.net/npm/videojs-hls-quality-selector@1.0.0/dist/videojs-hls-quality-selector.min.js';
                document.body.appendChild(qualityScript);
            };
            document.body.appendChild(hlsScript);
        };
        document.body.appendChild(jsScript);
    }

    open(videoId, videoTitle = '') {
        if (!this.modal) {
            this.init();
        }
        
        // Set title
        const titleEl = document.getElementById('videoPlayerTitle');
        if (titleEl) {
            titleEl.textContent = videoTitle || 'Video Player';
        }
        
        // Show modal
        this.modal.style.display = 'flex';
        document.body.style.overflow = 'hidden';
        
        // Initialize player after a short delay to ensure DOM is ready
        setTimeout(() => {
            this.loadVideo(videoId);
        }, 100);
    }

    close() {
        if (this.modal) {
            this.modal.style.display = 'none';
            document.body.style.overflow = '';
            
            // Destroy player
            if (this.player) {
                try {
                    this.player.dispose();
                    this.player = null;
                } catch (e) {
                    console.error('Error disposing player:', e);
                }
            }
        }
    }

    async loadVideo(videoId) {
        const contextPath = window.CONTEXT_PATH || '';
        const container = document.getElementById('videoPlayerContainer');
        const videoEl = document.getElementById('modalVideoPlayer');
        
        if (!videoEl || !container) {
            console.error('Video player elements not found');
            return;
        }
        
        // Load video details (author, description)
        this.loadVideoDetails(videoId);
        
        // Check for HLS master playlist
        const hlsMasterUrl = contextPath + '/hls?videoId=' + videoId + '&file=master.m3u8';
        
        try {
            // Try to fetch HLS master playlist
            const hlsResponse = await fetch(hlsMasterUrl, { method: 'HEAD' });
            
            if (hlsResponse.ok) {
                // HLS available - use Video.js
                this.initVideoJS(videoEl, hlsMasterUrl);
            } else {
                // Fallback to MP4
                const mp4Url = contextPath + '/stream?file=uploads/processed/360p/video_' + videoId + '_360p.mp4';
                this.initVideoJS(videoEl, mp4Url, 'video/mp4');
            }
        } catch (error) {
            console.error('Error checking HLS:', error);
            // Fallback to MP4
            const mp4Url = contextPath + '/stream?file=uploads/processed/360p/video_' + videoId + '_360p.mp4';
            this.initVideoJS(videoEl, mp4Url, 'video/mp4');
        }
    }

    async loadVideoDetails(videoId) {
        const contextPath = window.CONTEXT_PATH || '';
        const detailsEl = document.getElementById('videoDetailsContent');
        
        if (!detailsEl) return;
        
        try {
            // Fetch video details from watch page (it has all the info)
            const response = await fetch(contextPath + '/watch?id=' + videoId);
            const html = await response.text();
            
            // Parse HTML to extract video info (simple approach)
            // Better: create API endpoint /api/video-details?id=X
            const parser = new DOMParser();
            const doc = parser.parseFromString(html, 'text/html');
            
            // Try to get video info from page
            const videoTitle = doc.querySelector('h1, .video-title')?.textContent || '';
            const videoDescription = doc.querySelector('.video-description, .description')?.textContent || '';
            const videoAuthor = doc.querySelector('.video-author, .author, .owner')?.textContent || '';
            
            // If not found, try API approach
            if (!videoTitle && !videoDescription) {
                // Redirect to watch page for full details
                detailsEl.innerHTML = `
                    <div style="text-align: center;">
                        <p><strong>Xem chi tiết video:</strong></p>
                        <a href="${contextPath}/watch?id=${videoId}" target="_blank" 
                           style="display: inline-block; padding: 10px 20px; background: #667eea; color: white; 
                                  text-decoration: none; border-radius: 5px; margin-top: 10px;">
                            Xem chi tiết →
                        </a>
                    </div>
                `;
                return;
            }
            
            // Display video details
            let detailsHTML = '';
            if (videoTitle) {
                detailsHTML += `<h3 style="margin: 0 0 10px 0;">${videoTitle}</h3>`;
            }
            if (videoAuthor) {
                detailsHTML += `<p style="margin: 5px 0; color: #667eea;"><strong>Tác giả:</strong> ${videoAuthor}</p>`;
            }
            if (videoDescription) {
                detailsHTML += `<p style="margin: 10px 0; color: #666; line-height: 1.6;">${videoDescription}</p>`;
            }
            if (!detailsHTML) {
                detailsHTML = '<p style="color: #999;">Không có thông tin chi tiết</p>';
            }
            
            detailsEl.innerHTML = detailsHTML;
        } catch (error) {
            console.error('Error loading video details:', error);
            detailsEl.innerHTML = `
                <p style="color: #999;">Không thể tải thông tin video. 
                <a href="${contextPath}/watch?id=${videoId}" target="_blank">Xem chi tiết →</a></p>
            `;
        }
    }

    initVideoJS(videoEl, src, type = 'application/x-mpegURL') {
        // Destroy existing player
        if (this.player) {
            try {
                this.player.dispose();
            } catch (e) {
                console.error('Error disposing old player:', e);
            }
        }
        
        // Initialize Video.js
        this.player = videojs(videoEl, {
            fluid: true,
            responsive: true,
            controls: true,
            preload: 'auto',
            html5: {
                vhs: {
                    overrideNative: true
                },
                nativeVideoTracks: false,
                nativeAudioTracks: false,
                nativeTextTracks: false
            }
        });
        
        // Set source
        this.player.src({
            src: src,
            type: type
        });
        
        // Enable HLS quality selector if HLS
        if (type === 'application/x-mpegURL' && typeof this.player.hlsQualitySelector === 'function') {
            this.player.hlsQualitySelector({
                displayCurrentQuality: true
            });
        }
        
        // Handle errors
        this.player.on('error', () => {
            console.error('Video.js error:', this.player.error());
            // Try MP4 fallback
            if (type === 'application/x-mpegURL') {
                const contextPath = window.CONTEXT_PATH || '';
                const videoId = src.match(/videoId=(\d+)/)?.[1];
                if (videoId) {
                    const mp4Url = contextPath + '/stream?file=uploads/processed/360p/video_' + videoId + '_360p.mp4';
                    this.player.src({
                        src: mp4Url,
                        type: 'video/mp4'
                    });
                }
            }
        });
        
        // Ready event
        this.player.ready(() => {
            console.log('Video.js player ready');
        });
    }
}

// Initialize global instance
let videoPlayerModal;
document.addEventListener('DOMContentLoaded', () => {
    videoPlayerModal = new VideoPlayerModal();
});

// Helper function to open video player
function openVideoPlayer(videoId, videoTitle = '') {
    if (videoPlayerModal) {
        videoPlayerModal.open(videoId, videoTitle);
    } else {
        // Fallback: redirect to watch page
        const contextPath = window.CONTEXT_PATH || '';
        window.location.href = contextPath + '/watch?id=' + videoId;
    }
}

