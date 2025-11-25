package com.video.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;

import com.video.util.DatabaseUtil;

/**
 * Base class for all DAOs - provides common JDBC operations
 */
public abstract class BaseDAO {
    /**
     * Execute SELECT query and return single result as map
     */
    protected Connection getConnection() throws SQLException {
        return DatabaseUtil.getConnection();
    }

    /**
     * Close resources safely
     */
    protected void close(Connection conn, PreparedStatement ps, ResultSet rs) {
        DatabaseUtil.close(conn, ps, rs);
    }

    /**
     * Close resources safely (no ResultSet)
     */
    protected void close(Connection conn, PreparedStatement ps) {
        DatabaseUtil.close(conn, ps, null);
    }

    /**
     * Execute INSERT query and return generated key
     */
    protected int executeInsert(String sql, Object... params) throws SQLException {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            setParameters(ps, params);
            int affected = ps.executeUpdate();
            if (affected > 0) {
                ResultSet rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } finally {
            close(conn, ps);
        }
        return -1;
    }

    /**
     * Execute UPDATE/DELETE query
     */
    protected boolean executeUpdate(String sql, Object... params) throws SQLException {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = getConnection();
            ps = conn.prepareStatement(sql);
            setParameters(ps, params);
            return ps.executeUpdate() > 0;
        } finally {
            close(conn, ps);
        }
    }

    /**
     * Helper to set PreparedStatement parameters
     */
    protected void setParameters(PreparedStatement ps, Object... params) throws SQLException {
        for (int i = 0; i < params.length; i++) {
            Object param = params[i];
            if (param == null) {
                ps.setNull(i + 1, Types.NULL);
            } else if (param instanceof String) {
                ps.setString(i + 1, (String) param);
            } else if (param instanceof Integer) {
                ps.setInt(i + 1, (Integer) param);
            } else if (param instanceof Long) {
                ps.setLong(i + 1, (Long) param);
            } else if (param instanceof Boolean) {
                ps.setBoolean(i + 1, (Boolean) param);
            } else if (param instanceof java.sql.Timestamp) {
                ps.setTimestamp(i + 1, (java.sql.Timestamp) param);
            }
        }
    }
}
