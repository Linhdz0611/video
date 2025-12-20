<!-- ============================================ -->
<!-- edit-video.jsp - Edit Video Metadata -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.video.model.Video" %>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Video</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .edit-container {
            max-width: 900px;
            margin: 30px auto;
            padding: 30px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 2px 20px rgba(0,0,0,0.1);
        }
        
        .edit-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #e0e0e0;
        }
        
        .edit-header h1 {
            margin: 0;
            color: #333;
        }
        
        .video-preview {
            display: flex;
            gap: 20px;
            margin-bottom: 30px;
            padding: 20px;
            background: #f9f9f9;
            border-radius: 8px;
        }
        
        .thumbnail-preview {
            width: 200px;
            height: 120px;
            border-radius: 8px;
            object-fit: cover;
            border: 2px solid #ddd;
        }
        
        .video-info-preview {
            flex: 1;
        }
        
        .video-info-preview h3 {
            margin: 0 0 10px 0;
            color: #333;
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #555;
        }
        
        .form-group input[type="text"],
        .form-group textarea,
        .form-group select {
            width: 100%;
            padding: 12px;
            border: 2px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        .form-group input[type="text"]:focus,
        .form-group textarea:focus,
        .form-group select:focus {
            outline: none;
            border-color: #4A90E2;
        }
        
        .form-group textarea {
            min-height: 120px;
            resize: vertical;
        }
        
        .form-help {
            display: block;
            margin-top: 5px;
            font-size: 12px;
            color: #888;
        }
        
        .required {
            color: #e74c3c;
        }
        
        .btn-group {
            display: flex;
            gap: 15px;
            margin-top: 30px;
        }
        
        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 16px;
            font-weight: 600;
            transition: all 0.3s;
        }
        
        .btn-primary {
            background: #4A90E2;
            color: white;
        }
        
        .btn-primary:hover {
            background: #5568d3;
        }
        
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        
        .btn-secondary:hover {
            background: #5a6268;
        }
        
        .thumbnail-upload-area {
            border: 2px dashed #ddd;
            border-radius: 8px;
            padding: 20px;
            text-align: center;
            margin-top: 10px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .thumbnail-upload-area:hover {
            border-color: #4A90E2;
            background: #f8f9ff;
        }
        
        .thumbnail-upload-area.dragover {
            border-color: #4A90E2;
            background: #f0f4ff;
        }
        
        .current-thumbnail {
            margin-top: 15px;
        }
        
        .current-thumbnail img {
            max-width: 300px;
            max-height: 180px;
            border-radius: 8px;
            border: 2px solid #ddd;
        }
        
        .char-count {
            text-align: right;
            font-size: 12px;
            color: #888;
            margin-top: 5px;
        }
    </style>
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
    <div class="edit-container">
        <div class="edit-header">
            <h1>✏️ Edit Video</h1>
            <a href="${pageContext.request.contextPath}/videos" class="btn btn-secondary">← Back to Videos</a>
        </div>

        <% if (request.getAttribute("error") != null) { %>
        <div class="error" style="margin-bottom: 20px; padding: 15px; background: #fee; border-left: 4px solid #e74c3c; border-radius: 4px;">
            <%= request.getAttribute("error") %>
        </div>
        <% } %>

        <% if (request.getAttribute("success") != null) { %>
        <div class="success" style="margin-bottom: 20px; padding: 15px; background: #efe; border-left: 4px solid #27ae60; border-radius: 4px;">
            <%= request.getAttribute("success") %>
        </div>
        <% } %>

        <% Video video = (Video) request.getAttribute("video"); %>
        <% if (video != null) { %>
        
        <div class="video-preview">
            <% if (video.getThumbnailPath() != null) { %>
            <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                 alt="Video thumbnail" class="thumbnail-preview">
            <% } else { %>
            <div class="thumbnail-preview" style="background: #ddd; display: flex; align-items: center; justify-content: center; color: #999;">
                No Thumbnail
            </div>
            <% } %>
            <div class="video-info-preview">
                <h3><%= video.getTitle() != null ? video.getTitle() : video.getOriginalFilename() %></h3>
                <p style="color: #666; margin: 5px 0;">Status: <strong><%= video.getStatus() %></strong></p>
                <p style="color: #666; margin: 5px 0;">Views: <%= video.getViews() %></p>
                <p style="color: #666; margin: 5px 0;">File: <%= video.getOriginalFilename() %></p>
            </div>
        </div>

        <form method="post" action="${pageContext.request.contextPath}/edit-video?id=<%= video.getId() %>" 
              enctype="multipart/form-data" id="editForm">
            
            <div class="form-group">
                <label for="title">Video Title <span class="required">*</span></label>
                <input type="text" id="title" name="title" 
                       value="<%= video.getTitle() != null ? video.getTitle().replace("\"", "&quot;") : "" %>" 
                       placeholder="Enter video title" maxlength="255" required>
                <small class="form-help">A clear, descriptive title helps viewers find your video</small>
                <div class="char-count"><span id="title-count">0</span>/255</div>
            </div>

            <div class="form-group">
                <label for="description">Description</label>
                <textarea id="description" name="description" 
                          placeholder="Tell viewers about your video..." maxlength="5000"><%= video.getDescription() != null ? video.getDescription().replace("\"", "&quot;") : "" %></textarea>
                <small class="form-help">Describe your video to help viewers understand what it's about</small>
                <div class="char-count"><span id="description-count">0</span>/5000</div>
            </div>

            <div class="form-group">
                <label for="category">Category</label>
                <select id="category" name="category">
                    <option value="General" <%= "General".equals(video.getCategory()) ? "selected" : "" %>>General</option>
                    <option value="Music" <%= "Music".equals(video.getCategory()) ? "selected" : "" %>>Music</option>
                    <option value="Gaming" <%= "Gaming".equals(video.getCategory()) ? "selected" : "" %>>Gaming</option>
                    <option value="Education" <%= "Education".equals(video.getCategory()) ? "selected" : "" %>>Education</option>
                    <option value="Entertainment" <%= "Entertainment".equals(video.getCategory()) ? "selected" : "" %>>Entertainment</option>
                    <option value="Sports" <%= "Sports".equals(video.getCategory()) ? "selected" : "" %>>Sports</option>
                    <option value="Tech" <%= "Tech".equals(video.getCategory()) ? "selected" : "" %>>Tech</option>
                    <option value="Cooking" <%= "Cooking".equals(video.getCategory()) ? "selected" : "" %>>Cooking</option>
                    <option value="Travel" <%= "Travel".equals(video.getCategory()) ? "selected" : "" %>>Travel</option>
                    <option value="Comedy" <%= "Comedy".equals(video.getCategory()) ? "selected" : "" %>>Comedy</option>
                </select>
            </div>

            <div class="form-group">
                <label for="tags">Tags</label>
                <input type="text" id="tags" name="tags" 
                       value="<%= video.getTags() != null ? video.getTags().replace("\"", "&quot;") : "" %>" 
                       placeholder="e.g., tutorial, how-to, tips" maxlength="500">
                <small class="form-help">Separate tags with commas. Tags help people discover your video.</small>
                <div class="char-count"><span id="tags-count">0</span>/500</div>
            </div>

            <div class="form-group">
                <label for="privacy">Privacy Setting</label>
                <select id="privacy" name="privacy">
                    <option value="PUBLIC" <%= "PUBLIC".equals(video.getPrivacy()) ? "selected" : "" %>>Public - Anyone can view</option>
                    <option value="UNLISTED" <%= "UNLISTED".equals(video.getPrivacy()) ? "selected" : "" %>>Unlisted - Only people with link can view</option>
                    <option value="PRIVATE" <%= "PRIVATE".equals(video.getPrivacy()) ? "selected" : "" %>>Private - Only you can view</option>
                </select>
                <small class="form-help">Control who can see your video</small>
            </div>

            <div class="form-group">
                <label for="thumbnail">Custom Thumbnail</label>
                <div class="thumbnail-upload-area" id="thumbnail-upload-area">
                    <p style="margin: 0; color: #666;">📷 Click to upload or drag and drop</p>
                    <p style="margin: 5px 0 0 0; font-size: 12px; color: #999;">Recommended: 1280x720 (16:9 ratio), max 2MB</p>
                    <input type="file" id="thumbnail" name="thumbnail" 
                           accept="image/jpeg,image/png,image/jpg" 
                           style="display: none;">
                </div>
                
                <% if (video.getThumbnailPath() != null) { %>
                <div class="current-thumbnail">
                    <p style="margin: 10px 0 5px 0; font-size: 14px; color: #666;">Current thumbnail:</p>
                    <img src="${pageContext.request.contextPath}/<%= video.getThumbnailPath() %>" 
                         alt="Current thumbnail" id="current-thumbnail-img">
                </div>
                <% } %>
                
                <small class="form-help">Upload a custom thumbnail (JPEG/PNG). Leave empty to keep current thumbnail.</small>
            </div>

            <div class="btn-group">
                <button type="submit" class="btn btn-primary">💾 Save Changes</button>
                <a href="${pageContext.request.contextPath}/watch?id=<%= video.getId() %>" class="btn btn-secondary">▶️ View Video</a>
                <a href="${pageContext.request.contextPath}/videos" class="btn btn-secondary">Cancel</a>
            </div>
        </form>

        <% } else { %>
        <div class="error" style="padding: 20px; text-align: center;">
            <p>Video not found or you don't have permission to edit this video.</p>
            <a href="${pageContext.request.contextPath}/videos" class="btn btn-secondary">Back to Videos</a>
        </div>
        <% } %>
    </div>
