package com.video.dao;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.video.model.Video;
import com.video.util.DatabaseUtil;

public class VideoDAO {

    public int create(Video video) {
        String sql = "INSERT INTO videos (owner_id, original_filename, original_path, " +
                "status, file_size) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, video.getOwnerId());
            ps.setString(2, video.getOriginalFilename());
            ps.setString(3, video.getOriginalPath());
            ps.setString(4, video.getStatus());
            ps.setLong(5, video.getFileSize());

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

    public List<Video> findByOwnerId(int ownerId) {
        String sql = "SELECT * FROM videos WHERE owner_id = ? ORDER BY created_at DESC";
        List<Video> videos = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, ownerId);
            rs = ps.executeQuery();

            while (rs.next()) {
                videos.add(extractVideo(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return videos;
    }

    public Video findById(int id) {
        String sql = "SELECT * FROM videos WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractVideo(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return null;
    }

    public boolean updateStatus(int videoId, String status) {
        String sql = "UPDATE videos SET status = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, videoId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public boolean updateThumbnail(int videoId, String thumbnailPath) {
        String sql = "UPDATE videos SET thumbnail_path = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, thumbnailPath);
            ps.setInt(2, videoId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    public int countByStatus(String status) {
        String sql = "SELECT COUNT(*) as count FROM videos WHERE status = ?";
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
        String sql = "SELECT COUNT(*) as count FROM videos";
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

    public boolean delete(int videoId) {
        String sql = "DELETE FROM videos WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
        return false;
    }

    private Video extractVideo(ResultSet rs) throws SQLException {
        Video video = new Video();
        video.setId(rs.getInt("id"));
        video.setOwnerId(rs.getInt("owner_id"));
        video.setOriginalFilename(rs.getString("original_filename"));
        video.setOriginalPath(rs.getString("original_path"));
        video.setThumbnailPath(rs.getString("thumbnail_path"));
        video.setStatus(rs.getString("status"));
        video.setFileSize(rs.getLong("file_size"));
        video.setDuration(rs.getInt("duration"));
        video.setCreatedAt(rs.getTimestamp("created_at"));
        video.setUpdatedAt(rs.getTimestamp("updated_at"));
        return video;
    }
}