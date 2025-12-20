package com.video.listener;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

import com.video.util.DirectoryUtil;

/**
 * Application initialization listener
 * Sets up required directories and resources when the application starts
 */
@WebListener
public class AppInitListener implements ServletContextListener {
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("==============================================");
        System.out.println("Video Processing System - Starting...");
        System.out.println("==============================================");
        
        // Get webapp path
        String webappPath = sce.getServletContext().getRealPath("");
        System.out.println("Webapp path: " + webappPath);
        
        if (webappPath == null || webappPath.isEmpty()) {
            System.err.println("WARNING: Cannot get webapp real path!");
            webappPath = System.getProperty("user.dir") + "/webapp";
            System.out.println("Using fallback path: " + webappPath);
        }
        
        // Initialize directories
        System.out.println("\n--- Initializing Directories ---");
        boolean success = DirectoryUtil.initializeDirectories(webappPath);
        
        if (success) {
            System.out.println("✓ All directories initialized successfully");
        } else {
            System.err.println("✗ Some directories failed to initialize");
            System.err.println("  Please check file permissions and disk space");
        }
        
        // Check write permissions
        System.out.println("\n--- Checking Permissions ---");
        String uploadDir = webappPath + "/uploads/originals";
        if (DirectoryUtil.isWritable(uploadDir)) {
            System.out.println("✓ Upload directory is writable");
        } else {
            System.err.println("✗ Upload directory is NOT writable: " + uploadDir);
            System.err.println("  Video uploads will fail!");
        }
        
        System.out.println("\n==============================================");
        System.out.println("Video Processing System - Ready!");
        System.out.println("==============================================\n");
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("\n==============================================");
        System.out.println("Video Processing System - Shutting down...");
        System.out.println("==============================================");
    }
}
