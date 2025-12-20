package com.video.tcp;

import java.io.IOException;
import java.net.DatagramPacket;
import java.net.DatagramSocket;

import com.google.gson.Gson;
import com.video.bo.WorkerMetricsBO;
import com.video.dao.WorkerDAO;
import com.video.model.WorkerMetrics;
public class UDPHeartbeatReceiver implements Runnable {
    private static final int UDP_PORT = 9001;
    private DatagramSocket socket;
    private boolean running = false;
    private WorkerDAO workerDAO;
    private WorkerMetricsBO metricsBO;
    private Gson gson;

    public UDPHeartbeatReceiver(WorkerDAO workerDAO) {
        this.workerDAO = workerDAO;
        this.metricsBO = new WorkerMetricsBO();
        this.gson = new Gson();
    }

    @Override
    public void run() {
        try {
            socket = new DatagramSocket(UDP_PORT);
            running = true;
            System.out.println("UDP Heartbeat Receiver started on port " + UDP_PORT);

            byte[] buffer = new byte[1024];

            while (running) {
                DatagramPacket packet = new DatagramPacket(buffer, buffer.length);
                socket.receive(packet);

                String received = new String(packet.getData(), 0, packet.getLength());

                try {
                    ProtocolMessage message = gson.fromJson(received,
                            ProtocolMessage.class);

                    if ("HEARTBEAT".equals(message.getType())) {
                        handleHeartbeat(message);
                    }
                } catch (Exception e) {
                    System.err.println("Error parsing heartbeat: " + e.getMessage());
                }
            }
        } catch (IOException e) {
            if (running) {
                System.err.println("UDP Receiver error: " + e.getMessage());
            }
        } finally {
            if (socket != null && !socket.isClosed()) {
                socket.close();
            }
        }
    }

    private void handleHeartbeat(ProtocolMessage message) {
        Integer workerId = message.getWorkerId();
        
        // Validate worker ID
        if (workerId == null || workerId <= 0) {
            System.err.println("⚠️ Invalid worker ID in heartbeat: " + workerId);
            return;
        }
        
        var data = message.getData();
        String status = data.has("status") ?
                data.get("status").getAsString() : "ONLINE";

        // Update worker heartbeat
        boolean updated = workerDAO.updateHeartbeat(workerId, status);
        if (!updated) {
            System.err.println("⚠️ Failed to update heartbeat for Worker #" + workerId + " (worker may not exist)");
            return;
        }

        // Save metrics if available
        if (data.has("cpuUsage") && data.has("memoryUsage") && data.has("timestamp")) {
            try {
                WorkerMetrics metrics = new WorkerMetrics();
                metrics.setWorkerId(workerId);
                metrics.setCpuUsage(data.get("cpuUsage").getAsDouble());
                metrics.setMemoryTotal(data.has("memoryTotal") ? data.get("memoryTotal").getAsLong() : 0);
                metrics.setMemoryUsed(data.has("memoryUsed") ? data.get("memoryUsed").getAsLong() : 0);
                metrics.setMemoryUsage(data.get("memoryUsage").getAsDouble());
                metrics.setDiskTotal(data.has("diskTotal") ? data.get("diskTotal").getAsLong() : 0);
                metrics.setDiskUsed(data.has("diskUsed") ? data.get("diskUsed").getAsLong() : 0);
                metrics.setDiskUsage(data.has("diskUsage") ? data.get("diskUsage").getAsDouble() : 0.0);
                metrics.setNetworkInBytes(data.has("networkInBytes") ? data.get("networkInBytes").getAsLong() : 0);
                metrics.setNetworkOutBytes(data.has("networkOutBytes") ? data.get("networkOutBytes").getAsLong() : 0);
                metrics.setTimestamp(data.get("timestamp").getAsLong());

                metricsBO.saveMetrics(metrics);
            } catch (Exception e) {
                System.err.println("❌ Failed to save metrics for Worker #" + workerId + ": " + e.getMessage());
            }
        }

        System.out.println("💓 Heartbeat received from Worker #" + workerId +
                         " (Status: " + status + ")");

        // Log metrics
        if (data.has("cpuUsage") && data.has("memoryUsage") && data.has("diskUsage")) {
            double cpu = data.get("cpuUsage").getAsDouble();
            double memory = data.get("memoryUsage").getAsDouble();
            double disk = data.get("diskUsage").getAsDouble();
            System.out.println("   📊 CPU: " + String.format("%.1f", cpu) +
                             "%, RAM: " + String.format("%.1f", memory) +
                             "%, Disk: " + String.format("%.1f", disk) + "%");
        }
    }

    public void stop() {
        running = false;
        if (socket != null) {
            socket.close();
        }
    }
}