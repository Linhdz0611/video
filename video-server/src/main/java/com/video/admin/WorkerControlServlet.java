package com.video.admin;

import java.io.IOException;
import java.io.PrintWriter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.google.gson.JsonObject;
import com.video.tcp.ProtocolMessage;
import com.video.tcp.TCPServer;

@WebServlet(name = "WorkerControlServlet", urlPatterns = {"/admin/worker/action"})
public class WorkerControlServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        String action = req.getParameter("action");
        String workerIdStr = req.getParameter("workerId");

        JsonObject result = new JsonObject();

        if (action == null || workerIdStr == null) {
            result.addProperty("success", false);
            result.addProperty("message", "Missing parameters");
            resp.getWriter().println(result.toString());
            return;
        }

        int workerId;
        try {
            workerId = Integer.parseInt(workerIdStr);
        } catch (NumberFormatException e) {
            result.addProperty("success", false);
            result.addProperty("message", "Invalid workerId");
            resp.getWriter().println(result.toString());
            return;
        }

        TCPServer tcpServer = (TCPServer) getServletContext().getAttribute("tcpServer");
        if (tcpServer == null) {
            result.addProperty("success", false);
            result.addProperty("message", "TCP server not available");
            resp.getWriter().println(result.toString());
            return;
        }

        // Build control message
        JsonObject data = new JsonObject();
        data.addProperty("action", action);
        ProtocolMessage msg = new ProtocolMessage("CONTROL", data);

        boolean sent = tcpServer.sendControlMessageToWorker(workerId, msg);

        if (sent) {
            result.addProperty("success", true);
            result.addProperty("message", "Action sent to worker");
        } else {
            result.addProperty("success", false);
            result.addProperty("message", "Worker not connected or failed to send");
        }

        try (PrintWriter out = resp.getWriter()) {
            out.println(result.toString());
        }
    }
}
