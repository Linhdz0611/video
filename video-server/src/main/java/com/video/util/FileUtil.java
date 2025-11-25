package com.video.util;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;

public class FileUtil {
    /**
     * Create directory if it doesn't exist
     * @param dirPath Directory path
     * @return true if directory exists or was created
     */
    public static boolean ensureDirectoryExists(String dirPath) {
        File dir = new File(dirPath);
        if (!dir.exists()) {
            return dir.mkdirs();
        }
        return true;
    }

    /**
     * Get human-readable file size
     * @param bytes File size in bytes
     * @return Formatted file size (e.g., "1.5 MB")
     */
    public static String formatFileSize(long bytes) {
        if (bytes <= 0) return "0 B";
        final String[] units = new String[]{"B", "KB", "MB", "GB", "TB"};
        int digitGroups = (int) (Math.log10(bytes) / Math.log10(1024));
        return String.format("%.2f %s", bytes / Math.pow(1024, digitGroups),
                units[digitGroups]);
    }

    /**
     * Validate video file extension
     * @param filename Filename to validate
     * @return true if file is MP4
     */
    public static boolean isValidVideoFile(String filename) {
        return filename != null && filename.toLowerCase().endsWith(".mp4");
    }

    /**
     * Delete file safely
     * @param filePath File path to delete
     * @return true if file was deleted
     */
    public static boolean deleteFile(String filePath) {
        try {
            return Files.deleteIfExists(Paths.get(filePath));
        } catch (IOException e) {
            System.err.println("Error deleting file: " + e.getMessage());
            return false;
        }
    }

    /**
     * Get file extension
     * @param filename Filename
     * @return File extension (e.g., "mp4")
     */
    public static String getExtension(String filename) {
        if (filename == null || !filename.contains(".")) {
            return "";
        }
        return filename.substring(filename.lastIndexOf(".") + 1).toLowerCase();
    }
}
