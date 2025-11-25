package com.video.tcp;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.model.*;

// ================================================
// ProtocolMessage.java
// ================================================
public class ProtocolMessage {
    private String type;
    private long timestamp;
    private Integer workerId;
    private JsonObject data;

    public ProtocolMessage() {
        this.timestamp = System.currentTimeMillis();
    }

    public ProtocolMessage(String type, JsonObject data) {
        this.type = type;
        this.data = data;
        this.timestamp = System.currentTimeMillis();
    }

    // Getters and Setters
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public long getTimestamp() { return timestamp; }
    public void setTimestamp(long timestamp) { this.timestamp = timestamp; }

    public Integer getWorkerId() { return workerId; }
    public void setWorkerId(Integer workerId) { this.workerId = workerId; }

    public JsonObject getData() { return data; }
    public void setData(JsonObject data) { this.data = data; }
}
