<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Redirect to videos if logged in, login page otherwise
    if (session.getAttribute("userId") != null) {
        response.sendRedirect(request.getContextPath() + "/videos");
    } else {
        response.sendRedirect(request.getContextPath() + "/login");
    }
%>