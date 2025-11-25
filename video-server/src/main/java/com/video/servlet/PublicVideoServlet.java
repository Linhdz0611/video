package com.video.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.video.dao.VideoDAO;
import com.video.model.Video;

@WebServlet("/watch")
public class PublicVideoServlet extends HttpServlet {
    private VideoDAO videoDAO = new VideoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String videoIdStr = req.getParameter("v");
        if (videoIdStr == null || videoIdStr.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Video ID required");
            return;
        }

        try {
            int videoId = Integer.parseInt(videoIdStr);
            Video video = videoDAO.findById(videoId);

            if (video == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Video not found");
                return;
            }

            // Only show completed videos publicly
            if (!"COMPLETED".equals(video.getStatus())) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Video is still processing");
                return;
            }

            req.setAttribute("video", video);
            req.getRequestDispatcher("/WEB-INF/views/watch.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid video ID");
        }
    }
}
