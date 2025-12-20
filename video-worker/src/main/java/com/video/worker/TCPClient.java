package com.video.worker;

import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.net.Socket;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
// ================================================
// TCPClient.java
// ================================================
public class TCPClient {
    private Config config;
    private Socket socket;
    private PrintWriter out;
    private BufferedReader in;
    private Gson gson;
    private Integer workerId;
    private boolean running = false;
    private volatile boolean drainMode = false;

    private ExecutorService jobExecutor;
    private HeartbeatSender heartbeatSender;
    private VideoProcessor videoProcessor;
    private HLSProcessor hlsProcessor;

    private int currentJobCount = 0;

    public TCPClient(Config config) {
        this.config = config;
        this.gson = new Gson();
        this.jobExecutor = Executors.newFixedThreadPool(config.getMaxConcurrentJobs());
        this.videoProcessor = new VideoProcessor(config.getFfmpegPath());
        this.hlsProcessor = new HLSProcessor(config.getFfmpegPath());
    }

    public void connect() throws IOException {
        System.out.println("Connecting to server...");

        socket = new Socket(config.getServerHost(), config.getServerTcpPort());
        out = new PrintWriter(socket.getOutputStream(), true);
        in = new BufferedReader(new InputStreamReader(socket.getInputStream()));

        System.out.println("Connected to server!");

        // Register with server
        register();

        running = true;
    }

    private void register() throws IOException {
        // Get WiFi IPv4 address (not Ethernet)
        String ipAddress = NetworkUtil.getWiFiIPv4Address();
        if (ipAddress == null || ipAddress.isEmpty()) {
            System.err.println("⚠️ Warning: Could not detect IP address, using localhost");
            ipAddress = "127.0.0.1";
        }

        JsonObject data = new JsonObject();
        data.addProperty("workerName", config.getWorkerName());
        data.addProperty("ipAddress", ipAddress);
        data.addProperty("tcpPort", config.getWorkerTcpPort());
        data.addProperty("maxConcurrentJobs", config.getMaxConcurrentJobs());

        ProtocolMessage message = new ProtocolMessage("REGISTER", data);
        sendMessage(message);

        System.out.println("  Waiting for registration response...");
        
        // Wait for acknowledgment
        String response = in.readLine();
        if (response == null || response.isEmpty()) {
            throw new IOException("No response from server during registration");
        }
        
        System.out.println("  Registration response: " + response);
        
        ProtocolMessage ackMsg = gson.fromJson(response, ProtocolMessage.class);

        if ("REGISTER_ACK".equals(ackMsg.getType())) {
            if (ackMsg.getData() != null && ackMsg.getData().has("workerId")) {
                this.workerId = ackMsg.getData().get("workerId").getAsInt();
                
                // Validate worker ID
                if (this.workerId <= 0) {
                    System.err.println("❌ ERROR: Invalid worker ID received: " + workerId);
                    throw new IOException("Invalid worker ID: " + workerId);
                }
                
                System.out.println("✅ Registration successful! Worker ID: " + workerId);

                // Start heartbeat sender
                heartbeatSender = new HeartbeatSender(config, workerId);
                new Thread(heartbeatSender).start();
            } else {
                System.err.println("❌ ERROR: workerId not found in registration response");
                throw new IOException("Invalid registration response: no workerId");
            }
        } else if ("REGISTER_ERROR".equals(ackMsg.getType())) {
            String errorMsg = ackMsg.getData() != null && ackMsg.getData().has("message") ?
                    ackMsg.getData().get("message").getAsString() : "Unknown error";
            System.err.println("❌ Registration failed: " + errorMsg);
            throw new IOException("Registration failed: " + errorMsg);
        } else {
            throw new IOException("Unexpected registration response: " + ackMsg.getType());
        }
    }

    public void run() {
        try {
            String inputLine;
            while (running && (inputLine = in.readLine()) != null) {
                try {
                    ProtocolMessage message = gson.fromJson(inputLine, ProtocolMessage.class);
                    handleMessage(message);
                } catch (Exception e) {
                    System.err.println("Error handling message: " + e.getMessage());
                    e.printStackTrace();
                }
            }
        } catch (IOException e) {
            if (running) {
                System.err.println("Connection error: " + e.getMessage());
            }
        }
    }

    private void handleMessage(ProtocolMessage message) {
        String type = message.getType();

        switch (type) {
            case "JOB_ASSIGN":
                handleJobAssignment(message);
                break;
            case "JOB_RESULT_ACK":
                System.out.println("Job result acknowledged by server");
                break;
            case "CONTROL":
                handleControl(message);
                break;
            default:
                System.out.println("Unknown message type: " + type);
        }
    }

