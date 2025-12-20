/**
 * Enhanced Video Player with Auto Quality Selection
 * Adaptive bitrate streaming based on network conditions
 */

class VideoPlayerController {
    constructor(videoId, baseUrl) {
        this.videoId = videoId;
        this.baseUrl = baseUrl;
        this.video = document.getElementById('videoPlayer');
        this.currentQuality = 'auto';
        this.qualityMode = 'auto'; // 'auto' or 'manual'
        this.availableQualities = ['144p', '240p', '360p', '480p', '720p', '1080p'];
        this.qualityBitrates = {
            '144p': 300,
            '240p': 500,
            '360p': 800,
            '480p': 1500,
            '720p': 2500,
            '1080p': 5000
        };
        
        this.bandwidthMonitor = new BandwidthMonitor();
        this.init();
    }

    init() {
        // Start with auto quality
        this.setQualityMode('auto');
        
        // Monitor network conditions
        this.bandwidthMonitor.start();
        
        // Listen to video events
        this.video.addEventListener('loadstart', () => this.onLoadStart());
        this.video.addEventListener('canplay', () => this.onCanPlay());
        this.video.addEventListener('waiting', () => this.onWaiting());
        this.video.addEventListener('stalled', () => this.onStalled());
        this.video.addEventListener('error', () => this.onError());
        
        // Periodic quality check (every 10 seconds)
        setInterval(() => this.checkAndAdjustQuality(), 10000);
    }

    setQualityMode(mode) {
        this.qualityMode = mode;
        
        if (mode === 'auto') {
            this.currentQuality = 'auto';
            this.selectOptimalQuality();
        } else {
            // Manual mode - keep current quality
            if (this.currentQuality === 'auto') {
                this.currentQuality = '360p'; // Default fallback
            }
        }
        
        this.updateQualityUI();
    }

    setQuality(quality) {
        if (quality === 'auto') {
            this.setQualityMode('auto');
            return;
        }
        
        this.qualityMode = 'manual';
        this.currentQuality = quality;
        this.loadQuality(quality);
        this.updateQualityUI();
    }

    selectOptimalQuality() {
        if (this.qualityMode !== 'auto') return;
        
        const bandwidth = this.bandwidthMonitor.getAverageBandwidth();
        const optimalQuality = this.getOptimalQuality(bandwidth);
        
        if (optimalQuality !== this.getCurrentPlayingQuality()) {
            console.log(`Auto-switching to ${optimalQuality} (bandwidth: ${bandwidth.toFixed(0)} kbps)`);
            this.loadQuality(optimalQuality);
        }
    }

    getOptimalQuality(bandwidth) {
        // Bandwidth in kbps
        // Add 20% buffer for safety
        const safeBandwidth = bandwidth * 0.8;
        
        if (safeBandwidth >= 5000) return '1080p';
        if (safeBandwidth >= 2500) return '720p';
        if (safeBandwidth >= 1500) return '480p';
        if (safeBandwidth >= 800) return '360p';
        if (safeBandwidth >= 500) return '240p';
        return '144p';
    }

    loadQuality(quality) {
        const currentTime = this.video.currentTime;
        const wasPlaying = !this.video.paused;
        
        const videoUrl = `${this.baseUrl}/stream?file=uploads/processed/${quality}/video_${this.videoId}_${quality}.mp4`;
        
        // Preload next quality for smoother transition
        const preloadLink = document.createElement('link');
        preloadLink.rel = 'preload';
        preloadLink.as = 'video';
        preloadLink.href = videoUrl;
        document.head.appendChild(preloadLink);
        
        this.video.src = videoUrl;
        this.video.load();
        
        // Restore playback state
        this.video.addEventListener('loadedmetadata', () => {
            this.video.currentTime = currentTime;
            if (wasPlaying) {
                this.video.play().catch(e => console.log('Play failed:', e));
            }
        }, { once: true });
    }

