package com.sentistock.model.dao;

import com.sentistock.model.dto.CommentDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CommentDAO {

    public void insert(CommentDTO dto) throws SQLException {
        String sql = "INSERT INTO comments (post_id, user_id, content) VALUES (?, ?, ?)";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, dto.getPostId());
            pstmt.setInt(2, dto.getUserId());
            pstmt.setString(3, dto.getContent());
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public List<CommentDTO> findByPostId(int postId) throws SQLException {
        String sql =
                "SELECT c.*, u.name AS user_name " +
                "FROM comments c " +
                "JOIN users u ON c.user_id = u.id " +
                "WHERE c.post_id=? AND c.is_hidden=0 " +
                "ORDER BY c.created_at ASC";

        List<CommentDTO> list = new ArrayList<>();

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                CommentDTO dto = new CommentDTO();
                dto.setId(rs.getInt("id"));
                dto.setPostId(rs.getInt("post_id"));
                dto.setUserId(rs.getInt("user_id"));
                dto.setUserName(rs.getString("user_name"));
                dto.setContent(rs.getString("content"));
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

    public int countByPostId(int postId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM comments WHERE post_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            rs = pstmt.executeQuery();

            if (rs.next()) return rs.getInt(1);
            return 0;
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }
    public void delete(int commentId, int userId) throws SQLException {
        String sql = "DELETE FROM comments WHERE id=? AND user_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            pstmt.setInt(2, userId);
            pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }
}