    private void handleControl(ProtocolMessage message) {
        try {
            if (message.getData() != null && message.getData().has("action")) {
                String action = message.getData().get("action").getAsString();
                System.out.println("Received CONTROL action: " + action);
                switch (action.toUpperCase()) {
                    case "DRAIN":
                        drainMode = true;
                        System.out.println("Worker entering DRAIN mode: will reject new jobs");
                        break;
                    case "UNDRAIN":
                        drainMode = false;
                        System.out.println("Worker leaving DRAIN mode");
                        break;
                    case "RESTART":
                        System.out.println("Worker restarting as requested by server...");
                        // Graceful shutdown
                        shutdown();
                        // Exit so external process manager can restart, or user can restart manually
                        System.exit(0);
                        break;
                    case "SHUTDOWN":
                        System.out.println("Worker shutting down as requested by server...");
                        shutdown();
                        System.exit(0);
                        break;
                    default:
                        System.out.println("Unknown control action: " + action);
                }
            }
        } catch (Exception e) {
            System.err.println("Error handling control message: " + e.getMessage());
        }
    }

    private void handleJobAssignment(ProtocolMessage message) {
        JsonObject data = message.getData();
        int jobId = data.get("jobId").getAsInt();

        System.out.println("Received job assignment: Job #" + jobId);

        // If worker is in drain mode, reject new jobs
        if (drainMode) {
            System.out.println("Worker in DRAIN mode - rejecting Job #" + jobId);
            JsonObject ackData = new JsonObject();
            ackData.addProperty("jobId", jobId);
            ackData.addProperty("status", "REJECTED");
            ProtocolMessage nack = new ProtocolMessage("JOB_ACK", ackData);
            nack.setWorkerId(workerId);
            sendMessage(nack);
            return;
        }
        // Send acknowledgment
        JsonObject ackData = new JsonObject();
        ackData.addProperty("jobId", jobId);
        ackData.addProperty("status", "ACCEPTED");

        ProtocolMessage ack = new ProtocolMessage("JOB_ACK", ackData);
        ack.setWorkerId(workerId);
        sendMessage(ack);

        // Process job in thread pool
        currentJobCount++;
        updateHeartbeatStatus();

        jobExecutor.execute(() -> {
            try {
                processJob(message);
            } finally {
                currentJobCount--;
                updateHeartbeatStatus();
            }
        });
    }

