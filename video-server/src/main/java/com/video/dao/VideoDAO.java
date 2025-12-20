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
                "status, file_size, title, description, category, tags, privacy, thumbnail_path) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, video.getOwnerId());
            ps.setString(2, video.getOriginalFilename());
            ps.setString(3, video.getOriginalPath());
            ps.setString(4, video.getStatus() != null ? video.getStatus() : "PENDING");
            ps.setLong(5, video.getFileSize());
            ps.setString(6, video.getTitle());
            ps.setString(7, video.getDescription());
            ps.setString(8, video.getCategory());
            ps.setString(9, video.getTags());
            ps.setString(10, video.getPrivacy() != null ? video.getPrivacy() : "PUBLIC");
            ps.setString(11, video.getThumbnailPath());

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

    public boolean updateVideo(Video video) {
        String sql = "UPDATE videos SET title = ?, description = ?, category = ?, tags = ?, privacy = ?, thumbnail_path = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, video.getTitle());
            ps.setString(2, video.getDescription());
            ps.setString(3, video.getCategory());
            ps.setString(4, video.getTags());
            ps.setString(5, video.getPrivacy());
            ps.setString(6, video.getThumbnailPath());
            ps.setInt(7, video.getId());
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

    /**
     * Find public videos (YouTube-like homepage)
     */
    public List<Video> findPublicVideos(int limit) {
        String sql = "SELECT v.*, u.username as owner_username, u.display_name as owner_display_name, " +
                    "u.avatar_path as owner_avatar_path, u.subscriber_count " +
                    "FROM videos v " +
                    "JOIN users u ON v.owner_id = u.id " +
                    "WHERE v.status = 'COMPLETED' AND (v.privacy = 'PUBLIC' OR v.privacy IS NULL) " +
                    "ORDER BY v.created_at DESC LIMIT ?";
        return findVideosWithOwner(sql, limit);
    }

    /**
     * Search videos by title or description
     */
    public List<Video> searchByTitleOrDescription(String query) {
        String sql = "SELECT v.*, u.username as owner_username, u.display_name as owner_display_name, " +
                    "u.avatar_path as owner_avatar_path, u.subscriber_count " +
                    "FROM videos v " +
                    "JOIN users u ON v.owner_id = u.id " +
                    "WHERE v.status = 'COMPLETED' AND (v.privacy = 'PUBLIC' OR v.privacy IS NULL) " +
                    "AND (v.title LIKE ? OR v.description LIKE ? OR v.tags LIKE ?) " +
                    "ORDER BY v.views DESC, v.created_at DESC LIMIT 50";
        
        List<Video> videos = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        String searchPattern = "%" + query + "%";

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, searchPattern);
            ps.setString(2, searchPattern);
            ps.setString(3, searchPattern);
            rs = ps.executeQuery();

            while (rs.next()) {
                videos.add(extractVideoWithOwner(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return videos;
    }

    /**
     * Find videos by category
     */
    public List<Video> findByCategory(String category) {
        String sql = "SELECT v.*, u.username as owner_username, u.display_name as owner_display_name, " +
                    "u.avatar_path as owner_avatar_path, u.subscriber_count " +
                    "FROM videos v " +
                    "JOIN users u ON v.owner_id = u.id " +
                    "WHERE v.status = 'COMPLETED' AND (v.privacy = 'PUBLIC' OR v.privacy IS NULL) AND v.category = ? " +
                    "ORDER BY v.created_at DESC LIMIT 50";
        return findVideosWithOwner(sql, category);
    }

    /**
     * Find trending videos
     */
    public List<Video> findTrending(int limit) {
        String sql = "SELECT v.*, u.username as owner_username, u.display_name as owner_display_name, " +
                    "u.avatar_path as owner_avatar_path, u.subscriber_count, " +
                    "(v.views / GREATEST(TIMESTAMPDIFF(HOUR, v.created_at, NOW()), 1)) as views_per_hour " +
                    "FROM videos v " +
                    "JOIN users u ON v.owner_id = u.id " +
                    "WHERE v.status = 'COMPLETED' AND (v.privacy = 'PUBLIC' OR v.privacy IS NULL) " +
                    "AND v.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) " +
                    "ORDER BY views_per_hour DESC, v.views DESC LIMIT ?";
        return findVideosWithOwner(sql, limit);
    }

    /**
     * Find popular videos
     */
    public List<Video> findPopular(int limit) {
        String sql = "SELECT v.*, u.username as owner_username, u.display_name as owner_display_name, " +
                    "u.avatar_path as owner_avatar_path, u.subscriber_count " +
                    "FROM videos v " +
                    "JOIN users u ON v.owner_id = u.id " +
                    "WHERE v.status = 'COMPLETED' AND (v.privacy = 'PUBLIC' OR v.privacy IS NULL) " +
                    "ORDER BY v.views DESC, v.created_at DESC LIMIT ?";
        return findVideosWithOwner(sql, limit);
    }

    /**
     * Increment view count
     */
    public void incrementViews(int videoId) {
        String sql = "UPDATE videos SET views = views + 1 WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
    }

    /**
     * Increment likes
     */
    public void incrementLikes(int videoId) {
        String sql = "UPDATE videos SET likes = likes + 1 WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
    }

    /**
     * Increment dislikes
     */
    public void incrementDislikes(int videoId) {
        String sql = "UPDATE videos SET dislikes = dislikes + 1 WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
    }

    /**
     * Decrement likes
     */
    public void decrementLikes(int videoId) {
        String sql = "UPDATE videos SET likes = GREATEST(likes - 1, 0) WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
    }

    /**
     * Decrement dislikes
     */
    public void decrementDislikes(int videoId) {
        String sql = "UPDATE videos SET dislikes = GREATEST(dislikes - 1, 0) WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, videoId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, null);
        }
    }

    // Helper methods
    private List<Video> findVideosWithOwner(String sql, int limit) {
        List<Video> videos = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, limit);
            rs = ps.executeQuery();

            while (rs.next()) {
                videos.add(extractVideoWithOwner(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return videos;
    }

    private List<Video> findVideosWithOwner(String sql, String param) {
        List<Video> videos = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, param);
            rs = ps.executeQuery();

            while (rs.next()) {
                videos.add(extractVideoWithOwner(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseUtil.close(conn, ps, rs);
        }
        return videos;
    }

    private Video extractVideo(ResultSet rs) throws SQLException {
        Video video = new Video();
        video.setId(rs.getInt("id"));
        video.setOwnerId(rs.getInt("owner_id"));
        video.setOriginalFilename(getStringOrNull(rs, "original_filename"));
        video.setOriginalPath(getStringOrNull(rs, "original_path"));
        video.setThumbnailPath(getStringOrNull(rs, "thumbnail_path"));
        video.setStatus(getStringOrNull(rs, "status"));
        video.setFileSize(rs.getLong("file_size"));
        video.setDuration(rs.getInt("duration"));
        video.setCreatedAt(rs.getTimestamp("created_at"));
        video.setUpdatedAt(rs.getTimestamp("updated_at"));
        
        // YouTube-like fields (if available)
        video.setTitle(getStringOrNull(rs, "title"));
        video.setDescription(getStringOrNull(rs, "description"));
        video.setTags(getStringOrNull(rs, "tags"));
        video.setCategory(getStringOrNull(rs, "category"));
        video.setViews(getIntOrZero(rs, "views"));
        video.setLikes(getIntOrZero(rs, "likes"));
        video.setDislikes(getIntOrZero(rs, "dislikes"));
        video.setPrivacy(getStringOrNull(rs, "privacy"));
        video.setHlsMasterPlaylist(getStringOrNull(rs, "hls_master_playlist"));
        
        return video;
    }
    
    private String getStringOrNull(ResultSet rs, String columnName) {
        try {
            return rs.getString(columnName);
        } catch (SQLException e) {
            return null;
        }
    }
    
    private int getIntOrZero(ResultSet rs, String columnName) {
        try {
            int value = rs.getInt(columnName);
            return rs.wasNull() ? 0 : value;
        } catch (SQLException e) {
            return 0;
        }
    }

    private Video extractVideoWithOwner(ResultSet rs) throws SQLException {
        Video video = extractVideo(rs);
        
        // Owner information (safe extraction)
        video.setOwnerUsername(getStringOrNull(rs, "owner_username"));
        video.setOwnerDisplayName(getStringOrNull(rs, "owner_display_name"));
        video.setOwnerAvatarPath(getStringOrNull(rs, "owner_avatar_path"));
        video.setSubscriberCount(getIntOrZero(rs, "subscriber_count"));
        
        return video;
    }
}