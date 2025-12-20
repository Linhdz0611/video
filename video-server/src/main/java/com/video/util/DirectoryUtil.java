package com.video.util;

import java.io.File;
import java.io.IOException;

/**
 * Directory initialization utility
 * Ensures all required directories exist with proper permissions
 */
public class DirectoryUtil {
    
    private static final String[] REQUIRED_DIRS = {
        "uploads/originals",
        "uploads/processed/144p",
        "uploads/processed/360p",
        "uploads/processed/720p",
        "uploads/thumbnails"
    };
    
    /**
     * Initialize all required directories
     * @param webappPath The webapp root path
     * @return true if all directories are ready, false otherwise
     */
    public static boolean initializeDirectories(String webappPath) {
        if (webappPath == null || webappPath.isEmpty()) {
            System.err.println("[DirectoryUtil] Invalid webapp path");
            return false;
        }
        
        boolean allCreated = true;
        
        for (String dir : REQUIRED_DIRS) {
            String fullPath = webappPath + File.separator + dir;
            File directory = new File(fullPath);
            
            if (!directory.exists()) {
                System.out.println("[DirectoryUtil] Creating directory: " + fullPath);
                boolean created = directory.mkdirs();
                
                if (!created) {
                    System.err.println("[DirectoryUtil] Failed to create directory: " + fullPath);
                    allCreated = false;
                } else {
                    System.out.println("[DirectoryUtil] Directory created successfully: " + fullPath);
                }
            } else {
                System.out.println("[DirectoryUtil] Directory already exists: " + fullPath);
            }
            
            // Check write permission
            if (directory.exists() && !directory.canWrite()) {
                System.err.println("[DirectoryUtil] No write permission for directory: " + fullPath);
                allCreated = false;
            }
        }
        
        return allCreated;
    }
    
    /**
     * Create a specific directory if it doesn't exist
     * @param webappPath The webapp root path
     * @param relativePath The relative path from webapp root
     * @return true if directory exists or was created successfully
     */
    public static boolean ensureDirectory(String webappPath, String relativePath) {
        String fullPath = webappPath + File.separator + relativePath;
        File directory = new File(fullPath);
        
        if (!directory.exists()) {
            boolean created = directory.mkdirs();
            if (created) {
                System.out.println("[DirectoryUtil] Created directory: " + fullPath);
            } else {
                System.err.println("[DirectoryUtil] Failed to create directory: " + fullPath);
            }
            return created;
        }
        
        return true;
    }
    
    /**
     * Check if directory is writable
     * @param path The directory path to check
     * @return true if directory exists and is writable
     */
    public static boolean isWritable(String path) {
        File dir = new File(path);
        if (!dir.exists()) {
            return false;
        }
        
        if (!dir.isDirectory()) {
            return false;
        }
        
        if (!dir.canWrite()) {
            return false;
        }
        
        // Try to create a temp file
        try {
            File tempFile = File.createTempFile("test_", ".tmp", dir);
            boolean deleted = tempFile.delete();
            if (!deleted) {
                System.err.println("[DirectoryUtil] Failed to delete temp file: " + tempFile.getAbsolutePath());
            }
            return true;
        } catch (IOException e) {
            System.err.println("[DirectoryUtil] Cannot write to directory: " + path);
            return false;
        }
    }
    
    /**
     * Get directory size in bytes
     * @param directory The directory to measure
     * @return Total size in bytes
     */
    public static long getDirectorySize(File directory) {
        long size = 0;
        
        if (directory.exists() && directory.isDirectory()) {
            File[] files = directory.listFiles();
            if (files != null) {
                for (File file : files) {
                    if (file.isFile()) {
                        size += file.length();
                    } else if (file.isDirectory()) {
                        size += getDirectorySize(file);
                    }
                }
            }
        }
        
        return size;
    }
    
    /**
     * Clean up old temporary files
     * @param directory The directory to clean
     * @param olderThanMs Files older than this (in milliseconds) will be deleted
     * @return Number of files deleted
     */
    public static int cleanupOldFiles(File directory, long olderThanMs) {
        int deleted = 0;
        long now = System.currentTimeMillis();
        
        if (directory.exists() && directory.isDirectory()) {
            File[] files = directory.listFiles();
            if (files != null) {
                for (File file : files) {
                    if (file.isFile() && (now - file.lastModified()) > olderThanMs) {
                        if (file.delete()) {
                            deleted++;
                            System.out.println("[DirectoryUtil] Deleted old file: " + file.getName());
                        }
                    }
                }
            }
        }
        
        return deleted;
    }
}
