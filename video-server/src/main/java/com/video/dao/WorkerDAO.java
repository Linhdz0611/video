package com.video.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.video.model.WorkerNode;
import com.video.util.DatabaseUtil;

public class WorkerDAO {

    public int register(WorkerNode worker) {
        // First try to find existing worker with same name/ip/port
        String selectSql = "SELECT id FROM worker_nodes WHERE worker_name = ? AND ip_address = ? AND tcp_port = ?";
        String insertSql = "INSERT INTO worker_nodes (worker_name, ip_address, tcp_port, status, last_ping) VALUES (?, ?, ?, ?, NOW())";
        String updateSql = "UPDATE worker_nodes SET status = ?, last_ping = NOW() WHERE id = ?";
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            
            // Try to find existing worker
            ps = conn.prepareStatement(selectSql);
            ps.setString(1, worker.getWorkerName());
            ps.setString(2, worker.getIpAddress());
            ps.setInt(3, worker.getTcpPort());
            rs = ps.executeQuery();
            
            if (rs.next()) {
                // Worker exists, update status
                int workerId = rs.getInt(1);
                ps.close();
                ps = conn.prepareStatement(updateSql);
                ps.setString(1, worker.getStatus());
                ps.setInt(2, workerId);
                ps.executeUpdate();
                return workerId;
            }
            
            // Worker doesn't exist, insert new
            ps.close();
            ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, worker.getWorkerName());
            ps.setString(2, worker.getIpAddress());
            ps.setInt(3, worker.getTcpPort());
            ps.setString(4, worker.getStatus());
            
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Worker registration error: " + e.getMessage());
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return -1;
    }

    public boolean updateHeartbeat(int workerId, String status) {
        String sql = "UPDATE worker_nodes SET last_ping = NOW(), status = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, workerId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public List<WorkerNode> findOnlineWorkers() {
        String sql = "SELECT * FROM worker_nodes WHERE status IN ('ONLINE', 'BUSY') " +
                "AND last_ping > NOW() - INTERVAL 30 SECOND";
        List<WorkerNode> workers = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                workers.add(extractWorker(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return workers;
    }

    public WorkerNode findById(int id) {
        String sql = "SELECT * FROM worker_nodes WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractWorker(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return null;
    }

    public boolean incrementJobCount(int workerId) {
        String sql = "UPDATE worker_nodes SET total_jobs_processed = " +
                "total_jobs_processed + 1 WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public int getTotalWorkers() {
        String sql = "SELECT COUNT(*) as count FROM worker_nodes WHERE status != 'DELETED'";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return 0;
    }

    public int getTotalJobsProcessed() {
        String sql = "SELECT COALESCE(SUM(total_jobs_processed), 0) as total FROM worker_nodes";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt("total");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return 0;
    }

    public List<WorkerNode> findAllWorkers() {
        String sql = "SELECT * FROM worker_nodes ORDER BY created_at DESC";
        List<WorkerNode> workers = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                WorkerNode worker = new WorkerNode();
                worker.setId(rs.getInt("id"));
                worker.setWorkerName(rs.getString("worker_name"));
                worker.setIpAddress(rs.getString("ip_address"));
                worker.setTcpPort(rs.getInt("tcp_port"));
                worker.setStatus(rs.getString("status"));
                worker.setLastPing(rs.getTimestamp("last_ping"));
                worker.setTotalJobsProcessed(rs.getInt("total_jobs_processed"));
                workers.add(worker);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return workers;
    }

    private WorkerNode extractWorker(ResultSet rs) throws SQLException {
        WorkerNode worker = new WorkerNode();
        worker.setId(rs.getInt("id"));
        worker.setWorkerName(rs.getString("worker_name"));
        worker.setIpAddress(rs.getString("ip_address"));
        worker.setTcpPort(rs.getInt("tcp_port"));
        worker.setStatus(rs.getString("status"));

        int jobId = rs.getInt("current_job_id");
        worker.setCurrentJobId(rs.wasNull() ? null : jobId);

        worker.setLastPing(rs.getTimestamp("last_ping"));
        worker.setTotalJobsProcessed(rs.getInt("total_jobs_processed"));
        worker.setCreatedAt(rs.getTimestamp("created_at"));
        return worker;
    }
}