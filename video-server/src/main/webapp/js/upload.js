/**
 * Chunk Upload with Progress Bar
 * Supports resumable uploads for large files
 */

class ChunkUploader {
    constructor(file, uploadUrl, chunkSize = 5 * 1024 * 1024) { // 5MB chunks
        this.file = file;
        this.uploadUrl = uploadUrl;
        this.chunkSize = chunkSize;
        this.totalChunks = Math.ceil(file.size / chunkSize);
        this.currentChunk = 0;
        this.uploadedChunks = new Set();
        this.onProgress = null;
        this.onComplete = null;
        this.onError = null;
        this.uploadId = null;
    }

    async start(metadata = {}) {
        try {
            // Initialize upload session with metadata
            this.uploadId = await this.initializeUpload(metadata);
            
            // Resume or start new upload
            await this.loadProgress();
            
            // Upload chunks
            await this.uploadChunks();
            
            // Finalize upload with metadata
            const result = await this.finalizeUpload(metadata);
            
            if (this.onComplete) {
                this.onComplete(result);
            }
        } catch (error) {
            if (this.onError) {
                this.onError(error);
            }
        }
    }

    async initializeUpload(metadata = {}) {
        const initData = {
            filename: this.file.name,
            fileSize: this.file.size,
            totalChunks: this.totalChunks,
            chunkSize: this.chunkSize
        };
        
        // Add metadata if provided
        if (metadata.title) initData.title = metadata.title;
        if (metadata.description) initData.description = metadata.description;
        if (metadata.category) initData.category = metadata.category;
        if (metadata.tags) initData.tags = metadata.tags;
        if (metadata.privacy) initData.privacy = metadata.privacy;
        
        const response = await fetch(this.uploadUrl + '/init', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(initData)
        });

        if (!response.ok) {
            throw new Error('Failed to initialize upload');
        }

        const data = await response.json();
        return data.uploadId;
    }

    async loadProgress() {
        if (!this.uploadId) return;
        
        try {
            const response = await fetch(`${this.uploadUrl}/progress?uploadId=${this.uploadId}`);
            if (response.ok) {
                const data = await response.json();
                if (data.uploadedChunkIndices && Array.isArray(data.uploadedChunkIndices)) {
                    // Load uploaded chunk indices
                    this.uploadedChunks = new Set(data.uploadedChunkIndices);
                    
                    // Find the first missing chunk
                    for (let i = 0; i < this.totalChunks; i++) {
                        if (!this.uploadedChunks.has(i)) {
                            this.currentChunk = i;
                            break;
                        }
                    }
                    
                    console.log(`Resuming upload: ${this.uploadedChunks.size}/${this.totalChunks} chunks already uploaded`);
                    
                    // Update progress callback if available
                    if (this.onProgress) {
                        const progress = (this.uploadedChunks.size / this.totalChunks) * 100;
                        this.onProgress({
                            loaded: this.uploadedChunks.size,
                            total: this.totalChunks,
                            percentage: progress
                        });
                    }
                }
            }
        } catch (error) {
            console.warn('Could not load progress:', error);
        }
    }

    async uploadChunks() {
        for (let i = this.currentChunk; i < this.totalChunks; i++) {
            if (this.uploadedChunks.has(i)) {
                continue; // Skip already uploaded chunks
            }

            await this.uploadChunk(i);
            this.uploadedChunks.add(i);
            
            // Update progress
            const progress = ((i + 1) / this.totalChunks) * 100;
            if (this.onProgress) {
                this.onProgress(progress, i + 1, this.totalChunks);
            }
        }
    }

    async uploadChunk(chunkIndex) {
        const start = chunkIndex * this.chunkSize;
        const end = Math.min(start + this.chunkSize, this.file.size);
        const chunk = this.file.slice(start, end);

        const formData = new FormData();
        formData.append('chunk', chunk);
        formData.append('chunkIndex', chunkIndex);
        formData.append('uploadId', this.uploadId);
        formData.append('totalChunks', this.totalChunks);

        const response = await fetch(this.uploadUrl + '/chunk', {
            method: 'POST',
            body: formData
        });

        if (!response.ok) {
            throw new Error(`Failed to upload chunk ${chunkIndex}`);
        }

        return await response.json();
    }

    async finalizeUpload(metadata = {}) {
        const finalizeData = {
            uploadId: this.uploadId,
            filename: this.file.name
        };
        
        // Add metadata if provided
        if (metadata.title) finalizeData.title = metadata.title;
        if (metadata.description) finalizeData.description = metadata.description;
        if (metadata.category) finalizeData.category = metadata.category;
        if (metadata.tags) finalizeData.tags = metadata.tags;
        if (metadata.privacy) finalizeData.privacy = metadata.privacy;
        if (metadata.thumbnailPath) finalizeData.thumbnailPath = metadata.thumbnailPath;
        
        const response = await fetch(this.uploadUrl + '/finalize', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(finalizeData)
        });

        if (!response.ok) {
            throw new Error('Failed to finalize upload');
        }

        return await response.json();
    }
}

