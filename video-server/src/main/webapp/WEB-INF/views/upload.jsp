<!-- ============================================ -->
<!-- upload.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <title>Upload Video</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<jsp:include page="../includes/header.jsp" />

<div class="container">
  <h1>Upload Video</h1>

  <% if (request.getAttribute("success") != null) { %>
  <div class="success">
    <%= request.getAttribute("success") %>
  </div>
  <% } %>

  <% if (request.getAttribute("error") != null) { %>
  <div class="error">
    <%= request.getAttribute("error") %>
  </div>
  <% } %>

  <div class="upload-box">
    <form method="post" action="${pageContext.request.contextPath}/upload"
          enctype="multipart/form-data">

      <div class="form-group">
        <label>Select Video File (MP4):</label>
        <input type="file" name="video" accept="video/mp4" required>
      </div>

      <div class="info-box">
        <p><strong>Processing will include:</strong></p>
        <ul>
          <li>Thumbnail generation</li>
          <li>144p conversion</li>
          <li>360p conversion</li>
          <li>720p conversion</li>
        </ul>
        <p>Max file size: 500 MB</p>
      </div>

      <button type="submit" class="btn btn-primary">Upload & Process</button>
    </form>
  </div>

  <div class="actions">
    <a href="${pageContext.request.contextPath}/videos" class="btn btn-secondary">
      View My Videos
    </a>
  </div>
</div>
</body>
</html>
