package com.video.servlet;

import com.video.dao.*;
import com.video.model.*;
import org.mindrot.jbcrypt.BCrypt;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.util.*;
@WebServlet("/videos")
public class VideoListServlet extends HttpServlet {
    private VideoDAO videoDAO = new VideoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        List<Video> videos;
        if ("ADMIN".equals(role)) {
            // Admin can see all videos - would need a findAll() method
            videos = videoDAO.findByOwnerId(userId);
        } else {
            videos = videoDAO.findByOwnerId(userId);
        }

        req.setAttribute("videos", videos);
        req.getRequestDispatcher("/WEB-INF/views/video-list.jsp").forward(req, resp);
    }
}

