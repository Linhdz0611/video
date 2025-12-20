package com.video.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Home Servlet - Movie/Anime Streaming Platform Homepage
 * Supports: /home, /home/admin, /home/admin/watch?id=X
 */
@WebServlet({"/home", "/home/*"})
public class HomeServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            String requestURI = req.getRequestURI();
            String contextPath = req.getContextPath();
            
            // Get user role first
            String userRole = (String) (req.getSession(false) != null ? 
                req.getSession(false).getAttribute("role") : null);
            
            // Check path: /home/admin or /home/admin/watch
            // Remove query string for path checking
            String pathWithoutQuery = requestURI;
            if (requestURI != null && requestURI.contains("?")) {
                pathWithoutQuery = requestURI.substring(0, requestURI.indexOf("?"));
            }
            
            // Remove context path to get the servlet path
            String pathAfterContext = pathWithoutQuery;
            if (pathWithoutQuery != null && contextPath != null && !contextPath.isEmpty() && pathWithoutQuery.startsWith(contextPath)) {
                pathAfterContext = pathWithoutQuery.substring(contextPath.length());
            }
            
            // If admin accessing /home/admin, redirect to dashboard
            if (pathAfterContext != null && pathAfterContext.startsWith("/home/admin")) {
                if ("ADMIN".equals(userRole)) {
                    resp.sendRedirect(req.getContextPath() + "/dashboard");
                    return;
                } else {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required");
                    return;
                }
            }
            
            // Check if user wants to watch a video: /home?watch=X, /home?id=X, or /home/watch?id=X
            String watchId = req.getParameter("watch");
            if (watchId == null) {
                watchId = req.getParameter("id");
            }
            
            // If path is /home/watch, also check for id parameter
            if (pathAfterContext != null && pathAfterContext.equals("/home/watch")) {
                if (watchId == null) {
                    watchId = req.getParameter("id");
                }
                if (watchId != null && !watchId.trim().isEmpty()) {
                    resp.sendRedirect(req.getContextPath() + "/watch?id=" + watchId.trim());
                    return;
                } else {
                    resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Video ID required");
                    return;
                }
            }
            
            // If watch ID provided in query, redirect to watch page
            if (watchId != null && !watchId.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/watch?id=" + watchId.trim());
                return;
            }
            
            // Regular user homepage
            String category = req.getParameter("category");
            String search = req.getParameter("q");
            
            // If search, show search results on movie-home
            if (search != null && !search.trim().isEmpty()) {
                List<Video> videos = videoBO.searchVideos(search.trim());
                req.setAttribute("videos", videos != null ? videos : new java.util.ArrayList<Video>());
                req.setAttribute("isSearch", true);
                req.setAttribute("searchQuery", search.trim());
                req.setAttribute("trendingVideos", new java.util.ArrayList<Video>());
                req.setAttribute("popularVideos", new java.util.ArrayList<Video>());
                req.setAttribute("recentVideos", new java.util.ArrayList<Video>());
                req.setAttribute("isAdmin", false);
                req.getRequestDispatcher("/WEB-INF/views/movie-home.jsp").forward(req, resp);
                return;
            }
            
            // If category filter, show category results on movie-home
            if (category != null && !category.trim().isEmpty()) {
                List<Video> videos = videoBO.getVideosByCategory(category.trim());
                req.setAttribute("videos", videos != null ? videos : new java.util.ArrayList<Video>());
                req.setAttribute("isCategory", true);
                req.setAttribute("category", category.trim());
                req.setAttribute("trendingVideos", new java.util.ArrayList<Video>());
                req.setAttribute("popularVideos", new java.util.ArrayList<Video>());
                req.setAttribute("recentVideos", new java.util.ArrayList<Video>());
                req.setAttribute("isAdmin", false);
                req.getRequestDispatcher("/WEB-INF/views/movie-home.jsp").forward(req, resp);
                return;
            }
            
            // Movie-style homepage with sections
            List<Video> trendingVideos = videoBO.getTrendingVideos(4); // Top 4 for trending
            List<Video> popularVideos = videoBO.getPopularVideos(20); // Top 20 most viewed
            List<Video> recentVideos = videoBO.getPublicVideos(20); // Recent 20
            
            req.setAttribute("trendingVideos", trendingVideos != null ? trendingVideos : new java.util.ArrayList<Video>());
            req.setAttribute("popularVideos", popularVideos != null ? popularVideos : new java.util.ArrayList<Video>());
            req.setAttribute("recentVideos", recentVideos != null ? recentVideos : new java.util.ArrayList<Video>());
            req.setAttribute("isAdmin", false);
            
            // Use movie-style homepage
            req.getRequestDispatcher("/WEB-INF/views/movie-home.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            // Check if response is already committed before forwarding
            if (!resp.isCommitted()) {
                try {
                    req.setAttribute("error", "Error loading videos: " + e.getMessage());
                    req.setAttribute("trendingVideos", new java.util.ArrayList<Video>());
                    req.setAttribute("popularVideos", new java.util.ArrayList<Video>());
                    req.setAttribute("recentVideos", new java.util.ArrayList<Video>());
                    req.getRequestDispatcher("/WEB-INF/views/movie-home.jsp").forward(req, resp);
                } catch (Exception ex) {
                    // If still fails, send error response
                    if (!resp.isCommitted()) {
                        resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error loading homepage: " + e.getMessage());
                    }
                }
            } else {
                // Response already committed, log error only
                System.err.println("Cannot forward after response committed: " + e.getMessage());
            }
        }
    }
}

