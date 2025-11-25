package com.video.tcp;

import java.io.IOException;
import java.net.DatagramPacket;
import java.net.DatagramSocket;

import com.google.gson.Gson;
import com.video.dao.WorkerDAO;
public class UDPHeartbeatReceiver implements Runnable {
    private static final int UDP_PORT = 9001;
    private DatagramSocket socket;
    private boolean running = false;
    private WorkerDAO workerDAO;
    private Gson gson;

    public UDPHeartbeatReceiver(WorkerDAO workerDAO) {
        this.workerDAO = workerDAO;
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
        if (workerId != null) {
            var data = message.getData();
            String status = data.has("status") ?
                    data.get("status").getAsString() : "ONLINE";

            workerDAO.updateHeartbeat(workerId, status);

            System.out.println("💓 Heartbeat received from Worker #" + workerId +
                             " (Status: " + status + ")");

            // Optional: Log CPU and memory usage
            if (data.has("cpuUsage") && data.has("memoryUsage")) {
                double cpu = data.get("cpuUsage").getAsDouble();
                double memory = data.get("memoryUsage").getAsDouble();
                System.out.println("   CPU: " + String.format("%.1f", cpu) +
                                 "%, Memory: " + String.format("%.1f", memory) + "%");
            }
        }
    }

    public void stop() {
        running = false;
        if (socket != null) {
            socket.close();
        }
    }
}