package com.video.filter;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.video.util.LogUtil;

/**
 * Request Logging Filter
 * Logs all HTTP requests and responses with timing information
 * DISABLED - Keep console clean for simple application
 */
// @WebFilter(urlPatterns = "/*")
public class RequestLoggingFilter implements Filter {
    
    private static final String[] EXCLUDED_PATHS = {
        "/css/", "/js/", "/images/", "/favicon.ico"
    };
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        LogUtil.info("RequestLoggingFilter", "Request Logging Filter initialized");
    }
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        
        // Skip logging for static resources
        String uri = req.getRequestURI();
        for (String excludedPath : EXCLUDED_PATHS) {
            if (uri.contains(excludedPath)) {
                chain.doFilter(request, response);
                return;
            }
        }
        
        // Log request
        long startTime = System.currentTimeMillis();
        String method = req.getMethod();
        String clientIP = getClientIP(req);
        String userAgent = req.getHeader("User-Agent");
        String sessionId = req.getSession(false) != null ? req.getSession(false).getId() : "no-session";
        
        LogUtil.info("RequestLoggingFilter", 
            String.format("[REQUEST] %s %s from %s | Session: %s | User-Agent: %s",
                method, uri, clientIP, sessionId, 
                userAgent != null ? userAgent.substring(0, Math.min(50, userAgent.length())) : "unknown"));
        
        // Wrap response to capture status
        ResponseWrapper wrappedResponse = new ResponseWrapper(resp);
        
        try {
            chain.doFilter(request, wrappedResponse);
        } finally {
            // Log response
            long duration = System.currentTimeMillis() - startTime;
            int status = wrappedResponse.getStatus();
            
            String logLevel = status >= 500 ? "ERROR" : status >= 400 ? "WARN" : "INFO";
            String message = String.format("[RESPONSE] %s %s | Status: %d | Duration: %dms | IP: %s",
                method, uri, status, duration, clientIP);
            
            switch (logLevel) {
                case "ERROR":
                    LogUtil.error("RequestLoggingFilter", message, null);
                    break;
                case "WARN":
                    LogUtil.warn("RequestLoggingFilter", message);
                    break;
                default:
                    LogUtil.info("RequestLoggingFilter", message);
            }
            
            // Log slow requests
            if (duration > 3000) {
                LogUtil.warn("RequestLoggingFilter", 
                    String.format("[SLOW REQUEST] %s %s took %dms", method, uri, duration));
            }
        }
    }
    
    /**
     * Get client IP address (handles proxy headers)
     */
    private String getClientIP(HttpServletRequest req) {
        String ip = req.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = req.getHeader("X-Real-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = req.getRemoteAddr();
        }
        if (ip != null && ip.contains(",")) {
            ip = ip.split(",")[0].trim();
        }
        return ip != null ? ip : "unknown";
    }
    
    @Override
    public void destroy() {
        LogUtil.info("RequestLoggingFilter", "Request Logging Filter destroyed");
    }
    
    /**
     * Response wrapper to capture status code
     */
    private static class ResponseWrapper extends javax.servlet.http.HttpServletResponseWrapper {
        private int status = HttpServletResponse.SC_OK;
        
        public ResponseWrapper(HttpServletResponse response) {
            super(response);
        }
        
        @Override
        public void setStatus(int sc) {
            this.status = sc;
            super.setStatus(sc);
        }
        
        @Override
        public void sendError(int sc) throws IOException {
            this.status = sc;
            super.sendError(sc);
        }
        
        @Override
        public void sendError(int sc, String msg) throws IOException {
            this.status = sc;
            super.sendError(sc, msg);
        }
        
        public int getStatus() {
            return status;
        }
    }
}
