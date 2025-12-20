package com.video.controller;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.bo.VideoBO;
import com.video.model.Video;

/**
 * Chunk Upload Servlet - Handles resumable file uploads
 */
@WebServlet("/upload/*")
@MultipartConfig(
    maxFileSize = 500 * 1024 * 1024,
    maxRequestSize = 500 * 1024 * 1024
)
public class ChunkUploadServlet extends HttpServlet {
    private VideoBO videoBO = new VideoBO();
    private Gson gson = new Gson();
    
    private static final Map<String, UploadSession> uploadSessions = new ConcurrentHashMap<>();
    private static final String UPLOAD_DIR = "uploads/originals";
    private static final String CHUNK_DIR = "uploads/chunks";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo == null) {
            // Fallback to regular upload
            handleRegularUpload(req, resp);
            return;
        }

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        try {
            if (pathInfo.equals("/init")) {
                handleInit(req, resp);
            } else if (pathInfo.equals("/chunk")) {
                handleChunk(req, resp);
            } else if (pathInfo.equals("/finalize")) {
                handleFinalize(req, resp);
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            JsonObject error = new JsonObject();
            error.addProperty("error", e.getMessage());
            resp.getWriter().write(gson.toJson(error));
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo != null && pathInfo.equals("/progress")) {
            handleProgress(req, resp);
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleInit(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        StringBuilder jsonBody = new StringBuilder();
        try (InputStream is = req.getInputStream()) {
            byte[] buffer = new byte[1024];
            int bytesRead;
            while ((bytesRead = is.read(buffer)) != -1) {
                jsonBody.append(new String(buffer, 0, bytesRead));
            }
        }

        JsonObject request = gson.fromJson(jsonBody.toString(), JsonObject.class);
        String filename = request.get("filename").getAsString();
        long fileSize = request.get("fileSize").getAsLong();
        int totalChunks = request.get("totalChunks").getAsInt();

        if (!filename.toLowerCase().endsWith(".mp4")) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Only MP4 files are allowed");
            resp.getWriter().write(gson.toJson(error));
            return;
        }

        String uploadId = UUID.randomUUID().toString();
        String realPath = getServletContext().getRealPath("");
        String chunkPath = realPath + File.separator + CHUNK_DIR + File.separator + uploadId;
        new File(chunkPath).mkdirs();

        UploadSession sessionData = new UploadSession();
        sessionData.uploadId = uploadId;
        sessionData.userId = (Integer) session.getAttribute("userId");
        sessionData.filename = filename;
        sessionData.fileSize = fileSize;
        sessionData.totalChunks = totalChunks;
        sessionData.chunkPath = chunkPath;
        sessionData.uploadedChunks = new boolean[totalChunks];
        
        // Store metadata from request
        if (request.has("title")) {
            sessionData.title = request.get("title").getAsString();
        }
        if (request.has("description")) {
            sessionData.description = request.get("description").getAsString();
        }
        if (request.has("category")) {
            sessionData.category = request.get("category").getAsString();
        }
        if (request.has("tags")) {
            sessionData.tags = request.get("tags").getAsString();
        }
        if (request.has("privacy")) {
            sessionData.privacy = request.get("privacy").getAsString();
        }

        uploadSessions.put(uploadId, sessionData);

        JsonObject response = new JsonObject();
        response.addProperty("uploadId", uploadId);
        resp.getWriter().write(gson.toJson(response));
    }

    private void handleChunk(HttpServletRequest req, HttpServletResponse resp) 
            throws IOException, ServletException {
        String uploadId = req.getParameter("uploadId");
        int chunkIndex = Integer.parseInt(req.getParameter("chunkIndex"));

        UploadSession session = uploadSessions.get(uploadId);
        if (session == null) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Part chunkPart = req.getPart("chunk");
        if (chunkPart == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String chunkFile = session.chunkPath + File.separator + "chunk_" + chunkIndex;
        try (InputStream is = chunkPart.getInputStream();
             FileOutputStream fos = new FileOutputStream(chunkFile)) {
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = is.read(buffer)) != -1) {
                fos.write(buffer, 0, bytesRead);
            }
        }

        session.uploadedChunks[chunkIndex] = true;

        JsonObject response = new JsonObject();
        response.addProperty("chunkIndex", chunkIndex);
        response.addProperty("status", "uploaded");
        resp.getWriter().write(gson.toJson(response));
    }

    private void handleFinalize(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        StringBuilder jsonBody = new StringBuilder();
        try (InputStream is = req.getInputStream()) {
            byte[] buffer = new byte[1024];
            int bytesRead;
            while ((bytesRead = is.read(buffer)) != -1) {
                jsonBody.append(new String(buffer, 0, bytesRead));
            }
        }

        JsonObject request = gson.fromJson(jsonBody.toString(), JsonObject.class);
        String uploadId = request.get("uploadId").getAsString();
        String filename = request.get("filename").getAsString();

        UploadSession session = uploadSessions.get(uploadId);
        if (session == null) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String realPath = getServletContext().getRealPath("");
        String uploadPath = realPath + File.separator + UPLOAD_DIR;
        new File(uploadPath).mkdirs();

        String uniqueFileName = System.currentTimeMillis() + "_" + filename;
        String finalPath = uploadPath + File.separator + uniqueFileName;

        try (FileOutputStream fos = new FileOutputStream(finalPath)) {
            for (int i = 0; i < session.totalChunks; i++) {
                String chunkFile = session.chunkPath + File.separator + "chunk_" + i;
                File chunk = new File(chunkFile);
                if (chunk.exists()) {
                    try (InputStream is = new java.io.FileInputStream(chunk)) {
                        byte[] buffer = new byte[8192];
                        int bytesRead;
                        while ((bytesRead = is.read(buffer)) != -1) {
                            fos.write(buffer, 0, bytesRead);
                        }
                    }
                    chunk.delete();
                }
            }
        }

        new File(session.chunkPath).delete();

        // Handle custom thumbnail upload if provided in finalize
        String thumbnailPath = session.thumbnailPath;
        if (request.has("thumbnailPath")) {
            thumbnailPath = request.get("thumbnailPath").getAsString();
        }

        Video video = new Video();
        video.setOwnerId(session.userId);
        video.setOriginalFilename(filename);
        video.setOriginalPath(UPLOAD_DIR + "/" + uniqueFileName);
        video.setStatus("PENDING");
        video.setFileSize(new File(finalPath).length());
        
        // Set metadata
        if (session.title != null && !session.title.trim().isEmpty()) {
            video.setTitle(session.title.trim());
        } else {
            // Use filename without extension as title
            String titleFromFilename = filename.substring(0, filename.lastIndexOf('.'));
            video.setTitle(titleFromFilename);
        }
        
        if (session.description != null && !session.description.trim().isEmpty()) {
            video.setDescription(session.description.trim());
        }
        
        if (session.category != null && !session.category.trim().isEmpty()) {
            video.setCategory(session.category.trim());
        } else {
            video.setCategory("General");
        }
        
        if (session.tags != null && !session.tags.trim().isEmpty()) {
            video.setTags(session.tags.trim());
        }
        
        if (session.privacy != null && !session.privacy.trim().isEmpty()) {
            video.setPrivacy(session.privacy.trim());
        } else {
            video.setPrivacy("PUBLIC");
        }
        
        if (thumbnailPath != null && !thumbnailPath.trim().isEmpty()) {
            video.setThumbnailPath(thumbnailPath);
        }

        // Create video using BO (automatically creates job)
        int videoId = videoBO.createVideo(video);

        uploadSessions.remove(uploadId);

        JsonObject response = new JsonObject();
        response.addProperty("videoId", videoId);
        response.addProperty("status", "completed");
        resp.getWriter().write(gson.toJson(response));
    }

    private void handleProgress(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String uploadId = req.getParameter("uploadId");
        UploadSession session = uploadSessions.get(uploadId);

        if (session == null) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            JsonObject error = new JsonObject();
            error.addProperty("error", "Upload session not found");
            resp.getWriter().write(gson.toJson(error));
            return;
        }

        int uploadedCount = 0;
        List<Integer> uploadedChunkList = new ArrayList<>();
        for (int i = 0; i < session.uploadedChunks.length; i++) {
            if (session.uploadedChunks[i]) {
                uploadedCount++;
                uploadedChunkList.add(i);
            }
        }

        JsonObject response = new JsonObject();
        response.addProperty("uploadedChunks", uploadedCount);
        response.addProperty("totalChunks", session.totalChunks);
        response.addProperty("progress", (uploadedCount * 100.0) / session.totalChunks);
        
        // Return list of uploaded chunk indices for resume
        com.google.gson.JsonArray chunkArray = new com.google.gson.JsonArray();
        for (Integer chunkIndex : uploadedChunkList) {
            chunkArray.add(chunkIndex);
        }
        response.add("uploadedChunkIndices", chunkArray);
        
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write(gson.toJson(response));
    }

    private void handleRegularUpload(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {
            Part filePart = req.getPart("video");
            if (filePart == null) {
                req.setAttribute("error", "No file uploaded");
                req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                return;
            }

            String fileName = getFileName(filePart);
            if (!fileName.toLowerCase().endsWith(".mp4")) {
                req.setAttribute("error", "Only MP4 files are allowed");
                req.getRequestDispatcher("/WEB-INF/views/upload.jsp").forward(req, resp);
                return;
            }

            String realPath = getServletContext().getRealPath("");
            String uploadPath = realPath + File.separator + UPLOAD_DIR;
            new File(uploadPath).mkdirs();

            String uniqueFileName = System.currentTimeMillis() + "_" + fileName;
            String filePath = uploadPath + File.separator + uniqueFileName;

            try (InputStream is = filePart.getInputStream();
                 FileOutputStream fos = new FileOutputStream(filePath)) {
                byte[] buffer = new byte[8192];
                int length;
                while ((length = is.read(buffer)) > 0) {
                    fos.write(buffer, 0, length);
                }
            }

            // Handle custom thumbnail upload
            String thumbnailPath = null;
            Part thumbnailPart = req.getPart("thumbnail");
            if (thumbnailPart != null && thumbnailPart.getSize() > 0) {
                String thumbnailFileName = getFileName(thumbnailPart);
                if (thumbnailFileName != null && !thumbnailFileName.isEmpty()) {
                    String thumbnailExt = thumbnailFileName.substring(thumbnailFileName.lastIndexOf('.'));
                    String thumbnailDir = realPath + File.separator + "uploads" + File.separator + "thumbnails";
                    new File(thumbnailDir).mkdirs();
                    
                    String thumbnailUniqueName = "custom_" + System.currentTimeMillis() + "_" + uniqueFileName.replace(".mp4", thumbnailExt);
                    String thumbnailFilePath = thumbnailDir + File.separator + thumbnailUniqueName;
                    
                    try (InputStream thumbIs = thumbnailPart.getInputStream();
                         FileOutputStream thumbFos = new FileOutputStream(thumbnailFilePath)) {
                        byte[] buffer = new byte[8192];
                        int length;
                        while ((length = thumbIs.read(buffer)) > 0) {
                            thumbFos.write(buffer, 0, length);
                        }
                    }
                    
                    thumbnailPath = "uploads/thumbnails/" + thumbnailUniqueName;
                }
            }

            Video video = new Video();
            video.setOwnerId(userId);
            video.setOriginalFilename(fileName);
            video.setOriginalPath(UPLOAD_DIR + "/" + uniqueFileName);
            video.setStatus("PENDING");
            video.setFileSize(new File(filePath).length());
            
            // Set metadata from form
            String title = req.getParameter("title");
            if (title != null && !title.trim().isEmpty()) {
                video.setTitle(title.trim());
            } else {
                String titleFromFilename = fileName.substring(0, fileName.lastIndexOf('.'));
                video.setTitle(titleFromFilename);
            }
            
            String description = req.getParameter("description");
            if (description != null && !description.trim().isEmpty()) {
                video.setDescription(description.trim());
            }
            
            String category = req.getParameter("category");
            if (category != null && !category.trim().isEmpty()) {
                video.setCategory(category.trim());
            } else {
                video.setCategory("General");
            }
            
            String tags = req.getParameter("tags");
            if (tags != null && !tags.trim().isEmpty()) {
                video.setTags(tags.trim());
            }
            
            String privacy = req.getParameter("privacy");
            if (privacy != null && !privacy.trim().isEmpty()) {
                video.setPrivacy(privacy.trim());
            } else {
                video.setPrivacy("PUBLIC");
            }
            
            if (thumbnailPath != null) {
                video.setThumbnailPath(thumbnailPath);
            }

            // Create video using BO (automatically creates job)
            int videoId = videoBO.createVideo(video);

            if (videoId > 0) {
                req.setAttribute("success", "Video uploaded successfully! Processing will begin shortly.");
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
        if (contentDisp == null) return "";
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "";
    }

    @SuppressWarnings("unused")
    private static class UploadSession {
        String uploadId;
        int userId;
        String filename;
        long fileSize;
        int totalChunks;
        String chunkPath;
        boolean[] uploadedChunks;
        // Metadata fields
        String title;
        String description;
        String category;
        String tags;
        String privacy;
        String thumbnailPath; // Custom thumbnail path if uploaded
    }
}

