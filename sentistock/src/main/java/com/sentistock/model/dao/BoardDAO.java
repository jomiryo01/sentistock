package com.sentistock.model.dao;

import com.sentistock.model.dto.BoardDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.*;

public class BoardDAO {

    /** 게시글 목록 조회 (페이지, 종목 필터 가능) */
    public List<BoardDTO> getList(String symbol, String keyword, int page, int pageSize) throws SQLException {
        StringBuilder sql = new StringBuilder(
            "SELECT b.*, u.name AS user_name FROM board b " +
            "JOIN users u ON b.user_id = u.id WHERE 1=1 ");
        
        if (symbol != null && !symbol.isEmpty()) {
            sql.append("AND b.symbol=? ");
        }
        if (keyword != null && !keyword.isEmpty()) {
            sql.append("AND (b.title LIKE ? OR b.content LIKE ?) ");
        }
        sql.append("ORDER BY b.post_id DESC LIMIT ? OFFSET ?");

        List<BoardDTO> list = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql.toString());
            int idx = 1;
            if (symbol != null && !symbol.isEmpty()) {
                pstmt.setString(idx++, symbol);
            }
            if (keyword != null && !keyword.isEmpty()) {
                pstmt.setString(idx++, "%" + keyword + "%");
                pstmt.setString(idx++, "%" + keyword + "%");
            }
            pstmt.setInt(idx++, pageSize);
            pstmt.setInt(idx, (page - 1) * pageSize);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return list;
    }

    /** 총 게시글 수 (페이지네이션용) */
    public int getTotalCount(String symbol, String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM board WHERE 1=1 ");
        if (symbol != null && !symbol.isEmpty()) {
            sql.append("AND symbol=? ");
        }
        if (keyword != null && !keyword.isEmpty()) {
            sql.append("AND (title LIKE ? OR content LIKE ?) ");
        }

        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql.toString());
            int idx = 1;
            if (symbol != null && !symbol.isEmpty()) {
                pstmt.setString(idx++, symbol);
            }
            if (keyword != null && !keyword.isEmpty()) {
                pstmt.setString(idx++, "%" + keyword + "%");
                pstmt.setString(idx++, "%" + keyword + "%");
            }
            ResultSet rs = pstmt.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 단건 조회 */
    public BoardDTO getPost(int postId) throws SQLException {
        String sql = "SELECT b.*, u.name AS user_name FROM board b " +
                     "JOIN users u ON b.user_id = u.id WHERE b.post_id=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            ResultSet rs = pstmt.executeQuery();
            return rs.next() ? mapRow(rs) : null;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 작성 */
    public boolean insert(BoardDTO dto) throws SQLException {
        String sql = "INSERT INTO board (user_id, symbol, title, content) VALUES (?,?,?,?)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, dto.getUserId());
            pstmt.setString(2, dto.getSymbol());
            pstmt.setString(3, dto.getTitle());
            pstmt.setString(4, dto.getContent());
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 수정 */
    public boolean update(BoardDTO dto) throws SQLException {
        String sql = "UPDATE board SET title=?, content=?, symbol=? WHERE post_id=? AND user_id=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, dto.getTitle());
            pstmt.setString(2, dto.getContent());
            pstmt.setString(3, dto.getSymbol());
            pstmt.setInt(4, dto.getPostId());
            pstmt.setInt(5, dto.getUserId());
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 삭제 (본인 글만) */
    public boolean delete(int postId, int userId) throws SQLException {
        String sql = "DELETE FROM board WHERE post_id=? AND user_id=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            pstmt.setInt(2, userId);
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    private BoardDTO mapRow(ResultSet rs) throws SQLException {
        BoardDTO dto = new BoardDTO();
        dto.setPostId(rs.getInt("post_id"));
        dto.setUserId(rs.getInt("user_id"));
        dto.setUserName(rs.getString("user_name"));
        dto.setSymbol(rs.getString("symbol"));
        dto.setTitle(rs.getString("title"));
        dto.setContent(rs.getString("content"));
        dto.setRegdate(rs.getTimestamp("regdate"));
        return dto;
    }
}
