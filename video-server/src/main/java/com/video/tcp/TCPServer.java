package com.video.tcp;

import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.dao.JobDAO;
import com.video.dao.VideoDAO;
import com.video.dao.WorkerDAO;
import com.video.model.Job;
import com.video.model.Video;
import com.video.model.WorkerNode;

public class TCPServer implements Runnable {
    private static final int TCP_PORT = 9000;
    private ServerSocket serverSocket;
    private ExecutorService threadPool;
    private boolean running = false;

    private WorkerDAO workerDAO;
    private JobDAO jobDAO;
    private VideoDAO videoDAO;
    private Gson gson;

    // Track active worker connections
    private Map<Integer, Socket> workerSockets = new ConcurrentHashMap<>();

    public TCPServer() {
        this.workerDAO = new WorkerDAO();
        this.jobDAO = new JobDAO();
        this.videoDAO = new VideoDAO();
        this.gson = new Gson();
        this.threadPool = Executors.newFixedThreadPool(20);
    }

    public void start() {
        try {
            serverSocket = new ServerSocket(TCP_PORT);
            running = true;
            System.out.println("TCP Server started on port " + TCP_PORT);

            // Start UDP heartbeat receiver
            new Thread(new UDPHeartbeatReceiver(workerDAO)).start();

            // Start job dispatcher
            new Thread(new JobDispatcher()).start();

            while (running) {
                Socket clientSocket = serverSocket.accept();
                threadPool.execute(new ClientHandler(clientSocket, this));
            }
        } catch (IOException e) {
            if (running) {
                System.err.println("TCP Server error: " + e.getMessage());
            }
        }
    }