    private void processJob(ProtocolMessage message) {
        JsonObject data = message.getData();
        int jobId = data.get("jobId").getAsInt();
        int videoId = data.get("videoId").getAsInt();
        // Server now sends ABSOLUTE paths, so just use them directly!
        String inputPath = data.get("originalFilePath").getAsString();

        System.out.println("Processing Job #" + jobId + " (Video #" + videoId + ")");
        System.out.println("  Input video: " + inputPath);

        var tasks = data.getAsJsonArray("tasks");
        var results = new com.google.gson.JsonArray();

        boolean success = true;
        String errorMessage = null;

        for (int i = 0; i < tasks.size(); i++) {
            var task = tasks.get(i).getAsJsonObject();
            String taskType = task.get("type").getAsString();

            // Server now sends ABSOLUTE paths, so just use them directly!
            String outputPath = task.get("outputPath").getAsString();

            var params = task.get("params").getAsJsonObject();

            System.out.println("  Task " + (i+1) + "/" + tasks.size() + ": " + taskType);
            System.out.println("    Output: " + outputPath);

            // Send progress
            sendProgress(jobId, i, taskType, (i * 100.0 / tasks.size()));

            try {
                File outputFile = null;

                if ("THUMBNAIL".equals(taskType)) {
                    String timestamp = params.get("timestamp").getAsString();
                    outputFile = videoProcessor.createThumbnail(inputPath, outputPath, timestamp);
                } else if ("TRANSCODE".equals(taskType)) {
                    String quality = task.get("quality").getAsString();
                    int width = params.get("width").getAsInt();
                    int height = params.get("height").getAsInt();
                    String bitrate = params.get("bitrate").getAsString();

                    outputFile = videoProcessor.transcode(inputPath, outputPath,
                            width, height, bitrate);
                    
                } else if ("HLS".equals(taskType)) {
                    // Generate HLS from transcoded MP4
                    String quality = task.get("quality").getAsString();
                    String mp4InputPath = task.get("inputPath").getAsString();
                    String hlsOutputDir = outputPath;
                    int segmentTime = params.has("segmentTime") ? params.get("segmentTime").getAsInt() : 10;
                    
                    try {
                        // Create output directory
                        new File(hlsOutputDir).mkdirs();
                        
                        // Generate HLS playlist and segments
                        String playlistName = quality + ".m3u8";
                        hlsProcessor.generateHLS(mp4InputPath, hlsOutputDir, playlistName, segmentTime);
                        
                        outputFile = new File(hlsOutputDir, playlistName);
                        
                        JsonObject result = new JsonObject();
                        result.addProperty("taskType", "HLS");
                        result.addProperty("quality", quality);
                        result.addProperty("filePath", outputFile.getAbsolutePath());
                        result.addProperty("fileSize", outputFile.length());
                        results.add(result);
                        
                        System.out.println("    ✓ HLS generated for " + quality);
                    } catch (Exception e) {
                        System.err.println("    ✗ HLS generation failed for " + quality + ": " + e.getMessage());
                        e.printStackTrace();
                        success = false;
                        errorMessage = "HLS generation failed: " + e.getMessage();
                        break;
                    }
                } else if ("MULTI_QUALITY_HLS".equals(taskType)) {
                    // Create multi-quality HLS from original video
                    String hlsOutputDir = outputPath;
                    String hlsInputPath = params.get("inputPath").getAsString();
                    
                    try {
                        MultiQualityHLSProcessor multiHLS = new MultiQualityHLSProcessor(config.getFfmpegPath());
                        File masterPlaylist = multiHLS.createMultiQualityHLS(hlsInputPath, hlsOutputDir);
                        
                        outputFile = masterPlaylist;
                        
                        JsonObject result = new JsonObject();
                        result.addProperty("taskType", "MULTI_QUALITY_HLS");
                        result.addProperty("filePath", masterPlaylist.getAbsolutePath());
                        result.addProperty("fileSize", masterPlaylist.length());
                        results.add(result);
                        
                        System.out.println("    ✓ Multi-quality HLS created with master playlist");
                    } catch (Exception e) {
                        System.err.println("    ✗ Multi-quality HLS failed: " + e.getMessage());
                        e.printStackTrace();
                        success = false;
                        errorMessage = "Multi-quality HLS failed: " + e.getMessage();
                    }
                } else if ("MASTER_PLAYLIST".equals(taskType)) {
                    // Create master playlist after all HLS are created
                    String hlsBaseDir = new File(outputPath).getParent();
                    
                    // Find all quality playlists
                    String[] qualities = {"144p", "240p", "360p", "480p", "720p", "1080p"};
                    int[] bandwidths = {300000, 500000, 800000, 1500000, 2500000, 5000000};
                    String[] resolutions = {"256x144", "426x240", "640x360", "854x480", "1280x720", "1920x1080"};
                    
                    java.util.List<String> existingQualities = new java.util.ArrayList<>();
                    java.util.List<String> playlistPaths = new java.util.ArrayList<>();
                    java.util.List<Integer> validBandwidths = new java.util.ArrayList<>();
                    java.util.List<String> validResolutions = new java.util.ArrayList<>();
                    
                    for (int q = 0; q < qualities.length; q++) {
                        String playlistPath = hlsBaseDir + File.separator + qualities[q] + File.separator + qualities[q] + ".m3u8";
                        File playlistFile = new File(playlistPath);
                        if (playlistFile.exists()) {
                            existingQualities.add(qualities[q]);
                            // Relative path from master playlist
                            playlistPaths.add(qualities[q] + "/" + qualities[q] + ".m3u8");
                            validBandwidths.add(bandwidths[q]);
                            validResolutions.add(resolutions[q]);
                        }
                    }
                    
                    if (!existingQualities.isEmpty()) {
                        hlsProcessor.createMasterPlaylist(
                            outputPath,
                            existingQualities.toArray(new String[0]),
                            playlistPaths.toArray(new String[0]),
                            validBandwidths.stream().mapToInt(Integer::intValue).toArray(),
                            validResolutions.toArray(new String[0])
                        );
                        
                        outputFile = new File(outputPath);
                        
                        JsonObject result = new JsonObject();
                        result.addProperty("taskType", "MASTER_PLAYLIST");
                        result.addProperty("filePath", outputPath);
                        result.addProperty("fileSize", outputFile.length());
                        results.add(result);
                        
                        System.out.println("    ✓ Master playlist created");
                    } else {
                        System.out.println("    ⚠ No HLS playlists found, skipping master playlist");
                    }
                } else if ("SUBTITLE".equals(taskType)) {
                    // Render subtitle onto video
                    String subtitlePath = params.get("subtitlePath").getAsString();
                    String quality = task.get("quality").getAsString();
                    int width = params.get("width").getAsInt();
                    int height = params.get("height").getAsInt();
                    String bitrate = params.get("bitrate").getAsString();
                    
                    outputFile = videoProcessor.renderSubtitle(inputPath, outputPath, subtitlePath,
                            width, height, bitrate);
                    
                    JsonObject result = new JsonObject();
                    result.addProperty("taskType", "SUBTITLE");
                    result.addProperty("quality", quality);
                    result.addProperty("filePath", outputPath);
                    result.addProperty("fileSize", outputFile.length());
                    results.add(result);
                    
                } else if ("BACKGROUND_EFFECT".equals(taskType)) {
                    // Apply background effect (blur, filters, etc.)
                    String effectType = params.get("effectType").getAsString();
                    double effectValue = params.has("effectValue") ? 
                            params.get("effectValue").getAsDouble() : 50.0;
                    String quality = task.has("quality") ? task.get("quality").getAsString() : "720p";
                    int width = params.get("width").getAsInt();
                    int height = params.get("height").getAsInt();
                    String bitrate = params.get("bitrate").getAsString();
                    
                    outputFile = videoProcessor.applyBackgroundEffect(inputPath, outputPath, effectType,
                            effectValue, width, height, bitrate);
                    
                    JsonObject result = new JsonObject();
                    result.addProperty("taskType", "BACKGROUND_EFFECT");
                    result.addProperty("effectType", effectType);
                    result.addProperty("quality", quality);
                    result.addProperty("filePath", outputPath);
                    result.addProperty("fileSize", outputFile.length());
                    results.add(result);
                    
                } else {
                    throw new Exception("Unknown task type: " + taskType);
                }

                // Add result for tasks that haven't already added results
                // (MASTER_PLAYLIST, SUBTITLE, BACKGROUND_EFFECT already add their own results)
                if (!"MASTER_PLAYLIST".equals(taskType) && 
                    !"SUBTITLE".equals(taskType) && 
                    !"BACKGROUND_EFFECT".equals(taskType) && 
                    outputFile != null) {
                    JsonObject result = new JsonObject();
                    result.addProperty("taskType", taskType);
                    if ("TRANSCODE".equals(taskType)) {
                        result.addProperty("quality", task.get("quality").getAsString());
                    }
                    result.addProperty("filePath", outputPath);
                    result.addProperty("fileSize", outputFile.length());
                    results.add(result);
                }

                System.out.println("    ✓ Completed");

            } catch (Exception e) {
                System.err.println("    ✗ Failed: " + e.getMessage());
                success = false;
                errorMessage = e.getMessage();
                break;
            }
        }

        // Send result
        JsonObject resultData = new JsonObject();
        resultData.addProperty("jobId", jobId);
        resultData.addProperty("status", success ? "SUCCESS" : "FAILED");

        if (success) {
            resultData.add("results", results);
            System.out.println("Job #" + jobId + " completed successfully");
        } else {
            resultData.addProperty("errorCode", "FFMPEG_ERROR");
            resultData.addProperty("errorMessage", errorMessage);
            System.err.println("Job #" + jobId + " failed: " + errorMessage);
        }

        ProtocolMessage resultMsg = new ProtocolMessage("JOB_RESULT", resultData);
        resultMsg.setWorkerId(workerId);
        sendMessage(resultMsg);
    }

