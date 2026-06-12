package com.sentistock.model.dao;

import com.sentistock.model.dto.BoardDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.*;

public class BoardDAO {

    /** 게시글 목록 조회 (페이징, 종목 필터 가능) */
    public List<BoardDTO> getList(String symbol, int page, int pageSize) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT b.*, u.name AS user_name, " +
                "(SELECT COUNT(*) FROM comments c WHERE c.post_id = b.post_id) AS comment_count " +
                "FROM board b " +
                "JOIN users u ON b.user_id = u.id " +
                "WHERE b.is_hidden = 0 ");

        if (symbol != null && !symbol.isEmpty()) {
            sql.append("AND b.symbol=? ");
        }

        sql.append("ORDER BY b.post_id DESC LIMIT ? OFFSET ?");

        List<BoardDTO> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            int idx = 1;

            if (symbol != null && !symbol.isEmpty()) {
                pstmt.setString(idx++, symbol);
            }

            pstmt.setInt(idx++, pageSize);
            pstmt.setInt(idx, (page - 1) * pageSize);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(mapRow(rs));
            }

            return list;

        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 총 게시글 수 (페이징용) */
    public int getTotalCount(String symbol) throws SQLException {
        String sql = symbol != null && !symbol.isEmpty()
                ? "SELECT COUNT(*) FROM board WHERE is_hidden=0 AND symbol=?"
                : "SELECT COUNT(*) FROM board WHERE is_hidden=0";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);

            if (symbol != null && !symbol.isEmpty()) {
                pstmt.setString(1, symbol);
            }

            rs = pstmt.executeQuery();

            return rs.next() ? rs.getInt(1) : 0;

        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 단건 조회 */
    public BoardDTO getPost(int postId) throws SQLException {
        increaseViewCount(postId);

        String sql = "SELECT b.*, u.name AS user_name FROM board b " +
                     "JOIN users u ON b.user_id = u.id WHERE b.post_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);

            rs = pstmt.executeQuery();

            return rs.next() ? mapRow(rs) : null;

        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 작성 */
    public boolean insert(BoardDTO dto) throws SQLException {
        String sql = "INSERT INTO board (user_id, symbol, title, content) VALUES (?,?,?,?)";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, dto.getUserId());
            pstmt.setString(2, dto.getSymbol());
            pstmt.setString(3, dto.getTitle());
            pstmt.setString(4, dto.getContent());

            return pstmt.executeUpdate() > 0;

        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 작성 후 생성된 post_id 반환 */
    public int insertAndReturnId(BoardDTO dto) throws SQLException {
        String sql = "INSERT INTO board (user_id, symbol, title, content) VALUES (?,?,?,?)";

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setInt(1, dto.getUserId());
            pstmt.setString(2, dto.getSymbol());
            pstmt.setString(3, dto.getTitle());
            pstmt.setString(4, dto.getContent());

            pstmt.executeUpdate();

            rs = pstmt.getGeneratedKeys();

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

    /** 게시글 수정 */
    public boolean update(BoardDTO dto) throws SQLException {
        String sql = "UPDATE board SET title=?, content=?, symbol=? WHERE post_id=? AND user_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, dto.getTitle());
            pstmt.setString(2, dto.getContent());
            pstmt.setString(3, dto.getSymbol());
            pstmt.setInt(4, dto.getPostId());
            pstmt.setInt(5, dto.getUserId());

            return pstmt.executeUpdate() > 0;

        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 게시글 삭제 (본인 글만) */
    public boolean delete(int postId, int userId) throws SQLException {
        String sql = "DELETE FROM board WHERE post_id=? AND user_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, postId);
            pstmt.setInt(2, userId);

            return pstmt.executeUpdate() > 0;

        } finally {
            if (pstmt != null) pstmt.close();
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 조회수 증가 */
    public void increaseViewCount(int postId) throws SQLException {
        String sql = "UPDATE board SET view_count = view_count + 1 WHERE post_id=?";

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBConnectionMgr.getConnection();
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, postId);
            pstmt.executeUpdate();

        } finally {
            if (pstmt != null) pstmt.close();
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
        dto.setViewCount(rs.getInt("view_count"));
        dto.setHidden(rs.getInt("is_hidden") == 1);

        try {
            dto.setCommentCount(rs.getInt("comment_count"));
        } catch (SQLException ignored) {
            dto.setCommentCount(0);
        }

        return dto;
    }
}