    getCurrentPlayingQuality() {
        const src = this.video.src;
        const match = src.match(/\/(\d+p)\//);
        return match ? match[1] : null;
    }

    checkAndAdjustQuality() {
        if (this.qualityMode === 'auto') {
            this.selectOptimalQuality();
        }
    }

    onLoadStart() {
        // Video started loading
    }

    onCanPlay() {
        // Video can start playing
        this.bandwidthMonitor.recordSuccessfulLoad();
    }

    onWaiting() {
        // Video is buffering
        if (this.qualityMode === 'auto') {
            // Try lower quality if buffering
            const current = this.getCurrentPlayingQuality();
            const currentIndex = this.availableQualities.indexOf(current);
            if (currentIndex > 0) {
                const lowerQuality = this.availableQualities[currentIndex - 1];
                console.log(`Buffering detected, switching to lower quality: ${lowerQuality}`);
                this.loadQuality(lowerQuality);
            }
        }
    }

    onStalled() {
        // Video stalled
        this.onWaiting();
    }

    onError() {
        // Try fallback quality
        const current = this.getCurrentPlayingQuality();
        if (current && current !== '144p') {
            console.log(`Error loading ${current}, trying 144p`);
            this.loadQuality('144p');
        }
    }

    updateQualityUI() {
        // Update settings dropdown
        document.querySelectorAll('.quality-option').forEach(opt => {
            opt.classList.remove('active');
            const quality = opt.getAttribute('data-quality');
            if (quality === this.currentQuality || 
                (quality === 'auto' && this.qualityMode === 'auto')) {
                opt.classList.add('active');
            }
        });
    }
}

/**
 * Bandwidth Monitor - Tracks network speed
 */
class BandwidthMonitor {
    constructor() {
        this.samples = [];
        this.maxSamples = 10;
        this.testSize = 100 * 1024; // 100KB test
    }

    start() {
        // Initial bandwidth test
        this.testBandwidth();
        
        // Periodic tests every 30 seconds
        setInterval(() => this.testBandwidth(), 30000);
    }

    async testBandwidth() {
        try {
            const startTime = performance.now();
            const response = await fetch(`${window.location.origin}${window.location.pathname}?test=1`, {
                method: 'HEAD',
                cache: 'no-cache'
            });
            const endTime = performance.now();
            
            if (response.ok) {
                const contentLength = response.headers.get('content-length');
                if (contentLength) {
                    const size = parseInt(contentLength);
                    const duration = (endTime - startTime) / 1000; // seconds
                    const bandwidth = (size * 8) / duration / 1000; // kbps
                    this.addSample(bandwidth);
                }
            }
        } catch (e) {
            console.log('Bandwidth test failed:', e);
        }
    }

    recordSuccessfulLoad(videoElement) {
        // Estimate bandwidth from video loading
        if (videoElement && videoElement.buffered.length > 0) {
            const buffered = videoElement.buffered.end(0);
            const duration = performance.now() - (this.loadStartTime || 0);
            if (duration > 0 && buffered > 0) {
                // Rough estimate
                const estimatedSize = buffered * 100; // Rough estimate
                const bandwidth = (estimatedSize * 8) / (duration / 1000) / 1000; // kbps
                this.addSample(bandwidth);
            }
        }
    }

    addSample(bandwidth) {
        this.samples.push(bandwidth);
        if (this.samples.length > this.maxSamples) {
            this.samples.shift();
        }
    }

    getAverageBandwidth() {
        if (this.samples.length === 0) {
            return 2000; // Default: 2 Mbps
        }
        
        const sum = this.samples.reduce((a, b) => a + b, 0);
        return sum / this.samples.length;
    }

    getCurrentBandwidth() {
        return this.samples.length > 0 ? this.samples[this.samples.length - 1] : 2000;
    }
}

// Export for use in JSP
window.VideoPlayerController = VideoPlayerController;
window.BandwidthMonitor = BandwidthMonitor;