// Initialize upload form
document.addEventListener('DOMContentLoaded', function() {
    const fileInput = document.querySelector('input[type="file"]');
    const uploadForm = document.querySelector('form');
    const progressContainer = document.getElementById('upload-progress');
    
    if (!fileInput || !uploadForm) return;

    // Create progress UI
    if (!progressContainer) {
        const progressDiv = document.createElement('div');
        progressDiv.id = 'upload-progress';
        progressDiv.style.display = 'none';
        progressDiv.innerHTML = `
            <div class="progress-wrapper">
                <div class="progress-bar-container">
                    <div class="progress-bar-fill" id="progress-fill" style="width: 0%"></div>
                </div>
                <div class="progress-info">
                    <span id="progress-text">0%</span>
                    <span id="progress-chunks">0 / 0 chunks</span>
                </div>
                <div class="upload-speed" id="upload-speed"></div>
            </div>
        `;
        uploadForm.parentNode.insertBefore(progressDiv, uploadForm);
    }

    uploadForm.addEventListener('submit', async function(e) {
        e.preventDefault();

        const file = fileInput.files[0];
        if (!file) {
            alert('Please select a file');
            return;
        }

        // Validate file type
        if (!file.name.toLowerCase().endsWith('.mp4')) {
            alert('Only MP4 files are allowed');
            return;
        }

        // Collect metadata from form
        const metadata = {
            title: document.getElementById('title')?.value?.trim() || '',
            description: document.getElementById('description')?.value?.trim() || '',
            category: document.getElementById('category')?.value || 'General',
            tags: document.getElementById('tags')?.value?.trim() || '',
            privacy: document.getElementById('privacy')?.value || 'PUBLIC'
        };
        
        // Handle custom thumbnail upload if provided
        const thumbnailInput = document.getElementById('thumbnail');
        if (thumbnailInput && thumbnailInput.files.length > 0) {
            const thumbnailFile = thumbnailInput.files[0];
            // Upload thumbnail first
            const thumbnailFormData = new FormData();
            thumbnailFormData.append('thumbnail', thumbnailFile);
            
            try {
                const thumbResponse = await fetch(uploadForm.action.replace('/upload', '/upload/thumbnail'), {
                    method: 'POST',
                    body: thumbnailFormData
                });
                if (thumbResponse.ok) {
                    const thumbData = await thumbResponse.json();
                    if (thumbData.thumbnailPath) {
                        metadata.thumbnailPath = thumbData.thumbnailPath;
                    }
                }
            } catch (error) {
                console.warn('Thumbnail upload failed, will use auto-generated thumbnail:', error);
            }
        }

        // Show progress
        document.getElementById('upload-progress').style.display = 'block';
        const progressFill = document.getElementById('progress-fill');
        const progressText = document.getElementById('progress-text');
        const progressChunks = document.getElementById('progress-chunks');
        const uploadSpeed = document.getElementById('upload-speed');
        
        // Disable form
        fileInput.disabled = true;
        const submitBtn = uploadForm.querySelector('button[type="submit"]');
        const originalText = submitBtn.textContent;
        submitBtn.disabled = true;
        submitBtn.textContent = 'Uploading...';

        const startTime = Date.now();
        let lastProgress = 0;
        let lastTime = startTime;

        const uploader = new ChunkUploader(
            file,
            uploadForm.action || window.location.pathname
        );

        uploader.onProgress = function(progress, current, total) {
            progressFill.style.width = progress + '%';
            progressText.textContent = Math.round(progress) + '%';
            progressChunks.textContent = `${current} / ${total} chunks`;

            // Calculate speed
            const now = Date.now();
            const timeDiff = (now - lastTime) / 1000; // seconds
            const progressDiff = progress - lastProgress;
            
            if (timeDiff > 0.5) { // Update every 0.5s
                const speed = (progressDiff / 100) * file.size / timeDiff;
                uploadSpeed.textContent = formatSpeed(speed);
                lastProgress = progress;
                lastTime = now;
            }
        };

        uploader.onComplete = function(result) {
            progressFill.style.width = '100%';
            progressText.textContent = '100%';
            progressChunks.textContent = 'Upload complete!';
            
            setTimeout(() => {
                if (result.videoId) {
                    window.location.href = uploadForm.action.replace('/upload', '/videos') + '?uploaded=' + result.videoId;
                } else {
                    // Show success message and redirect after a short delay
                    setTimeout(() => {
                        window.location.href = contextPath + '/video-list';
                    }, 1500);
                }
            }, 1000);
        };

        uploader.onError = function(error) {
            alert('Upload failed: ' + error.message);
            fileInput.disabled = false;
            submitBtn.disabled = false;
            submitBtn.textContent = originalText;
            document.getElementById('upload-progress').style.display = 'none';
        };

        await uploader.start(metadata);
    });
});

function formatSpeed(bytesPerSecond) {
    if (bytesPerSecond < 1024) {
        return bytesPerSecond.toFixed(0) + ' B/s';
    } else if (bytesPerSecond < 1024 * 1024) {
        return (bytesPerSecond / 1024).toFixed(1) + ' KB/s';
    } else {
        return (bytesPerSecond / (1024 * 1024)).toFixed(1) + ' MB/s';
    }
}

