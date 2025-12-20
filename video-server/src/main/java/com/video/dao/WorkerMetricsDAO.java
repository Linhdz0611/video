package com.video.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.video.model.WorkerMetrics;
import com.video.util.DatabaseUtil;

/**
 * DAO for Worker Metrics operations
 */
public class WorkerMetricsDAO {

    /**
     * Save worker metrics
     */
    public boolean save(WorkerMetrics metrics) {
        String sql = "INSERT INTO worker_metrics (worker_id, cpu_usage, memory_total, memory_used, " +
                    "memory_usage, disk_total, disk_used, disk_usage, network_in_bytes, " +
                    "network_out_bytes, timestamp) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, metrics.getWorkerId());
            ps.setDouble(2, metrics.getCpuUsage());
            ps.setLong(3, metrics.getMemoryTotal());
            ps.setLong(4, metrics.getMemoryUsed());
            ps.setDouble(5, metrics.getMemoryUsage());
            ps.setLong(6, metrics.getDiskTotal());
            ps.setLong(7, metrics.getDiskUsed());
            ps.setDouble(8, metrics.getDiskUsage());
            ps.setLong(9, metrics.getNetworkInBytes());
            ps.setLong(10, metrics.getNetworkOutBytes());
            ps.setLong(11, metrics.getTimestamp());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Get latest metrics for a worker
     */
    public WorkerMetrics getLatestMetrics(int workerId) {
        String sql = "SELECT * FROM worker_metrics WHERE worker_id = ? " +
                    "ORDER BY timestamp DESC LIMIT 1";
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractMetrics(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * Get metrics for a worker within time range
     */
    public List<WorkerMetrics> getMetricsByWorker(int workerId, long startTime, long endTime) {
        String sql = "SELECT * FROM worker_metrics WHERE worker_id = ? " +
                    "AND timestamp >= ? AND timestamp <= ? ORDER BY timestamp DESC";
        
        List<WorkerMetrics> metricsList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
            ps.setLong(2, startTime);
            ps.setLong(3, endTime);
            rs = ps.executeQuery();

            while (rs.next()) {
                metricsList.add(extractMetrics(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return metricsList;
    }

    /**
     * Get latest metrics for all workers
     */
    public List<WorkerMetrics> getLatestMetricsForAllWorkers() {
        String sql = "SELECT wm.* FROM worker_metrics wm " +
                    "INNER JOIN (SELECT worker_id, MAX(timestamp) as max_timestamp " +
                    "FROM worker_metrics GROUP BY worker_id) latest " +
                    "ON wm.worker_id = latest.worker_id AND wm.timestamp = latest.max_timestamp";
        
        List<WorkerMetrics> metricsList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                metricsList.add(extractMetrics(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return metricsList;
    }

    /**
     * Clean old metrics (older than specified days)
     */
    public int cleanOldMetrics(int daysToKeep) {
        String sql = "DELETE FROM worker_metrics WHERE created_at < DATE_SUB(NOW(), INTERVAL ? DAY)";
        
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, daysToKeep);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return 0;
    }

    private WorkerMetrics extractMetrics(ResultSet rs) throws SQLException {
        WorkerMetrics metrics = new WorkerMetrics();
        metrics.setId(rs.getLong("id"));
        metrics.setWorkerId(rs.getInt("worker_id"));
        metrics.setCpuUsage(rs.getDouble("cpu_usage"));
        metrics.setMemoryTotal(rs.getLong("memory_total"));
        metrics.setMemoryUsed(rs.getLong("memory_used"));
        metrics.setMemoryUsage(rs.getDouble("memory_usage"));
        metrics.setDiskTotal(rs.getLong("disk_total"));
        metrics.setDiskUsed(rs.getLong("disk_used"));
        metrics.setDiskUsage(rs.getDouble("disk_usage"));
        metrics.setNetworkInBytes(rs.getLong("network_in_bytes"));
        metrics.setNetworkOutBytes(rs.getLong("network_out_bytes"));
        metrics.setTimestamp(rs.getLong("timestamp"));
        metrics.setCreatedAt(rs.getTimestamp("created_at"));
        return metrics;
    }
}

