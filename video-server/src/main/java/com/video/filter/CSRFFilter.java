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
import javax.servlet.http.HttpSession;

import com.video.util.CSRFTokenUtil;
import com.video.util.LogUtil;

/**
 * CSRF Protection Filter
 * Validates CSRF tokens on state-changing requests (POST, PUT, DELETE)
 * DISABLED - Application uses simple authentication only
 */
// @WebFilter(urlPatterns = "/*")
public class CSRFFilter implements Filter {
    
    private static final String CSRF_TOKEN_SESSION_ATTR = "csrfToken";
    private static final String CSRF_TOKEN_PARAM = "csrfToken";
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        LogUtil.info("CSRFFilter", "CSRF Protection Filter initialized");
    }
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        
        String method = req.getMethod();
        String uri = req.getRequestURI();
        
        // Skip CSRF validation for:
        // - Safe methods (GET, HEAD, OPTIONS)
        // - Login page (chicken-egg problem)
        // - Public endpoints
        if ("GET".equals(method) || "HEAD".equals(method) || "OPTIONS".equals(method) ||
            uri.endsWith("/login") || 
            uri.endsWith("/watch") ||
            uri.contains("/stream/") ||
            uri.contains("/css/") ||
            uri.contains("/js/") ||
            uri.contains("/images/")) {
            
            // For GET requests, generate token if session exists
            HttpSession session = req.getSession(false);
            if (session != null && session.getAttribute(CSRF_TOKEN_SESSION_ATTR) == null) {
                String token = CSRFTokenUtil.generateToken();
                session.setAttribute(CSRF_TOKEN_SESSION_ATTR, token);
                LogUtil.debug("CSRFFilter", "Generated new CSRF token for session: " + session.getId());
            }
            
            chain.doFilter(request, response);
            return;
        }
        
        // For state-changing methods, validate CSRF token
        HttpSession session = req.getSession(false);
        if (session == null) {
            LogUtil.warn("CSRFFilter", "CSRF validation failed: No session for " + method + " " + uri);
            sendCSRFError(resp);
            return;
        }
        
        String sessionToken = (String) session.getAttribute(CSRF_TOKEN_SESSION_ATTR);
        String requestToken = req.getParameter(CSRF_TOKEN_PARAM);
        
        // Also check header for AJAX requests
        if (requestToken == null) {
            requestToken = req.getHeader("X-CSRF-Token");
        }
        
        if (!CSRFTokenUtil.validateToken(sessionToken, requestToken)) {
            LogUtil.warn("CSRFFilter", "CSRF validation failed for " + method + " " + uri + 
                        " from IP: " + req.getRemoteAddr());
            sendCSRFError(resp);
            return;
        }
        
        LogUtil.debug("CSRFFilter", "CSRF token validated for " + method + " " + uri);
        chain.doFilter(request, response);
    }
    
    private void sendCSRFError(HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
        resp.getWriter().write("{\"success\":false,\"message\":\"Invalid CSRF token\"}");
    }
    
    @Override
    public void destroy() {
        LogUtil.info("CSRFFilter", "CSRF Protection Filter destroyed");
    }
}
