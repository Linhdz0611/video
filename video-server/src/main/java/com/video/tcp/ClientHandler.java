package com.video.tcp;

import com.google.gson.Gson;
import com.video.dao.WorkerDAO;
import java.io.*;
import java.net.*;

// ================================================
// ClientHandler.java
// ================================================
public class ClientHandler implements Runnable {
    private Socket socket;
    private TCPServer server;
    private Gson gson;

    public ClientHandler(Socket socket, TCPServer server) {
        this.socket = socket;
        this.server = server;
        this.gson = new Gson();
    }

    @Override
    public void run() {
        try (BufferedReader in = new BufferedReader(
                new InputStreamReader(socket.getInputStream()))) {

            String inputLine;
            while ((inputLine = in.readLine()) != null) {
                try {
                    ProtocolMessage message = gson.fromJson(inputLine,
                            ProtocolMessage.class);
                    server.handleMessage(message, socket);
                } catch (Exception e) {
                    System.err.println("Error parsing message: " + e.getMessage());
                    e.printStackTrace();
                }
            }
        } catch (IOException e) {
            System.err.println("Client handler error: " + e.getMessage());
        } finally {
            try {
                socket.close();
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }
}

