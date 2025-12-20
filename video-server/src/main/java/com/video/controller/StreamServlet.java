package com.video.controller;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.RandomAccessFile;

import javax.servlet.ServletException;
import javax.servlet.ServletOutputStream;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Stream Servlet - Handles video streaming with range support
 */
@WebServlet("/stream")
public class StreamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String file = req.getParameter("file");
        if (file == null || file.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // Security: prevent directory traversal
        if (file.contains("..") || file.contains("//")) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // Get the webapp root path
        String webappPath = getServletContext().getRealPath("");
        File videoFile = new File(webappPath, file);

        // Security: ensure file is within webapp directory
        String filePath = videoFile.getCanonicalPath();
        String webappPath2 = new File(webappPath).getCanonicalPath();
        if (!filePath.startsWith(webappPath2)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // Check if file exists
        if (!videoFile.exists() || !videoFile.isFile()) {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        long fileSize = videoFile.length();

        // Check if range request (for seeking)
        String range = req.getHeader("Range");
        if (range != null && range.startsWith("bytes=")) {
            handleRangeRequest(resp, videoFile, range, fileSize);
        } else {
            // Normal request - full file
            resp.setContentType("video/mp4");
            resp.setContentLengthLong(fileSize);
            resp.setHeader("Accept-Ranges", "bytes");
            resp.setHeader("Content-Disposition", "inline; filename=\"" + videoFile.getName() + "\"");

            try (FileInputStream fis = new FileInputStream(videoFile);
                 ServletOutputStream out = resp.getOutputStream()) {
                byte[] buffer = new byte[8192]; // 8KB buffer
                int bytesRead;
                while ((bytesRead = fis.read(buffer)) != -1) {
                    out.write(buffer, 0, bytesRead);
                }
                out.flush();
            }
        }
    }

    private void handleRangeRequest(HttpServletResponse resp, File videoFile, String range, long fileSize)
            throws IOException {
        // Parse range header: Range: bytes=0-1024
        String[] parts = range.replace("bytes=", "").split("-");
        long start = Long.parseLong(parts[0]);
        long end = (parts.length > 1 && !parts[1].isEmpty()) ? Long.parseLong(parts[1]) : fileSize - 1;

        if (start > end || start >= fileSize) {
            resp.setStatus(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
            resp.setHeader("Content-Range", "bytes */" + fileSize);
            return;
        }

        long contentLength = end - start + 1;

        resp.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
        resp.setContentType("video/mp4");
        resp.setContentLengthLong(contentLength);
        resp.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + fileSize);
        resp.setHeader("Accept-Ranges", "bytes");
        resp.setHeader("Content-Disposition", "inline; filename=\"" + videoFile.getName() + "\"");

        try (RandomAccessFile raf = new RandomAccessFile(videoFile, "r");
             ServletOutputStream out = resp.getOutputStream()) {
            raf.seek(start);
            byte[] buffer = new byte[8192]; // 8KB buffer
            long remaining = contentLength;
            int bytesRead;

            while (remaining > 0 && (bytesRead = raf.read(buffer, 0, (int) Math.min(buffer.length, remaining))) != -1) {
                out.write(buffer, 0, bytesRead);
                remaining -= bytesRead;
            }
            out.flush();
        }
    }
}

