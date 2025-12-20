package com.video.servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.video.dao.VideoDAO;
import com.video.model.Video;

/**
 * Servlet để lấy danh sách video liên quan
 * Trả về JSON để hiển thị ở sidebar
 */
@WebServlet("/api/related-videos")
public class RelatedVideosServlet extends HttpServlet {

    private final VideoDAO videoDAO = new VideoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String videoIdParam = request.getParameter("videoId");
        String limit = request.getParameter("limit");
        
        final int videoId;
        int maxResults = 10;
        
        try {
            videoId = Integer.parseInt(videoIdParam);
            if (limit != null) {
                maxResults = Integer.parseInt(limit);
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"Invalid parameters\"}");
            return;
        }
        
        // Lấy video hiện tại
        Video currentVideo = videoDAO.findById(videoId);
        if (currentVideo == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            response.getWriter().write("{\"error\":\"Video not found\"}");
            return;
        }
        
        // Lấy video cùng category
        List<Video> relatedVideos = videoDAO.findByCategory(currentVideo.getCategory());
        
        // Lọc bỏ video hiện tại và chỉ lấy video đã hoàn thành
        relatedVideos.removeIf(v -> 
            v.getId() == videoId || 
            !"COMPLETED".equals(v.getStatus()) ||
            !"PUBLIC".equals(v.getPrivacy())
        );
        
        // Giới hạn số lượng
        if (relatedVideos.size() > maxResults) {
            relatedVideos = relatedVideos.subList(0, maxResults);
        }
        
        // Tạo JSON response
        PrintWriter out = response.getWriter();
        out.print("{\"videos\":[");
        
        boolean first = true;
        for (Video video : relatedVideos) {
            if (!first) {
                out.print(",");
            }
            first = false;
            
            out.print("{");
            out.print("\"id\":" + video.getId() + ",");
            out.print("\"title\":\"" + escapeJson(video.getTitle()) + "\",");
            out.print("\"thumbnail\":\"" + escapeJson(video.getThumbnailPath() != null ? video.getThumbnailPath() : "") + "\",");
            out.print("\"duration\":" + video.getDuration() + ",");
            out.print("\"views\":" + video.getViews());
            out.print("}");
        }
        
        out.print("]}");
        out.flush();
    }
    
    /**
     * Escape JSON special characters
     */
    private String escapeJson(String str) {
        if (str == null) {
            return "";
        }
        return str.replace("\\", "\\\\")
                  .replace("\"", "\\\"")
                  .replace("\n", "\\n")
                  .replace("\r", "\\r")
                  .replace("\t", "\\t");
    }
}
