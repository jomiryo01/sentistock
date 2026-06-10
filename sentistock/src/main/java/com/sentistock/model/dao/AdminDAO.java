package com.sentistock.model.dao;

import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.*;

public class AdminDAO {

    public int count(String tableName) throws SQLException {
        String sql = "SELECT COUNT(*) FROM " + tableName;

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public List<Map<String, Object>> getUsers() throws SQLException {
        String sql =
                "SELECT id, email, username, name, created_at " +
                "FROM users ORDER BY id DESC";

        List<Map<String, Object>> list = new ArrayList<>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getInt("id"));
                map.put("email", rs.getString("email"));
                map.put("username", rs.getString("username"));
                map.put("name", rs.getString("name"));
                map.put("createdAt", rs.getTimestamp("created_at"));
                list.add(map);
            }

            return list;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public List<Map<String, Object>> getPosts() throws SQLException {
        String sql =
                "SELECT b.post_id, b.title, b.symbol, b.regdate, b.view_count, b.is_hidden, u.name AS user_name " +
                "FROM board b " +
                "JOIN users u ON b.user_id = u.id " +
                "ORDER BY b.post_id DESC";

        List<Map<String, Object>> list = new ArrayList<>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("postId", rs.getInt("post_id"));
                map.put("title", rs.getString("title"));
                map.put("symbol", rs.getString("symbol"));
                map.put("userName", rs.getString("user_name"));
                map.put("regdate", rs.getTimestamp("regdate"));
                map.put("viewCount", rs.getInt("view_count"));
                map.put("hidden", rs.getInt("is_hidden") == 1);
                list.add(map);
            }

            return list;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public List<Map<String, Object>> getComments() throws SQLException {
        String sql =
                "SELECT c.id, c.post_id, c.content, c.created_at, c.is_hidden, u.name AS user_name, b.title AS post_title " +
                "FROM comments c " +
                "JOIN users u ON c.user_id = u.id " +
                "JOIN board b ON c.post_id = b.post_id " +
                "ORDER BY c.id DESC";

        List<Map<String, Object>> list = new ArrayList<>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("commentId", rs.getInt("id"));
                map.put("postId", rs.getInt("post_id"));
                map.put("postTitle", rs.getString("post_title"));
                map.put("content", rs.getString("content"));
                map.put("userName", rs.getString("user_name"));
                map.put("createdAt", rs.getTimestamp("created_at"));
                map.put("hidden", rs.getInt("is_hidden") == 1);
                list.add(map);
            }

            return list;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void updatePostHidden(int postId, boolean hidden) throws SQLException {
        String sql = "UPDATE board SET is_hidden=? WHERE post_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, hidden ? 1 : 0);
            pstmt.setInt(2, postId);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void deletePost(int postId) throws SQLException {
        String deleteCommentsSql = "DELETE FROM comments WHERE post_id=?";
        String deletePostSql = "DELETE FROM board WHERE post_id=?";

        Connection conn = null;
        PreparedStatement pstmt1 = null;
        PreparedStatement pstmt2 = null;

        try {
            conn = DBConnectionMgr.getConnection();

            pstmt1 = conn.prepareStatement(deleteCommentsSql);
            pstmt1.setInt(1, postId);
            pstmt1.executeUpdate();

            pstmt2 = conn.prepareStatement(deletePostSql);
            pstmt2.setInt(1, postId);
            pstmt2.executeUpdate();

        } finally {
            if (pstmt2 != null) pstmt2.close();
            if (pstmt1 != null) pstmt1.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void updateCommentHidden(int commentId, boolean hidden) throws SQLException {
        String sql = "UPDATE comments SET is_hidden=? WHERE id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, hidden ? 1 : 0);
            pstmt.setInt(2, commentId);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void deleteComment(int commentId) throws SQLException {
        String sql = "DELETE FROM comments WHERE id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public void deleteUser(int userId) throws SQLException {
        String deleteNotificationsSql = "DELETE FROM notifications WHERE user_id=?";
        String deleteWatchlistSql = "DELETE FROM watchlist WHERE user_id=?";
        String deleteCommentsSql = "DELETE FROM comments WHERE user_id=?";
        String deletePostsCommentsSql =
                "DELETE c FROM comments c JOIN board b ON c.post_id = b.post_id WHERE b.user_id=?";
        String deletePostsSql = "DELETE FROM board WHERE user_id=?";
        String deleteUserSql = "DELETE FROM users WHERE id=? AND username <> 'admin'";

        Connection conn = null;

        try {
            conn = DBConnectionMgr.getConnection();

            try (PreparedStatement pstmt = conn.prepareStatement(deleteNotificationsSql)) {
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = conn.prepareStatement(deleteWatchlistSql)) {
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = conn.prepareStatement(deleteCommentsSql)) {
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = conn.prepareStatement(deletePostsCommentsSql)) {
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = conn.prepareStatement(deletePostsSql)) {
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = conn.prepareStatement(deleteUserSql)) {
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
            }

        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }
}