    private void sendProgress(int jobId, int taskIndex, String taskType, double progress) {
        JsonObject data = new JsonObject();
        data.addProperty("jobId", jobId);
        data.addProperty("taskIndex", taskIndex);
        data.addProperty("taskType", taskType);
        data.addProperty("progress", progress);

        ProtocolMessage message = new ProtocolMessage("JOB_PROGRESS", data);
        message.setWorkerId(workerId);
        sendMessage(message);
    }

    private synchronized void sendMessage(ProtocolMessage message) {
        String json = gson.toJson(message);
        out.println(json);
    }

    private void updateHeartbeatStatus() {
        if (heartbeatSender != null) {
            String status = (currentJobCount >= config.getMaxConcurrentJobs()) ?
                    "BUSY" : "ONLINE";
            heartbeatSender.updateStatus(status);
        }
    }

    public void shutdown() {
        running = false;

        // Send shutdown message
        if (workerId != null) {
            JsonObject data = new JsonObject();
            data.addProperty("reason", "Manual shutdown");

            ProtocolMessage message = new ProtocolMessage("SHUTDOWN", data);
            message.setWorkerId(workerId);
            sendMessage(message);
        }

        // Stop heartbeat
        if (heartbeatSender != null) {
            heartbeatSender.stop();
        }

        // Shutdown executor
        jobExecutor.shutdown();

        // Close socket
        try {
            if (socket != null) socket.close();
        } catch (IOException e) {
            e.printStackTrace();
        }

        System.out.println("Worker shutdown complete");
    }
}