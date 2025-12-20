package com.video.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;
import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain) throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        String uri = req.getRequestURI();
        String contextPath = req.getContextPath();

        // Public paths - allow homepage, watch, search, and static resources
        boolean isPublic = uri.equals(contextPath + "/") ||
                uri.equals(contextPath + "/home") ||
                uri.equals(contextPath + "/login") ||
                uri.equals(contextPath + "/register") ||
                uri.startsWith(contextPath + "/watch") ||
                uri.startsWith(contextPath + "/search") ||
                uri.startsWith(contextPath + "/hls") ||
                uri.startsWith(contextPath + "/stream") ||
                uri.startsWith(contextPath + "/css/") ||
                uri.startsWith(contextPath + "/js/") ||
                uri.startsWith(contextPath + "/images/") ||
                uri.startsWith(contextPath + "/uploads/");

        boolean isLoggedIn = (session != null && session.getAttribute("userId") != null);

        if (isPublic || isLoggedIn) {
            chain.doFilter(request, response);
        } else {
            resp.sendRedirect(contextPath + "/login");
        }
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void destroy() {}
}