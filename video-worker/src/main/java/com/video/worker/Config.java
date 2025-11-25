package com.video.worker;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

public class Config {
    private String serverHost;
    private int serverTcpPort;
    private int serverUdpPort;
    private String workerName;
    private int workerTcpPort;
    private int maxConcurrentJobs;
    private String ffmpegPath;
    private String serverUploadDir;

    /**
     * Load config from classpath (inside JAR)
     */
    public static Config load(String resourceName) throws IOException {
        Properties props = new Properties();
        // Load from classpath resources (works in both JAR and filesystem)
        try (InputStream is = Config.class.getClassLoader().getResourceAsStream(resourceName)) {
            if (is == null) {
                throw new IOException("Resource not found: " + resourceName);
            }
            props.load(is);
        }
        return fromProperties(props);
    }

    /**
     * Load config from external file (outside JAR)
     */
    public static Config loadFromFile(String filePath) throws IOException {
        Properties props = new Properties();
        try (FileInputStream fis = new FileInputStream(filePath)) {
            props.load(fis);
        }
        return fromProperties(props);
    }

    /**
     * Parse properties into Config object
     */
    private static Config fromProperties(Properties props) {
        Config config = new Config();
        config.serverHost = props.getProperty("server.host", "localhost");
        config.serverTcpPort = Integer.parseInt(props.getProperty("server.tcp.port", "9000"));
        config.serverUdpPort = Integer.parseInt(props.getProperty("server.udp.port", "9001"));
        config.workerName = props.getProperty("worker.name", "worker-001");
        config.workerTcpPort = Integer.parseInt(props.getProperty("worker.tcp.port", "9002"));
        config.maxConcurrentJobs = Integer.parseInt(props.getProperty("worker.max.concurrent.jobs", "3"));
        config.ffmpegPath = props.getProperty("ffmpeg.path", "ffmpeg");
        config.serverUploadDir = props.getProperty("server.upload.dir", "../video-server/src/main/webapp");
        return config;
    }

    // Getters
    public String getServerHost() { return serverHost; }
    public int getServerTcpPort() { return serverTcpPort; }
    public int getServerUdpPort() { return serverUdpPort; }
    public String getWorkerName() { return workerName; }
    public int getWorkerTcpPort() { return workerTcpPort; }
    public int getMaxConcurrentJobs() { return maxConcurrentJobs; }
    public String getFfmpegPath() { return ffmpegPath; }
    public String getServerUploadDir() { return serverUploadDir; }
}