</div>

<script>
    // Character counters
    document.getElementById('title').addEventListener('input', function() {
        document.getElementById('title-count').textContent = this.value.length;
    });
    document.getElementById('description').addEventListener('input', function() {
        document.getElementById('description-count').textContent = this.value.length;
    });
    document.getElementById('tags').addEventListener('input', function() {
        document.getElementById('tags-count').textContent = this.value.length;
    });
    
    // Initialize counts
    document.getElementById('title-count').textContent = document.getElementById('title').value.length;
    document.getElementById('description-count').textContent = document.getElementById('description').value.length;
    document.getElementById('tags-count').textContent = document.getElementById('tags').value.length;
    
    // Thumbnail upload
    const thumbnailUploadArea = document.getElementById('thumbnail-upload-area');
    const thumbnailInput = document.getElementById('thumbnail');
    const currentThumbnailImg = document.getElementById('current-thumbnail-img');
    
    thumbnailUploadArea.addEventListener('click', () => thumbnailInput.click());
    
    thumbnailUploadArea.addEventListener('dragover', (e) => {
        e.preventDefault();
        thumbnailUploadArea.classList.add('dragover');
    });
    
    thumbnailUploadArea.addEventListener('dragleave', () => {
        thumbnailUploadArea.classList.remove('dragover');
    });
    
    thumbnailUploadArea.addEventListener('drop', (e) => {
        e.preventDefault();
        thumbnailUploadArea.classList.remove('dragover');
        const files = e.dataTransfer.files;
        if (files.length > 0) {
            thumbnailInput.files = files;
            previewThumbnail(files[0]);
        }
    });
    
    thumbnailInput.addEventListener('change', (e) => {
        if (e.target.files.length > 0) {
            previewThumbnail(e.target.files[0]);
        }
    });
    
    function previewThumbnail(file) {
        if (!file.type.startsWith('image/')) {
            alert('Please select an image file');
            return;
        }
        
        const reader = new FileReader();
        reader.onload = (e) => {
            if (currentThumbnailImg) {
                currentThumbnailImg.src = e.target.result;
            } else {
                const previewDiv = document.querySelector('.current-thumbnail') || document.createElement('div');
                previewDiv.className = 'current-thumbnail';
                previewDiv.innerHTML = `
                    <p style="margin: 10px 0 5px 0; font-size: 14px; color: #666;">New thumbnail preview:</p>
                    <img src="${e.target.result}" alt="Thumbnail preview" style="max-width: 300px; max-height: 180px; border-radius: 8px; border: 2px solid #ddd;">
                `;
                thumbnailUploadArea.parentNode.appendChild(previewDiv);
            }
        };
        reader.readAsDataURL(file);
    }
    
    // Form validation
    document.getElementById('editForm').addEventListener('submit', function(e) {
        const title = document.getElementById('title').value.trim();
        if (!title) {
            e.preventDefault();
            alert('Title is required');
            return false;
        }
        
        // File size validation
        if (thumbnailInput.files.length > 0) {
            const file = thumbnailInput.files[0];
            if (file.size > 2 * 1024 * 1024) { // 2MB
                e.preventDefault();
                alert('Thumbnail file size must be less than 2MB');
                return false;
            }
        }
    });
</script>
</body>
</html>

