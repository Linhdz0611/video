<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Always redirect to homepage (public)
    response.sendRedirect(request.getContextPath() + "/home");
%>