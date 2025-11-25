package com.video.servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.nio.file.*;
import java.nio.channels.*;

/**
 * Optimized download servlet with:
 * - Efficient file streaming using NIO
 * - Range request support for video seeking
 * - Proper MIME type detection
 * - Large file handling (>2GB)
 */
@WebServlet("/download")
public class DownloadServlet extends HttpServlet {

    private static final int BUFFER_SIZE = 8192; // 8KB buffer for streaming
    private static final long MAX_FILE_SIZE = 5L * 1024 * 1024 * 1024; // 5GB limit

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String filePath = req.getParameter("file");
        if (filePath == null || filePath.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "File path required");
            return;
        }

        // Security: prevent directory traversal attacks
        if (filePath.contains("..") || filePath.contains("\\..") || filePath.contains("/..")) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid file path");
            return;
        }

        String fullPath = getServletContext().getRealPath("") + File.separator + filePath;
        File file = new File(fullPath);

        if (!file.exists() || !file.isFile()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
            return;
        }

        if (file.length() > MAX_FILE_SIZE) {
            resp.sendError(HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE,
                "File too large for download");
            return;
        }

        // Detect MIME type
        String mimeType = getServletContext().getMimeType(file.getName());
        if (mimeType == null) {
            mimeType = detectMimeType(file.getName());
        }
        resp.setContentType(mimeType);

        // Set content length (use long for files >2GB)
        long fileLength = file.length();
        resp.setContentLengthLong(fileLength);

        // Set filename for download
        String fileName = file.getName();
        String disposition = mimeType.startsWith("video/") ? "inline" : "attachment";
        resp.setHeader("Content-Disposition",
            disposition + "; filename=\"" + fileName + "\"");

        // Enable caching for video files
        if (mimeType.startsWith("video/")) {
            resp.setHeader("Cache-Control", "public, max-age=3600");
            resp.setHeader("Accept-Ranges", "bytes");
        }

        // Check for range request (for video seeking)
        String rangeHeader = req.getHeader("Range");
        if (rangeHeader != null && rangeHeader.startsWith("bytes=")) {
            handleRangeRequest(file, rangeHeader, resp);
        } else {
            // Full file download with efficient streaming
            streamFile(file, resp);
        }
    }

    /**
     * Stream entire file efficiently using NIO
     */
    private void streamFile(File file, HttpServletResponse resp) throws IOException {
        resp.setStatus(HttpServletResponse.SC_OK);

        try (FileInputStream fis = new FileInputStream(file);
             FileChannel inChannel = fis.getChannel();
             OutputStream out = resp.getOutputStream()) {

            // Use NIO for efficient transfer
            long position = 0;
            long remaining = file.length();

            while (remaining > 0) {
                long transferred = inChannel.transferTo(position, BUFFER_SIZE,
                    Channels.newChannel(out));
                if (transferred == 0) {
                    break;
                }
                position += transferred;
                remaining -= transferred;
            }

            out.flush();
        }
    }

    /**
     * Handle HTTP range requests for video seeking
     */
    private void handleRangeRequest(File file, String rangeHeader, HttpServletResponse resp)
            throws IOException {

        long fileLength = file.length();

        // Parse range header: "bytes=start-end"
        String[] ranges = rangeHeader.substring(6).split("-");
        long start = Long.parseLong(ranges[0]);
        long end = ranges.length > 1 && !ranges[1].isEmpty()
            ? Long.parseLong(ranges[1])
            : fileLength - 1;

        // Validate range
        if (start > end || start < 0 || end >= fileLength) {
            resp.setStatus(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
            resp.setHeader("Content-Range", "bytes */" + fileLength);
            return;
        }

        long contentLength = end - start + 1;

        // Set partial content response
        resp.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
        resp.setContentLengthLong(contentLength);
        resp.setHeader("Content-Range",
            String.format("bytes %d-%d/%d", start, end, fileLength));

        // Stream the requested range
        try (RandomAccessFile raf = new RandomAccessFile(file, "r");
             OutputStream out = resp.getOutputStream()) {

            raf.seek(start);
            byte[] buffer = new byte[BUFFER_SIZE];
            long remaining = contentLength;

            while (remaining > 0) {
                int toRead = (int) Math.min(buffer.length, remaining);
                int bytesRead = raf.read(buffer, 0, toRead);

                if (bytesRead == -1) {
                    break;
                }

                out.write(buffer, 0, bytesRead);
                remaining -= bytesRead;
            }

            out.flush();
        }
    }

    /**
     * Detect MIME type from file extension
     */
    private String detectMimeType(String fileName) {
        String extension = fileName.substring(fileName.lastIndexOf('.') + 1).toLowerCase();

        switch (extension) {
            case "mp4": return "video/mp4";
            case "avi": return "video/x-msvideo";
            case "mov": return "video/quicktime";
            case "mkv": return "video/x-matroska";
            case "webm": return "video/webm";
            case "flv": return "video/x-flv";
            case "wmv": return "video/x-ms-wmv";
            case "jpg":
            case "jpeg": return "image/jpeg";
            case "png": return "image/png";
            case "gif": return "image/gif";
            default: return "application/octet-stream";
        }
    }
}