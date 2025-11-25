package com.video.util;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Centralized logging utility with consistent formatting
 * Provides structured logging for better debugging and monitoring
 */
public class LogUtil {
    
    private static final DateTimeFormatter TIMESTAMP_FORMAT = 
        DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS");
    
    private static LogLevel currentLevel = LogLevel.INFO;
    
    public enum LogLevel {
        DEBUG(0), INFO(1), WARN(2), ERROR(3);
        
        private final int priority;
        
        LogLevel(int priority) {
            this.priority = priority;
        }
        
        public boolean shouldLog(LogLevel configuredLevel) {
            return this.priority >= configuredLevel.priority;
        }
    }
    
    /**
     * Set global log level
     */
    public static void setLogLevel(LogLevel level) {
        currentLevel = level;
        info("LogUtil", "Log level set to: " + level);
    }
    
    /**
     * Debug level logging
     */
    public static void debug(String component, String message) {
        log(LogLevel.DEBUG, component, message, null);
    }
    
    public static void debug(String component, String message, Object... args) {
        log(LogLevel.DEBUG, component, String.format(message, args), null);
    }
    
    /**
     * Info level logging
     */
    public static void info(String component, String message) {
        log(LogLevel.INFO, component, message, null);
    }
    
    public static void info(String component, String message, Object... args) {
        log(LogLevel.INFO, component, String.format(message, args), null);
    }
    
    /**
     * Warning level logging
     */
    public static void warn(String component, String message) {
        log(LogLevel.WARN, component, message, null);
    }
    
    public static void warn(String component, String message, Throwable t) {
        log(LogLevel.WARN, component, message, t);
    }
    
    /**
     * Error level logging
     */
    public static void error(String component, String message) {
        log(LogLevel.ERROR, component, message, null);
    }
    
    public static void error(String component, String message, Throwable t) {
        log(LogLevel.ERROR, component, message, t);
    }
    
    /**
     * Log with context (user, job, worker IDs)
     */
    public static void logWithContext(LogLevel level, String component, 
                                     String message, Integer userId, Integer jobId, Integer workerId) {
        StringBuilder sb = new StringBuilder(message);
        
        if (userId != null) {
            sb.append(" [userId=").append(userId).append("]");
        }
        if (jobId != null) {
            sb.append(" [jobId=").append(jobId).append("]");
        }
        if (workerId != null) {
            sb.append(" [workerId=").append(workerId).append("]");
        }
        
        log(level, component, sb.toString(), null);
    }
    
    /**
     * Log performance metrics
     */
    public static void logPerformance(String component, String operation, long durationMs) {
        String level = durationMs > 5000 ? "SLOW" : "PERF";
        info(component, "[%s] %s completed in %d ms", level, operation, durationMs);
    }
    
    /**
     * Log SQL query (if enabled)
     */
    public static void logQuery(String sql, Object... params) {
        if (currentLevel == LogLevel.DEBUG) {
            StringBuilder sb = new StringBuilder("SQL: ").append(sql);
            if (params != null && params.length > 0) {
                sb.append(" | Params: ");
                for (int i = 0; i < params.length; i++) {
                    if (i > 0) sb.append(", ");
                    sb.append(params[i]);
                }
            }
            debug("Database", sb.toString());
        }
    }
    
    /**
     * Core logging method
     */
    private static void log(LogLevel level, String component, String message, Throwable t) {
        if (!level.shouldLog(currentLevel)) {
            return;
        }
        
        String timestamp = LocalDateTime.now().format(TIMESTAMP_FORMAT);
        String threadName = Thread.currentThread().getName();
        
        String logMessage = String.format("[%s] [%s] [%s] [%s] %s",
            timestamp, level, threadName, component, message);
        
        // Output to appropriate stream
        if (level == LogLevel.ERROR) {
            System.err.println(logMessage);
            if (t != null) {
                t.printStackTrace(System.err);
            }
        } else {
            System.out.println(logMessage);
            if (t != null) {
                t.printStackTrace(System.out);
            }
        }
    }
    
    /**
     * Format file size for logging
     */
    public static String formatFileSize(long bytes) {
        if (bytes < 1024) return bytes + " B";
        int exp = (int) (Math.log(bytes) / Math.log(1024));
        String pre = "KMGTPE".charAt(exp - 1) + "";
        return String.format("%.2f %sB", bytes / Math.pow(1024, exp), pre);
    }
    
    /**
     * Format duration for logging
     */
    public static String formatDuration(long milliseconds) {
        long seconds = milliseconds / 1000;
        long minutes = seconds / 60;
        long hours = minutes / 60;
        
        if (hours > 0) {
            return String.format("%dh %dm %ds", hours, minutes % 60, seconds % 60);
        } else if (minutes > 0) {
            return String.format("%dm %ds", minutes, seconds % 60);
        } else {
            return String.format("%d.%03ds", seconds, milliseconds % 1000);
        }
    }
}

