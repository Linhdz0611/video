package com.video.controller;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * HLS Servlet - Serves HLS files (.m3u8 playlists and .ts segments)
 */
@WebServlet("/hls/*")
public class HLSServlet extends HttpServlet {
    private static final String HLS_BASE_DIR = "uploads/hls";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String videoIdStr = req.getParameter("videoId");
        String file = req.getParameter("file");
        String pathInfo = req.getPathInfo();
        
        String filePath;
        
        // Support both query parameters and path info
        if (videoIdStr != null && file != null) {
            // Query parameter mode: /hls?videoId=1&file=master.m3u8
            // CRITICAL FIX: Normalize backslashes to forward slashes (Windows path separator issue)
            // Browser may send: video_56\720p/segment_000.ts from old .m3u8 files
            String normalizedFile = file.replace("\\", "/");
            filePath = "video_" + videoIdStr + File.separator + normalizedFile;
        } else if (pathInfo != null && !pathInfo.equals("/")) {
            // Path info mode: /hls/video_1/master.m3u8
            filePath = pathInfo.substring(1).replace("\\", "/");
        } else {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid HLS path. Use ?videoId=X&file=Y or /hls/path/to/file");
            return;
        }
        
        // Security: prevent directory traversal
        if (filePath.contains("..") || filePath.contains("//")) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid path");
            return;
        }

        String realPath = getServletContext().getRealPath("");
        File hlsFile = new File(realPath, HLS_BASE_DIR + File.separator + filePath.replace("/", File.separator));

        if (!hlsFile.exists() || !hlsFile.isFile()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "HLS file not found");
            return;
        }

        // Set appropriate content type
        String fileName = hlsFile.getName().toLowerCase();
        if (fileName.endsWith(".m3u8")) {
            resp.setContentType("application/vnd.apple.mpegurl");
            resp.setCharacterEncoding("UTF-8");
            resp.setHeader("Content-Disposition", "inline; filename=\"" + hlsFile.getName() + "\"");
            // For HLS playlists, don't cache aggressively
            resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
            resp.setHeader("Pragma", "no-cache");
            resp.setHeader("Expires", "0");
        } else if (fileName.endsWith(".ts")) {
            resp.setContentType("video/mp2t");
            // Cache segments
            resp.setHeader("Cache-Control", "public, max-age=3600");
        } else {
            resp.setContentType("application/octet-stream");
        }

        // Set CORS headers for HLS
        resp.setHeader("Access-Control-Allow-Origin", "*");
        resp.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
        resp.setHeader("Access-Control-Allow-Headers", "Range, Content-Type");
        
        // Support range requests for segments
        if (fileName.endsWith(".ts")) {
            resp.setHeader("Accept-Ranges", "bytes");
        }

        // For .m3u8 files, fix relative paths in playlist
        if (fileName.endsWith(".m3u8")) {
            // Read playlist content
            StringBuilder content = new StringBuilder();
            try (java.io.BufferedReader reader = new java.io.BufferedReader(
                    new java.io.InputStreamReader(new FileInputStream(hlsFile), "UTF-8"))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    // Fix relative paths in master playlist - support both old (v0/index.m3u8) and new (144p/144p.m3u8) formats
                    if (!line.startsWith("#") && !line.isEmpty() && line.contains(".m3u8") && !line.startsWith("http")) {
                        // Convert relative path to absolute URL
                        String videoId = extractVideoIdFromPath(filePath);
                        if (videoId != null) {
                            String baseUrl = req.getScheme() + "://" + req.getServerName() + ":" + 
                                           req.getServerPort() + req.getContextPath();
                            line = baseUrl + "/hls?videoId=" + videoId + "&file=" + line;
                        }
                    } else if (line.endsWith(".ts") && !line.startsWith("http") && !line.startsWith("#")) {
                        // Fix segment paths
                        String videoId = extractVideoIdFromPath(filePath);
                        if (videoId != null) {
                            String baseUrl = req.getScheme() + "://" + req.getServerName() + ":" + 
                                           req.getServerPort() + req.getContextPath();
                            // Get directory of current playlist (e.g., "video_1/v0" from "video_1/v0/index.m3u8")
                            String playlistDir = filePath.substring(0, filePath.lastIndexOf('/'));
                            if (playlistDir.isEmpty()) {
                                playlistDir = "video_" + videoId;
                            }
                            line = baseUrl + "/hls?videoId=" + videoId + "&file=" + playlistDir + "/" + line;
                        }
                    }
                    content.append(line).append("\n");
                }
            }
            
            // Write modified content
            byte[] contentBytes = content.toString().getBytes("UTF-8");
            resp.setContentLength(contentBytes.length);
            try (OutputStream out = resp.getOutputStream()) {
                out.write(contentBytes);
                out.flush();
            }
        } else {
            // Stream binary files (segments)
            try (FileInputStream fis = new FileInputStream(hlsFile);
                 OutputStream out = resp.getOutputStream()) {
                byte[] buffer = new byte[8192];
                int bytesRead;
                while ((bytesRead = fis.read(buffer)) != -1) {
                    out.write(buffer, 0, bytesRead);
                }
                out.flush();
            }
        }
    }
    
    private String extractVideoIdFromPath(String filePath) {
        // Extract video ID from path like "video_1/master.m3u8" or "video_1/v0/index.m3u8"
        java.util.regex.Pattern pattern = java.util.regex.Pattern.compile("video_(\\d+)");
        java.util.regex.Matcher matcher = pattern.matcher(filePath);
        if (matcher.find()) {
            return matcher.group(1);
        }
        return null;
    }
}

