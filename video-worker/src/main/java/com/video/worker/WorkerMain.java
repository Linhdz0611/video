package com.video.worker;
// WorkerMain.java
// ================================================
public class WorkerMain {

    public static void main(String[] args) {
        System.out.println("===========================================");
        System.out.println("  VIDEO PROCESSING WORKER                 ");
        System.out.println("===========================================");

        try {
            // Load configuration - try external file first, then classpath
            Config config;
            java.io.File externalConfig = new java.io.File("worker.properties");
            if (externalConfig.exists()) {
                System.out.println("Loading config from: " + externalConfig.getAbsolutePath());
                config = Config.loadFromFile(externalConfig.getAbsolutePath());
            } else {
                System.out.println("Loading config from classpath (JAR)");
                config = Config.load("worker.properties");
            }

            System.out.println("Worker Name: " + config.getWorkerName());
            System.out.println("Server: " + config.getServerHost() + ":" +
                    config.getServerTcpPort());
            System.out.println("Upload Base: " + config.getServerUploadDir());
            System.out.println("FFmpeg Path: " + config.getFfmpegPath());

            // Verify FFmpeg installation
            if (!FFmpegExecutor.isInstalled(config.getFfmpegPath())) {
                System.err.println("ERROR: FFmpeg not found at " + config.getFfmpegPath());
                System.err.println("Please install FFmpeg and update worker.properties");
                System.exit(1);
            }

            System.out.println("FFmpeg: OK");
            System.out.println("-------------------------------------------");

            // Create TCP client
            TCPClient client = new TCPClient(config);

            // Add shutdown hook
            Runtime.getRuntime().addShutdownHook(new Thread(() -> {
                System.out.println("\nShutting down worker...");
                client.shutdown();
            }));

            // Connect and run with reconnection logic
            while (true) {
                try {
                    client.connect();
                    client.run();
                } catch (Exception e) {
                    System.err.println("Connection lost or failed: " + e.getClass().getName() + ": " + e.getMessage());
                    e.printStackTrace();
                }
                
                System.out.println("Reconnecting in 5 seconds...");
                try {
                    Thread.sleep(5000);
                } catch (InterruptedException ie) {
                    Thread.currentThread().interrupt();
                    break;
                }
            }

        } catch (Exception e) {
            System.err.println("Worker initialization failed: " + e.getMessage());
            System.err.println("Stack trace: " + e.toString());
            System.exit(1);
        }
    }
}