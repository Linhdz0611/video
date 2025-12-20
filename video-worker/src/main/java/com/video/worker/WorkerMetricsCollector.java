package com.video.worker;

import oshi.SystemInfo;
import oshi.hardware.CentralProcessor;
import oshi.hardware.GlobalMemory;
import oshi.hardware.HardwareAbstractionLayer;
import oshi.software.os.FileSystem;
import oshi.software.os.OSFileStore;
import oshi.software.os.OperatingSystem;

import java.util.HashMap;
import java.util.Map;

/**
 * Collects system metrics (CPU, RAM, Disk) for worker monitoring
 */
public class WorkerMetricsCollector {
    private SystemInfo systemInfo;
    private HardwareAbstractionLayer hal;
    private OperatingSystem os;
    private CentralProcessor processor;
    private GlobalMemory memory;
    
    private long[] prevTicks;
    private long prevTime;

    public WorkerMetricsCollector() {
        this.systemInfo = new SystemInfo();
        this.hal = systemInfo.getHardware();
        this.os = systemInfo.getOperatingSystem();
        this.processor = hal.getProcessor();
        this.memory = hal.getMemory();
        
        // Initialize for CPU calculation
        this.prevTicks = processor.getSystemCpuLoadTicks();
        this.prevTime = System.currentTimeMillis();
    }

    /**
     * Collect all system metrics
     */
    public WorkerMetrics collectMetrics() {
        WorkerMetrics metrics = new WorkerMetrics();
        
        // CPU Usage
        metrics.setCpuUsage(getCpuUsage());
        
        // Memory Usage
        long totalMemory = memory.getTotal();
        long availableMemory = memory.getAvailable();
        long usedMemory = totalMemory - availableMemory;
        metrics.setMemoryTotal(totalMemory);
        metrics.setMemoryUsed(usedMemory);
        metrics.setMemoryUsage((double) usedMemory / totalMemory * 100.0);
        
        // Disk Usage
        FileSystem fileSystem = os.getFileSystem();
        long totalDisk = 0;
        long usedDisk = 0;
        
        for (OSFileStore fs : fileSystem.getFileStores()) {
            totalDisk += fs.getTotalSpace();
            usedDisk += (fs.getTotalSpace() - fs.getUsableSpace());
        }
        
        metrics.setDiskTotal(totalDisk);
        metrics.setDiskUsed(usedDisk);
        if (totalDisk > 0) {
            metrics.setDiskUsage((double) usedDisk / totalDisk * 100.0);
        } else {
            metrics.setDiskUsage(0.0);
        }
        
        // Network (basic - can be enhanced)
        metrics.setNetworkInBytes(0); // TODO: Implement network monitoring
        metrics.setNetworkOutBytes(0);
        
        // Timestamp
        metrics.setTimestamp(System.currentTimeMillis());
        
        return metrics;
    }

    /**
     * Get CPU usage percentage
     */
    private double getCpuUsage() {
        long[] ticks = processor.getSystemCpuLoadTicks();
        long currentTime = System.currentTimeMillis();
        
        if (prevTicks != null && prevTime > 0) {
            long timeDiff = currentTime - prevTime;
            if (timeDiff > 0) {
                long totalTicks = 0;
                long idleTicks = 0;
                
                for (int i = 0; i < ticks.length; i++) {
                    totalTicks += ticks[i] - prevTicks[i];
                    if (i == CentralProcessor.TickType.IDLE.ordinal()) {
                        idleTicks = ticks[i] - prevTicks[i];
                    }
                }
                
                if (totalTicks > 0) {
                    double cpuUsage = 100.0 * (1.0 - (double) idleTicks / totalTicks);
                    prevTicks = ticks;
                    prevTime = currentTime;
                    return Math.min(100.0, Math.max(0.0, cpuUsage));
                }
            }
        }
        
        prevTicks = ticks;
        prevTime = currentTime;
        return processor.getSystemCpuLoadBetweenTicks(prevTicks) * 100.0;
    }

    /**
     * Get system information summary
     */
    public Map<String, Object> getSystemInfo() {
        Map<String, Object> info = new HashMap<>();
        info.put("processorName", processor.getProcessorIdentifier().getName());
        info.put("processorCores", processor.getLogicalProcessorCount());
        info.put("osName", os.getFamily());
        info.put("osVersion", os.getVersionInfo().getVersion());
        return info;
    }

    /**
     * Worker Metrics DTO
     */
    public static class WorkerMetrics {
        private double cpuUsage;          // Percentage
        private long memoryTotal;         // Bytes
        private long memoryUsed;          // Bytes
        private double memoryUsage;       // Percentage
        private long diskTotal;           // Bytes
        private long diskUsed;            // Bytes
        private double diskUsage;         // Percentage
        private long networkInBytes;
        private long networkOutBytes;
        private long timestamp;

        // Getters and Setters
        public double getCpuUsage() { return cpuUsage; }
        public void setCpuUsage(double cpuUsage) { this.cpuUsage = cpuUsage; }

        public long getMemoryTotal() { return memoryTotal; }
        public void setMemoryTotal(long memoryTotal) { this.memoryTotal = memoryTotal; }

        public long getMemoryUsed() { return memoryUsed; }
        public void setMemoryUsed(long memoryUsed) { this.memoryUsed = memoryUsed; }

        public double getMemoryUsage() { return memoryUsage; }
        public void setMemoryUsage(double memoryUsage) { this.memoryUsage = memoryUsage; }

        public long getDiskTotal() { return diskTotal; }
        public void setDiskTotal(long diskTotal) { this.diskTotal = diskTotal; }

        public long getDiskUsed() { return diskUsed; }
        public void setDiskUsed(long diskUsed) { this.diskUsed = diskUsed; }

        public double getDiskUsage() { return diskUsage; }
        public void setDiskUsage(double diskUsage) { this.diskUsage = diskUsage; }

        public long getNetworkInBytes() { return networkInBytes; }
        public void setNetworkInBytes(long networkInBytes) { this.networkInBytes = networkInBytes; }

        public long getNetworkOutBytes() { return networkOutBytes; }
        public void setNetworkOutBytes(long networkOutBytes) { this.networkOutBytes = networkOutBytes; }

        public long getTimestamp() { return timestamp; }
        public void setTimestamp(long timestamp) { this.timestamp = timestamp; }
    }
}