    public void stop() {
        running = false;
        try {
            if (serverSocket != null) serverSocket.close();
            threadPool.shutdown();
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void run() {
        start();
    }

    // Handle incoming messages from workers
    void handleMessage(ProtocolMessage message, Socket socket) {
        String type = message.getType();

        switch (type) {
            case "REGISTER":
                handleRegister(message, socket);
                break;
            case "JOB_ACK":
                handleJobAck(message);
                break;
            case "JOB_PROGRESS":
                handleJobProgress(message);
                break;
            case "JOB_RESULT":
                handleJobResult(message);
                break;
            case "SHUTDOWN":
                handleShutdown(message, socket);
                break;
            default:
                System.err.println("Unknown message type: " + type);
        }
    }

    private void handleRegister(ProtocolMessage message, Socket socket) {
        JsonObject data = message.getData();

        WorkerNode worker = new WorkerNode();
        worker.setWorkerName(data.get("workerName").getAsString());
        worker.setIpAddress(data.get("ipAddress").getAsString());
        worker.setTcpPort(data.get("tcpPort").getAsInt());
        worker.setStatus("ONLINE");

        int workerId = workerDAO.register(worker);

        // Send acknowledgment
        JsonObject responseData = new JsonObject();
        responseData.addProperty("workerId", workerId);
        responseData.addProperty("status", "SUCCESS");
        responseData.addProperty("message", "Worker registered successfully");

        ProtocolMessage response = new ProtocolMessage("REGISTER_ACK", responseData);
        response.setWorkerId(workerId);

        sendMessage(socket, response);

        // Store socket for this worker
        workerSockets.put(workerId, socket);

        System.out.println("Worker registered: " + worker.getWorkerName() +
                " (ID: " + workerId + ")");
    }

    private void handleJobAck(ProtocolMessage message) {
        JsonObject data = message.getData();
        int jobId = data.get("jobId").getAsInt();
        String status = data.get("status").getAsString();

        System.out.println("Job " + jobId + " acknowledged: " + status);
    }

    private void handleJobProgress(ProtocolMessage message) {
        JsonObject data = message.getData();
        int jobId = data.get("jobId").getAsInt();
        double progress = data.get("progress").getAsDouble();

        System.out.println("Job " + jobId + " progress: " + progress + "%");
    }

    private void handleJobResult(ProtocolMessage message) {
        JsonObject data = message.getData();
        int jobId = data.get("jobId").getAsInt();
        String status = data.get("status").getAsString();

        if ("SUCCESS".equals(status)) {
            // Update job as completed
            jobDAO.completeJob(jobId);

            // Update video status
            Job job = jobDAO.findById(jobId);
            videoDAO.updateStatus(job.getVideoId(), "COMPLETED");

            // Update thumbnail if available
            if (data.has("results")) {
                var results = data.getAsJsonArray("results");
                for (var result : results) {
                    var resultObj = result.getAsJsonObject();
                    if ("THUMBNAIL".equals(resultObj.get("taskType").getAsString())) {
                        String thumbnailPath = resultObj.get("filePath").getAsString();
                        videoDAO.updateThumbnail(job.getVideoId(), thumbnailPath);
                    }
                }
            }

            // Increment worker job count
            if (message.getWorkerId() != null) {
                workerDAO.incrementJobCount(message.getWorkerId());
            }

            System.out.println("Job " + jobId + " completed successfully");
        } else {
            // Job failed
            String errorMessage = data.has("errorMessage") ?
                    data.get("errorMessage").getAsString() : "Unknown error";
            jobDAO.failJob(jobId, errorMessage);

            Job job = jobDAO.findById(jobId);
            videoDAO.updateStatus(job.getVideoId(), "FAILED");

            System.err.println("Job " + jobId + " failed: " + errorMessage);
        }

        // Send acknowledgment
        JsonObject responseData = new JsonObject();
        responseData.addProperty("jobId", jobId);
        responseData.addProperty("status", "RECEIVED");

        ProtocolMessage response = new ProtocolMessage("JOB_RESULT_ACK", responseData);

        if (message.getWorkerId() != null) {
            Socket workerSocket = workerSockets.get(message.getWorkerId());
            if (workerSocket != null) {
                sendMessage(workerSocket, response);
            }
        }
    }

    private void handleShutdown(ProtocolMessage message, Socket socket) {
        Integer workerId = message.getWorkerId();
        if (workerId != null) {
            workerDAO.updateHeartbeat(workerId, "OFFLINE");
            workerSockets.remove(workerId);
            System.out.println("Worker " + workerId + " shutdown");
        }
    }

    void sendMessage(Socket socket, ProtocolMessage message) {
        try {
            PrintWriter out = new PrintWriter(socket.getOutputStream(), true);
            String json = gson.toJson(message);
            out.println(json);
        } catch (IOException e) {
            System.err.println("Error sending message: " + e.getMessage());
        }
    }

    // Job Dispatcher - Assigns pending jobs to available workers
    private class JobDispatcher implements Runnable {
        @Override
        public void run() {
            System.out.println("=== JOB DISPATCHER STARTED ===");
            while (running) {
                try {
                    // Get next pending job
                    Job job = jobDAO.getNextPendingJob();

                    if (job != null) {
                        System.out.println("📋 Found pending job: Job #" + job.getId() +
                                         " (Video #" + job.getVideoId() + ")");

                        // Find available worker with best load balancing
                        WorkerNode worker = selectBestWorker();

                        if (worker != null) {
                            System.out.println("✓ Selected worker: " + worker.getWorkerName() +
                                             " (ID: " + worker.getId() + ")");
                            // Assign job to worker
                            assignJobToWorker(job, worker);
                        } else {
                            System.out.println("⚠ No available workers for Job #" + job.getId());
                            System.out.println("💡 Server will process this job locally");
                            // Process job locally on server
                            processJobLocally(job);
                        }
                    }

                    Thread.sleep(1000); // Check every second
                } catch (InterruptedException e) {
                    System.out.println("=== JOB DISPATCHER STOPPED ===");
                    break;
                } catch (Exception e) {
                    System.err.println("❌ JobDispatcher error: " + e.getMessage());
                    e.printStackTrace();
                }
            }
        }

        /**
         * Select best worker using improved load balancing algorithm
         * Priority:
         * 1. Workers with status = ONLINE (not BUSY)
         * 2. Workers with fewer active jobs
         * 3. Workers with better CPU/memory resources
         */
        private WorkerNode selectBestWorker() {
            List<WorkerNode> onlineWorkers = workerDAO.findOnlineWorkers();

            System.out.println("  🔍 Searching for available workers...");
            System.out.println("  Online workers found: " + onlineWorkers.size());

            for (WorkerNode w : onlineWorkers) {
                int activeJobs = jobDAO.countActiveJobsByWorker(w.getId());
                System.out.println("    - " + w.getWorkerName() +
                                 " | Status: " + w.getStatus() +
                                 " | Active jobs: " + activeJobs);
            }

            if (onlineWorkers.isEmpty()) {
                System.out.println("  ❌ No online workers available!");
                return null;
            }

            // Prefer ONLINE workers over BUSY workers
            List<WorkerNode> availableWorkers = onlineWorkers.stream()
                    .filter(w -> "ONLINE".equals(w.getStatus()))
                    .toList();

            if (availableWorkers.isEmpty()) {
                // All workers are BUSY, pick the one with least jobs
                System.out.println("  ⚠ All workers BUSY, selecting least loaded...");
                availableWorkers = onlineWorkers;
            } else {
                System.out.println("  ✓ Found " + availableWorkers.size() + " ONLINE workers");
            }

            // Select worker with minimum active jobs
            WorkerNode bestWorker = availableWorkers.get(0);
            int minJobs = jobDAO.countActiveJobsByWorker(bestWorker.getId());

            for (WorkerNode worker : availableWorkers) {
                int activeJobs = jobDAO.countActiveJobsByWorker(worker.getId());
                if (activeJobs < minJobs) {
                    minJobs = activeJobs;
                    bestWorker = worker;
                }
            }

            return bestWorker;
        }

        private void assignJobToWorker(Job job, WorkerNode worker) {
            // Update job status
            jobDAO.assignToWorker(job.getId(), worker.getId());
            videoDAO.updateStatus(job.getVideoId(), "PROCESSING");

            // Get video details
            Video video = videoDAO.findById(job.getVideoId());

            // Get absolute base path (user.dir is already video-server/)
            String uploadBase = System.getProperty("user.dir") +
                              File.separator + "src" +
                              File.separator + "main" +
                              File.separator + "webapp";

            // Create job assignment message
            JsonObject data = new JsonObject();
            data.addProperty("jobId", job.getId());
            data.addProperty("videoId", video.getId());

            // Send ABSOLUTE path to worker
            String absoluteInputPath = new File(uploadBase, video.getOriginalPath()).getAbsolutePath();
            data.addProperty("originalFilePath", absoluteInputPath);

            // Add tasks
            var tasks = new com.google.gson.JsonArray();

            // Thumbnail task
            var thumbnailTask = new JsonObject();
            thumbnailTask.addProperty("type", "THUMBNAIL");

            // Send ABSOLUTE path to worker
            String thumbnailPath = "uploads" + File.separator + "thumbnails" +
                                 File.separator + "video_" + video.getId() + ".jpg";
            String absoluteThumbnailPath = new File(uploadBase, thumbnailPath).getAbsolutePath();
            thumbnailTask.addProperty("outputPath", absoluteThumbnailPath);

            var thumbnailParams = new JsonObject();
            thumbnailParams.addProperty("timestamp", "00:00:03");
            thumbnailTask.add("params", thumbnailParams);
            tasks.add(thumbnailTask);

            // Transcode tasks
            String[] qualities = {"144p", "360p", "720p"};
            int[][] resolutions = {{256, 144}, {640, 360}, {1280, 720}};
            String[] bitrates = {"200k", "800k", "2500k"};

            for (int i = 0; i < qualities.length; i++) {
                var transcodeTask = new JsonObject();
                transcodeTask.addProperty("type", "TRANSCODE");
                transcodeTask.addProperty("quality", qualities[i]);

                // Send ABSOLUTE path to worker
                String outputPath = "uploads" + File.separator + "processed" +
                                  File.separator + qualities[i] +
                                  File.separator + "video_" + video.getId() +
                                  "_" + qualities[i] + ".mp4";
                String absoluteOutputPath = new File(uploadBase, outputPath).getAbsolutePath();
                transcodeTask.addProperty("outputPath", absoluteOutputPath);

                var transcodeParams = new JsonObject();
                transcodeParams.addProperty("width", resolutions[i][0]);
                transcodeParams.addProperty("height", resolutions[i][1]);
                transcodeParams.addProperty("bitrate", bitrates[i]);
                transcodeTask.add("params", transcodeParams);

                tasks.add(transcodeTask);
            }

            data.add("tasks", tasks);

            ProtocolMessage message = new ProtocolMessage("JOB_ASSIGN", data);

            // Send to worker
            Socket workerSocket = workerSockets.get(worker.getId());
            if (workerSocket != null) {
                sendMessage(workerSocket, message);
                System.out.println("Job " + job.getId() + " assigned to worker " +
                        worker.getWorkerName());
            }
        }

        /**
         * Process job locally on server when no workers are available
         */
        private void processJobLocally(Job job) {
            // Mark job as running on server (worker_id = NULL means server processing)
            // Use assignToWorker with workerId = 0 to mark as server processing
            // Or directly update status
            try {
                java.sql.Connection conn = com.video.util.DatabaseUtil.getConnection();
                java.sql.PreparedStatement ps = conn.prepareStatement(
                    "UPDATE jobs SET status = 'RUNNING', started_at = NOW() WHERE id = ?");
                ps.setInt(1, job.getId());
                ps.executeUpdate();
                ps.close();
                conn.close();
            } catch (Exception e) {
                System.err.println("Failed to update job status: " + e.getMessage());
            }
            videoDAO.updateStatus(job.getVideoId(), "PROCESSING");

            System.out.println("🖥️ Server processing Job #" + job.getId() + " locally...");

            // Process in background thread to not block dispatcher
            new Thread(() -> {
                try {
                    Video video = videoDAO.findById(job.getVideoId());
                    // user.dir is already video-server/
                    String uploadBase = System.getProperty("user.dir") +
                                      File.separator + "src" +
                                      File.separator + "main" +
                                      File.separator + "webapp";
                    String originalPath = uploadBase + File.separator + video.getOriginalPath();

                    System.out.println("  Processing video: " + originalPath);

                    // Create VideoProcessor (simplified version for server)
                    ServerVideoProcessor processor = new ServerVideoProcessor();

                    // Generate thumbnail
                    String thumbnailPath = uploadBase + File.separator + "uploads" +
                                         File.separator + "thumbnails" +
                                         File.separator + "video_" + video.getId() + ".jpg";
                    processor.generateThumbnail(originalPath, thumbnailPath);
                    System.out.println("  ✓ Thumbnail generated");

                    // Transcode to multiple qualities
                    String[] qualities = {"144p", "360p", "720p"};
                    int[][] resolutions = {{256, 144}, {640, 360}, {1280, 720}};
                    String[] bitrates = {"200k", "800k", "2500k"};

                    for (int i = 0; i < qualities.length; i++) {
                        String outputPath = uploadBase + File.separator + "uploads" +
                                          File.separator + "processed" +
                                          File.separator + qualities[i] +
                                          File.separator + "video_" + video.getId() +
                                          "_" + qualities[i] + ".mp4";
                        processor.transcode(originalPath, outputPath,
                                          resolutions[i][0], resolutions[i][1],
                                          bitrates[i]);
                        System.out.println("  ✓ " + qualities[i] + " transcoded");
                    }

                    // Mark as completed
                    jobDAO.completeJob(job.getId());
                    videoDAO.updateStatus(job.getVideoId(), "COMPLETED");

                    System.out.println("✅ Job #" + job.getId() +
                                     " completed by server (local processing)");

                } catch (Exception e) {
                    System.err.println("❌ Server processing failed for Job #" +
                                     job.getId() + ": " + e.getMessage());
                    e.printStackTrace();
                    jobDAO.failJob(job.getId(), e.getMessage());
                    videoDAO.updateStatus(job.getVideoId(), "FAILED");
                }
            }, "ServerProcessor-Job" + job.getId()).start();
        }
    }

    /**
     * Simplified video processor for server-side processing
     */
    private static class ServerVideoProcessor {
        private ServerFFmpegExecutor ffmpeg;

        public ServerVideoProcessor() {
            this.ffmpeg = new ServerFFmpegExecutor("ffmpeg");
        }

        public void generateThumbnail(String inputPath, String outputPath) throws Exception {
            File outputFile = new File(outputPath);
            outputFile.getParentFile().mkdirs();

            String[] command = {
                "ffmpeg",
                "-i", inputPath,
                "-ss", "00:00:03",
                "-vframes", "1",
                "-vf", "scale=320:180",
                "-y",
                outputPath
            };

            ffmpeg.execute(command);

            if (!outputFile.exists()) {
                throw new Exception("Thumbnail generation failed");
            }
        }

        public void transcode(String inputPath, String outputPath,
                            int width, int height, String bitrate) throws Exception {
            File outputFile = new File(outputPath);
            outputFile.getParentFile().mkdirs();

            String[] command = {
                "ffmpeg",
                "-i", inputPath,
                "-vf", "scale=" + width + ":" + height,
                "-c:v", "libx264",
                "-preset", "veryfast",
                "-b:v", bitrate,
                "-c:a", "aac",
                "-b:a", "128k",
                "-movflags", "+faststart",
                "-y",
                outputPath
            };

            ffmpeg.execute(command);

            if (!outputFile.exists()) {
                throw new Exception("Transcoding failed");
            }
        }
    }

    /**
     * FFmpeg executor for server-side processing
     */
    private static class ServerFFmpegExecutor {
        private String ffmpegPath;

        public ServerFFmpegExecutor(String ffmpegPath) {
            this.ffmpegPath = ffmpegPath;
        }

        public void execute(String[] command) throws Exception {
            // Verify input file exists
            for (int i = 0; i < command.length - 1; i++) {
                if ("-i".equals(command[i])) {
                    String inputFile = command[i + 1];
                    File file = new File(inputFile);
                    if (!file.exists()) {
                        throw new Exception("Input file not found: " + inputFile);
                    }
                    System.out.println("    ✓ Input file exists: " + inputFile);
                    break;
                }
            }

            ProcessBuilder pb = new ProcessBuilder(command);
            pb.redirectErrorStream(true);

            Process process = pb.start();

            // Capture FFmpeg output
            StringBuilder output = new StringBuilder();
            try (java.io.BufferedReader reader = new java.io.BufferedReader(
                    new java.io.InputStreamReader(process.getInputStream()))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    output.append(line).append("\n");
                    // Print errors from FFmpeg
                    if (line.contains("Error") || line.contains("error") ||
                        line.contains("not found") || line.contains("No such")) {
                        System.out.println("    FFmpeg: " + line);
                    }
                }
            }

            int exitCode = process.waitFor();

            if (exitCode != 0) {
                // Print last 500 chars of output for debugging
                String debugOutput = output.toString();
                int start = Math.max(0, debugOutput.length() - 500);
                System.out.println("    FFmpeg output: " + debugOutput.substring(start));
                throw new Exception("FFmpeg process exited with code " + exitCode);
            }
        }
    }
}