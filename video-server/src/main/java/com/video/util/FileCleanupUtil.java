package com.video.util;

import java.io.File;
import java.io.IOException;
import java.nio.file.*;
import java.nio.file.attribute.BasicFileAttributes;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.concurrent.*;

/**
 * Utility for cleaning up temporary and old files
 * Runs periodic cleanup tasks to free disk space
 */
public class FileCleanupUtil {
    
    private static final ScheduledExecutorService scheduler = 
        Executors.newScheduledThreadPool(1, r -> {
            Thread t = new Thread(r);
            t.setName("FileCleanup-Thread");
            t.setDaemon(true);
            return t;
        });
    
    private static volatile boolean isRunning = false;
    
    /**
     * Start periodic cleanup task
     * @param uploadDir Base upload directory
     * @param intervalHours Cleanup interval in hours
     * @param maxAgeDays Delete files older than this many days
     */
    public static void startPeriodicCleanup(String uploadDir, int intervalHours, int maxAgeDays) {
        if (isRunning) {
            System.out.println("⚠ File cleanup already running");
            return;
        }
        
        isRunning = true;
        
        scheduler.scheduleAtFixedRate(() -> {
            try {
                System.out.println("🧹 Starting file cleanup...");
                long deletedCount = cleanupOldFiles(uploadDir, maxAgeDays);
                long freedSpace = cleanupTempFiles(uploadDir);
                System.out.println("✓ Cleanup complete: " + deletedCount + " files deleted, " + 
                    (freedSpace / 1024 / 1024) + " MB freed");
            } catch (Exception e) {
                System.err.println("✗ Cleanup error: " + e.getMessage());
            }
        }, intervalHours, intervalHours, TimeUnit.HOURS);
        
        System.out.println("✓ File cleanup scheduled every " + intervalHours + " hours");
    }
    
    /**
     * Clean up files older than specified days
     */
    public static long cleanupOldFiles(String baseDir, int maxAgeDays) throws IOException {
        Path basePath = Paths.get(baseDir);
        if (!Files.exists(basePath)) {
            return 0;
        }
        
        Instant cutoffTime = Instant.now().minus(maxAgeDays, ChronoUnit.DAYS);
        final long[] deletedCount = {0};
        
        Files.walkFileTree(basePath, new SimpleFileVisitor<Path>() {
            @Override
            public FileVisitResult visitFile(Path file, BasicFileAttributes attrs) {
                try {
                    // Skip if file is recent
                    if (attrs.lastModifiedTime().toInstant().isAfter(cutoffTime)) {
                        return FileVisitResult.CONTINUE;
                    }
                    
                    // Delete old file
                    Files.delete(file);
                    deletedCount[0]++;
                    System.out.println("  Deleted old file: " + file.getFileName());
                    
                } catch (IOException e) {
                    System.err.println("  Failed to delete: " + file + " - " + e.getMessage());
                }
                return FileVisitResult.CONTINUE;
            }
        });
        
        return deletedCount[0];
    }
    
    /**
     * Clean up temporary files (*.tmp, *.part, etc.)
     */
    public static long cleanupTempFiles(String baseDir) throws IOException {
        Path basePath = Paths.get(baseDir);
        if (!Files.exists(basePath)) {
            return 0;
        }
        
        final long[] freedSpace = {0};
        
        Files.walkFileTree(basePath, new SimpleFileVisitor<Path>() {
            @Override
            public FileVisitResult visitFile(Path file, BasicFileAttributes attrs) {
                String fileName = file.getFileName().toString().toLowerCase();
                
                // Check if it's a temporary file
                if (fileName.endsWith(".tmp") || 
                    fileName.endsWith(".part") || 
                    fileName.endsWith(".temp") ||
                    fileName.startsWith("~")) {
                    
                    try {
                        long size = attrs.size();
                        Files.delete(file);
                        freedSpace[0] += size;
                        System.out.println("  Deleted temp file: " + file.getFileName());
                    } catch (IOException e) {
                        System.err.println("  Failed to delete: " + file + " - " + e.getMessage());
                    }
                }
                return FileVisitResult.CONTINUE;
            }
        });
        
        return freedSpace[0];
    }
    
    /**
     * Delete a specific file safely
     */
    public static boolean deleteFile(String filePath) {
        try {
            File file = new File(filePath);
            if (file.exists() && file.isFile()) {
                return file.delete();
            }
        } catch (Exception e) {
            System.err.println("Failed to delete file: " + filePath + " - " + e.getMessage());
        }
        return false;
    }
    
    /**
     * Get directory size in bytes
     */
    public static long getDirectorySize(String dirPath) throws IOException {
        Path path = Paths.get(dirPath);
        if (!Files.exists(path)) {
            return 0;
        }
        
        final long[] size = {0};
        Files.walkFileTree(path, new SimpleFileVisitor<Path>() {
            @Override
            public FileVisitResult visitFile(Path file, BasicFileAttributes attrs) {
                size[0] += attrs.size();
                return FileVisitResult.CONTINUE;
            }
        });
        
        return size[0];
    }
    
    /**
     * Stop cleanup scheduler
     */
    public static void shutdown() {
        if (scheduler != null && !scheduler.isShutdown()) {
            scheduler.shutdown();
            try {
                if (!scheduler.awaitTermination(10, TimeUnit.SECONDS)) {
                    scheduler.shutdownNow();
                }
            } catch (InterruptedException e) {
                scheduler.shutdownNow();
            }
            isRunning = false;
            System.out.println("✓ File cleanup scheduler stopped");
        }
    }
}

