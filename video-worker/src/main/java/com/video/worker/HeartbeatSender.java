package com.video.worker;

import java.io.IOException;
import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
public class HeartbeatSender implements Runnable {
    private Config config;
    private Integer workerId;
    private DatagramSocket socket;
    private InetAddress serverAddress;
    private boolean running = false;
    private String currentStatus = "ONLINE";
    private Gson gson;
    private WorkerMetricsCollector metricsCollector;

    public HeartbeatSender(Config config, Integer workerId) {
        this.config = config;
        this.workerId = workerId;
        this.gson = new Gson();
        this.metricsCollector = new WorkerMetricsCollector();
    }

    @Override
    public void run() {
        try {
            socket = new DatagramSocket();
            serverAddress = InetAddress.getByName(config.getServerHost());
            running = true;

            System.out.println("Heartbeat sender started");

            while (running) {
                sendHeartbeat();
                Thread.sleep(30000); // Send heartbeat every 30 seconds (with metrics)
            }
        } catch (Exception e) {
            if (running) {
                System.err.println("Heartbeat error: " + e.getMessage());
            }
        } finally {
            if (socket != null && !socket.isClosed()) {
                socket.close();
            }
        }
    }

    private void sendHeartbeat() {
        try {
            // Collect comprehensive metrics
            WorkerMetricsCollector.WorkerMetrics metrics = metricsCollector.collectMetrics();
            
            JsonObject data = new JsonObject();
            data.addProperty("status", currentStatus);
            
            // Add detailed metrics
            data.addProperty("cpuUsage", metrics.getCpuUsage());
            data.addProperty("memoryTotal", metrics.getMemoryTotal());
            data.addProperty("memoryUsed", metrics.getMemoryUsed());
            data.addProperty("memoryUsage", metrics.getMemoryUsage());
            data.addProperty("diskTotal", metrics.getDiskTotal());
            data.addProperty("diskUsed", metrics.getDiskUsed());
            data.addProperty("diskUsage", metrics.getDiskUsage());
            data.addProperty("networkInBytes", metrics.getNetworkInBytes());
            data.addProperty("networkOutBytes", metrics.getNetworkOutBytes());
            data.addProperty("timestamp", metrics.getTimestamp());

            ProtocolMessage message = new ProtocolMessage("HEARTBEAT", data);
            message.setWorkerId(workerId);

            String json = gson.toJson(message);
            byte[] buffer = json.getBytes();

            DatagramPacket packet = new DatagramPacket(
                    buffer,
                    buffer.length,
                    serverAddress,
                    config.getServerUdpPort()
            );

            socket.send(packet);
            System.out.println("💓 Heartbeat sent (CPU: " + String.format("%.1f", metrics.getCpuUsage()) + 
                             "%, RAM: " + String.format("%.1f", metrics.getMemoryUsage()) + 
                             "%, Disk: " + String.format("%.1f", metrics.getDiskUsage()) + "%)");

        } catch (IOException e) {
            System.err.println("❌ Failed to send heartbeat: " + e.getMessage());
        }
    }

    public void updateStatus(String status) {
        this.currentStatus = status;
    }

    public void stop() {
        running = false;
        if (socket != null) {
            socket.close();
        }
    }
}
