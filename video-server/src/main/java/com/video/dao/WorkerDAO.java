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
        // First try to find existing worker with same name
        String selectByNameSql = "SELECT id FROM worker_nodes WHERE worker_name = ?";
        // Also try by IP and port (in case name changed but same machine)
        String selectByIpPortSql = "SELECT id FROM worker_nodes WHERE ip_address = ? AND tcp_port = ?";
        String insertSql = "INSERT INTO worker_nodes (worker_name, ip_address, tcp_port, status, last_ping) VALUES (?, ?, ?, ?, NOW())";
        String updateSql = "UPDATE worker_nodes SET status = ?, last_ping = NOW(), ip_address = ?, tcp_port = ? WHERE id = ?";
        
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            
            // Try to find existing worker by name first
            ps = conn.prepareStatement(selectByNameSql);
            ps.setString(1, worker.getWorkerName());
            rs = ps.executeQuery();
            
            if (rs.next()) {
                // Worker exists with same name, update status and connection info
                int workerId = rs.getInt(1);
                System.out.println("  Found existing worker with name '" + worker.getWorkerName() + "', updating...");
                ps.close();
                rs.close();
                
                ps = conn.prepareStatement(updateSql);
                ps.setString(1, worker.getStatus());
                ps.setString(2, worker.getIpAddress());
                ps.setInt(3, worker.getTcpPort());
                ps.setInt(4, workerId);
                int updated = ps.executeUpdate();
                
                if (updated > 0) {
                    System.out.println("  ✓ Updated worker #" + workerId);
                    return workerId;
                } else {
                    System.err.println("  ⚠ Failed to update worker #" + workerId);
                }
            } else {
                // No worker with this name, try by IP and port
                ps.close();
                rs.close();
                
                ps = conn.prepareStatement(selectByIpPortSql);
                ps.setString(1, worker.getIpAddress());
                ps.setInt(2, worker.getTcpPort());
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    // Worker exists with same IP/port but different name, update
                    int workerId = rs.getInt(1);
                    System.out.println("  Found existing worker with IP/port, updating name to '" + worker.getWorkerName() + "'...");
                    ps.close();
                    rs.close();
                    
                    String updateNameSql = "UPDATE worker_nodes SET worker_name = ?, status = ?, last_ping = NOW() WHERE id = ?";
                    ps = conn.prepareStatement(updateNameSql);
                    ps.setString(1, worker.getWorkerName());
                    ps.setString(2, worker.getStatus());
                    ps.setInt(3, workerId);
                    int updated = ps.executeUpdate();
                    
                    if (updated > 0) {
                        System.out.println("  ✓ Updated worker #" + workerId + " with new name");
                        return workerId;
                    }
                }
            }
            
            // Worker doesn't exist, insert new
            ps.close();
            if (rs != null) rs.close();
            
            ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, worker.getWorkerName());
            ps.setString(2, worker.getIpAddress());
            ps.setInt(3, worker.getTcpPort());
            ps.setString(4, worker.getStatus());
            
            int inserted = ps.executeUpdate();
            if (inserted > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    int newWorkerId = rs.getInt(1);
                    System.out.println("  ✓ Created new worker #" + newWorkerId);
                    return newWorkerId;
                }
            }
            
            System.err.println("  ❌ Failed to insert new worker");
        } catch (SQLException e) {
            System.err.println("❌ Worker registration error: " + e.getMessage());
            e.printStackTrace();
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