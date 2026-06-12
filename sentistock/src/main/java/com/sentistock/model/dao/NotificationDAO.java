package com.sentistock.model.dao;

import com.sentistock.model.dto.NotificationDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class NotificationDAO {

    public int countUnread(int userId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM notifications WHERE user_id=? AND is_read=0";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }

            return 0;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public List<NotificationDTO> findRecentByUserId(int userId, int limit) throws SQLException {
        String sql = "SELECT * FROM notifications WHERE user_id=? ORDER BY created_at DESC LIMIT ?";

        List<NotificationDTO> list = new ArrayList<>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, limit);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                NotificationDTO dto = new NotificationDTO();
                dto.setId(rs.getInt("id"));
                dto.setUserId(rs.getInt("user_id"));
                dto.setMessage(rs.getString("message"));
                dto.setLink(rs.getString("link"));
                dto.setRead(rs.getInt("is_read") == 1);
                dto.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(dto);
            }

            return list;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void markAllRead(int userId) throws SQLException {
        String sql = "UPDATE notifications SET is_read=1 WHERE user_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void insert(int userId, String message, String link) throws SQLException {
        String sql = "INSERT INTO notifications (user_id, message, link) VALUES (?, ?, ?)";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, message);
            pstmt.setString(3, link);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }
    public void insertForAllExceptWatchlistUsers(int writerId, String symbol, String message, String link) throws SQLException {
        String sql =
                "INSERT INTO notifications (user_id, message, link) " +
                "SELECT id, ?, ? FROM users " +
                "WHERE id <> ? " +
                "AND id NOT IN (SELECT user_id FROM watchlist WHERE symbol = ?)";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, message);
            pstmt.setString(2, link);
            pstmt.setInt(3, writerId);
            pstmt.setString(4, symbol);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void insertForWatchlistUsersExcept(int writerId, String symbol, String message, String link) throws SQLException {
        if (symbol == null || symbol.trim().isEmpty()) {
            return;
        }

        String sql =
                "INSERT INTO notifications (user_id, message, link) " +
                "SELECT DISTINCT user_id, ?, ? " +
                "FROM watchlist " +
                "WHERE symbol = ? AND user_id <> ?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, message);
            pstmt.setString(2, link);
            pstmt.setString(3, symbol);
            pstmt.setInt(4, writerId);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }
}
