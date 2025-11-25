package com.video.worker;

import java.io.IOException;
import java.lang.management.ManagementFactory;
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

    public HeartbeatSender(Config config, Integer workerId) {
        this.config = config;
        this.workerId = workerId;
        this.gson = new Gson();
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
                Thread.sleep(5000); // Send heartbeat every 5 seconds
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
            JsonObject data = new JsonObject();
            data.addProperty("status", currentStatus);
            data.addProperty("cpuUsage", getCpuUsage());
            data.addProperty("memoryUsage", getMemoryUsage());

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
            System.out.println("💓 Heartbeat sent to " + serverAddress + ":" +
                             config.getServerUdpPort() + " (Worker #" + workerId +
                             ", Status: " + currentStatus + ")");

        } catch (IOException e) {
            System.err.println("❌ Failed to send heartbeat: " + e.getMessage());
        }
    }

    public void updateStatus(String status) {
        this.currentStatus = status;
    }

    private double getCpuUsage() {
        com.sun.management.OperatingSystemMXBean osBean =
                (com.sun.management.OperatingSystemMXBean)
                        ManagementFactory.getOperatingSystemMXBean();
        return osBean.getSystemCpuLoad() * 100;
    }

    private double getMemoryUsage() {
        Runtime runtime = Runtime.getRuntime();
        long usedMemory = runtime.totalMemory() - runtime.freeMemory();
        long maxMemory = runtime.maxMemory();
        return ((double) usedMemory / maxMemory) * 100;
    }

    public void stop() {
        running = false;
        if (socket != null) {
            socket.close();
        }
    }
}
