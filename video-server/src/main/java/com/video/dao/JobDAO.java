package com.video.dao;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.video.model.Job;
import com.video.util.DatabaseUtil;
public class JobDAO {

    public int create(Job job) {
        String sql = "INSERT INTO jobs (video_id, status, priority) VALUES (?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, job.getVideoId());
            ps.setString(2, job.getStatus());
            ps.setInt(3, job.getPriority());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return -1;
    }

    public Job getNextPendingJob() {
        String sql = "SELECT * FROM jobs WHERE status = 'PENDING' " +
                "ORDER BY priority DESC, created_at ASC LIMIT 1";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractJob(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return null;
    }

    public boolean assignToWorker(int jobId, int workerId) {
        String sql = "UPDATE jobs SET status = 'RUNNING', worker_id = ?, " +
                "started_at = NOW() WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
            ps.setInt(2, jobId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public boolean completeJob(int jobId) {
        String sql = "UPDATE jobs SET status = 'DONE', completed_at = NOW() WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, jobId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public boolean failJob(int jobId, String errorMessage) {
        String sql = "UPDATE jobs SET status = 'FAILED', error_message = ?, " +
                "retry_count = retry_count + 1, completed_at = NOW() WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, errorMessage);
            ps.setInt(2, jobId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public Job findById(int id) {
        String sql = "SELECT * FROM jobs WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractJob(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return null;
    }

    public List<Job> findByWorkerId(int workerId) {
        String sql = "SELECT * FROM jobs WHERE worker_id = ? ORDER BY created_at DESC";
        List<Job> jobs = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
            rs = ps.executeQuery();

            while (rs.next()) {
                jobs.add(extractJob(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return jobs;
    }

    public List<Job> findByStatus(String status) {
        String sql = "SELECT * FROM jobs WHERE status = ? ORDER BY created_at DESC";
        List<Job> jobs = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            rs = ps.executeQuery();

            while (rs.next()) {
                jobs.add(extractJob(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return jobs;
    }

    public int countByStatus(String status) {
        String sql = "SELECT COUNT(*) as count FROM jobs WHERE status = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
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

    public int countAll() {
        String sql = "SELECT COUNT(*) as count FROM jobs";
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

    public boolean deleteByVideoId(int videoId) {
        String sql = "DELETE FROM jobs WHERE video_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public int countByWorkerAndStatus(int workerId, String status) {
        String sql = "SELECT COUNT(*) as total FROM jobs WHERE worker_id = ? AND status = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
            ps.setString(2, status);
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

    /**
     * Count active jobs (RUNNING or PENDING) for a specific worker
     * Used for load balancing
     */
    public int countActiveJobsByWorker(int workerId) {
        String sql = "SELECT COUNT(*) as count FROM jobs " +
                "WHERE worker_id = ? AND status IN ('RUNNING', 'PENDING')";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, workerId);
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

    private Job extractJob(ResultSet rs) throws SQLException {
        Job job = new Job();
        job.setId(rs.getInt("id"));
        job.setVideoId(rs.getInt("video_id"));
        job.setStatus(rs.getString("status"));
        job.setPriority(rs.getInt("priority"));
        job.setWorkerId(rs.getInt("worker_id"));
        job.setRetryCount(rs.getInt("retry_count"));
        job.setErrorMessage(rs.getString("error_message"));
        job.setCreatedAt(rs.getTimestamp("created_at"));
        job.setStartedAt(rs.getTimestamp("started_at"));
        job.setCompletedAt(rs.getTimestamp("completed_at"));
        return job;
    }
}