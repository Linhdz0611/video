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

    private ExecutorService jobExecutor;
    private HeartbeatSender heartbeatSender;
    private VideoProcessor videoProcessor;

    private int currentJobCount = 0;

    public TCPClient(Config config) {
        this.config = config;
        this.gson = new Gson();
        this.jobExecutor = Executors.newFixedThreadPool(config.getMaxConcurrentJobs());
        this.videoProcessor = new VideoProcessor(config.getFfmpegPath());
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

        JsonObject data = new JsonObject();
        data.addProperty("workerName", config.getWorkerName());
        data.addProperty("ipAddress", ipAddress);
        data.addProperty("tcpPort", config.getWorkerTcpPort());
        data.addProperty("maxConcurrentJobs", config.getMaxConcurrentJobs());

        ProtocolMessage message = new ProtocolMessage("REGISTER", data);
        sendMessage(message);

        // Wait for acknowledgment
        String response = in.readLine();
        System.out.println("  Registration response: " + response);
        
        ProtocolMessage ackMsg = gson.fromJson(response, ProtocolMessage.class);

        if ("REGISTER_ACK".equals(ackMsg.getType())) {
            if (ackMsg.getData() != null && ackMsg.getData().has("workerId")) {
                this.workerId = ackMsg.getData().get("workerId").getAsInt();
                System.out.println("Registration successful! Worker ID: " + workerId);

                // Start heartbeat sender
                heartbeatSender = new HeartbeatSender(config, workerId);
                new Thread(heartbeatSender).start();
            } else {
                System.err.println("ERROR: workerId not found in registration response");
                throw new IOException("Invalid registration response: no workerId");
            }
        } else {
            throw new IOException("Registration failed: " + ackMsg.getType());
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
            default:
                System.out.println("Unknown message type: " + type);
        }
    }

    private void handleJobAssignment(ProtocolMessage message) {
        JsonObject data = message.getData();
        int jobId = data.get("jobId").getAsInt();

        System.out.println("Received job assignment: Job #" + jobId);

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
                File outputFile;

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
                } else {
                    throw new Exception("Unknown task type: " + taskType);
                }

                // Add result
                JsonObject result = new JsonObject();
                result.addProperty("taskType", taskType);
                if ("TRANSCODE".equals(taskType)) {
                    result.addProperty("quality", task.get("quality").getAsString());
                }
                result.addProperty("filePath", outputPath);
                result.addProperty("fileSize", outputFile.length());
                results.add(result);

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