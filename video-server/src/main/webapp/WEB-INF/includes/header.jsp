<!-- ============================================ -->
<!-- includes/header.jsp -->
<!-- ============================================ -->
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<header class="navbar">
  <div class="container">
    <div class="navbar-brand">
      <a href="${pageContext.request.contextPath}/videos">Video Processing</a>
    </div>

    <nav class="navbar-menu">
      <a href="${pageContext.request.contextPath}/videos">My Videos</a>
      <a href="${pageContext.request.contextPath}/upload">Upload</a>

      <%
        String role = (String) session.getAttribute("role");
        if ("ADMIN".equals(role)) {
      %>
      <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
      <a href="${pageContext.request.contextPath}/workers">Workers</a>
      <% } %>

      <span class="user-info">
                <%= session.getAttribute("username") %>
            </span>

      <a href="${pageContext.request.contextPath}/logout" class="btn btn-logout">Logout</a>
    </nav>
  </div>
</header>