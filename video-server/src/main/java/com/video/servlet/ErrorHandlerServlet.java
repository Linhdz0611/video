package com.video.servlet;

import com.video.util.LogUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;

/**
 * Centralized error handler for better error reporting
 */
@WebServlet("/error-handler")
public class ErrorHandlerServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        handleError(req, resp);
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        handleError(req, resp);
    }
    
    private void handleError(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        
        // Get error details
        Integer statusCode = (Integer) req.getAttribute("javax.servlet.error.status_code");
        String message = (String) req.getAttribute("javax.servlet.error.message");
        Throwable throwable = (Throwable) req.getAttribute("javax.servlet.error.exception");
        String requestUri = (String) req.getAttribute("javax.servlet.error.request_uri");
        
        if (statusCode == null) {
            statusCode = HttpServletResponse.SC_INTERNAL_SERVER_ERROR;
        }
        
        // Log error
        LogUtil.error("ErrorHandler", 
            String.format("Error %d at %s: %s", statusCode, requestUri, message),
            throwable);
        
        // Set response
        resp.setStatus(statusCode);
        resp.setContentType("text/html; charset=UTF-8");
        
        PrintWriter out = resp.getWriter();
        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head>");
        out.println("<title>Error " + statusCode + "</title>");
        out.println("<style>");
        out.println("body { font-family: Arial, sans-serif; margin: 50px; background: #f5f5f5; }");
        out.println(".error-container { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); max-width: 600px; margin: 0 auto; }");
        out.println("h1 { color: #d32f2f; margin-top: 0; }");
        out.println(".error-code { font-size: 72px; font-weight: bold; color: #d32f2f; margin: 20px 0; }");
        out.println(".error-message { color: #666; margin: 20px 0; }");
        out.println(".actions { margin-top: 30px; }");
        out.println(".btn { display: inline-block; padding: 10px 20px; background: #1976d2; color: white; text-decoration: none; border-radius: 4px; margin-right: 10px; }");
        out.println(".btn:hover { background: #1565c0; }");
        out.println(".details { background: #f5f5f5; padding: 15px; border-radius: 4px; margin-top: 20px; font-family: monospace; font-size: 12px; }");
        out.println("</style>");
        out.println("</head>");
        out.println("<body>");
        out.println("<div class='error-container'>");
        out.println("<div class='error-code'>" + statusCode + "</div>");
        out.println("<h1>" + getErrorTitle(statusCode) + "</h1>");
        
        if (message != null && !message.isEmpty()) {
            out.println("<div class='error-message'>" + escapeHtml(message) + "</div>");
        }
        
        out.println("<div class='actions'>");
        out.println("<a href='" + req.getContextPath() + "/views/dashboard.jsp' class='btn'>Go to Dashboard</a>");
        out.println("<a href='javascript:history.back()' class='btn'>Go Back</a>");
        out.println("</div>");
        
        // Show details in development mode (check if detailed errors are enabled)
        if (throwable != null && isDevelopmentMode()) {
            out.println("<div class='details'>");
            out.println("<strong>Exception:</strong> " + throwable.getClass().getName() + "<br>");
            out.println("<strong>Message:</strong> " + escapeHtml(throwable.getMessage()) + "<br>");
            out.println("<strong>Request URI:</strong> " + escapeHtml(requestUri));
            out.println("</div>");
        }
        
        out.println("</div>");
        out.println("</body>");
        out.println("</html>");
    }
    
    private String getErrorTitle(int statusCode) {
        switch (statusCode) {
            case 400: return "Bad Request";
            case 401: return "Unauthorized";
            case 403: return "Forbidden";
            case 404: return "Page Not Found";
            case 405: return "Method Not Allowed";
            case 408: return "Request Timeout";
            case 413: return "File Too Large";
            case 500: return "Internal Server Error";
            case 502: return "Bad Gateway";
            case 503: return "Service Unavailable";
            case 504: return "Gateway Timeout";
            default: return "Error";
        }
    }
    
    private String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#39;");
    }
    
    private boolean isDevelopmentMode() {
        // Check if running in development mode
        // Can be configured via system property or environment variable
        String mode = System.getProperty("app.mode", "production");
        return "development".equalsIgnoreCase(mode);
    }
}

