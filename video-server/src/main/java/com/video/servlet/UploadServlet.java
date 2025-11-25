package com.video.servlet;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.video.dao.JobDAO;
import com.video.dao.VideoDAO;
import com.video.model.Job;
import com.video.model.Video;

@WebServlet("/upload")
@MultipartConfig(
        maxFileSize = 500 * 1024 * 1024,      // 500 MB
        maxRequestSize = 500 * 1024 * 1024,
        fileSizeThreshold = 10 * 1024 * 1024  // 10 MB
)
public class UploadServlet extends HttpServlet {
    private VideoDAO videoDAO = new VideoDAO();
    private JobDAO jobDAO = new JobDAO();

    private static final String UPLOAD_DIR = "uploads/originals";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            Part filePart = req.getPart("video");
            String fileName = getFileName(filePart);

            // Validate file type
            if (!fileName.toLowerCase().endsWith(".mp4")) {
                req.setAttribute("error", "Only MP4 files are allowed");
                req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                return;
            }

            // Create upload directory if not exists
            String realPath = getServletContext().getRealPath("");
            String uploadPath = realPath + File.separator + UPLOAD_DIR;
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            // Generate unique filename
            String uniqueFileName = System.currentTimeMillis() + "_" + fileName;
            String filePath = uploadPath + File.separator + uniqueFileName;

            // Save file using input stream
            try (InputStream is = filePart.getInputStream();
                 FileOutputStream fos = new FileOutputStream(filePath)) {
                byte[] buffer = new byte[1024];
                int length;
                while ((length = is.read(buffer)) > 0) {
                    fos.write(buffer, 0, length);
                }
            }

            // Get file size
            File file = new File(filePath);
            long fileSize = file.length();

            System.out.println("=== UPLOAD DEBUG ===");
            System.out.println("ServletContext RealPath: " + realPath);
            System.out.println("Upload Path: " + uploadPath);
            System.out.println("✓ File uploaded: " + filePath + " (" + fileSize + " bytes)");
            System.out.println("===================");

            // Create video record
            Video video = new Video();
            video.setOwnerId(userId);
            video.setOriginalFilename(fileName);
            video.setOriginalPath(UPLOAD_DIR + "/" + uniqueFileName);
            video.setStatus("PENDING");
            video.setFileSize(fileSize);

            int videoId = videoDAO.create(video);

            if (videoId > 0) {
                // Create job
                Job job = new Job();
                job.setVideoId(videoId);
                job.setStatus("PENDING");
                job.setPriority(0);

                int jobId = jobDAO.create(job);

                if (jobId > 0) {
                    req.setAttribute("success", "Video uploaded successfully! " +
                            "Processing will begin shortly.");
                } else {
                    req.setAttribute("error", "Failed to create processing job");
                }
            } else {
                req.setAttribute("error", "Failed to save video information");
            }

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Upload failed: " + e.getMessage());
        }

        req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
    }

    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "";
    }
}
