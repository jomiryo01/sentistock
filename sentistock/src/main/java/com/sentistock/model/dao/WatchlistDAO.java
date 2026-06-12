package com.sentistock.model.dao;

import com.sentistock.model.dto.WatchlistDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.*;

public class WatchlistDAO {

    /** 관심 종목 추가 */
    public boolean add(int userId, String symbol, double currentPrice) throws SQLException {
        String sql = "INSERT IGNORE INTO watchlist (user_id, symbol, buy_price) VALUES (?,?,?)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, symbol);
            pstmt.setDouble(3, currentPrice);
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 관심 종목 삭제 */
    public boolean remove(int userId, String symbol) throws SQLException {
        String sql = "DELETE FROM watchlist WHERE user_id=? AND symbol=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, symbol);
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 사용자의 관심 종목 목록 조회 (현재가 포함) */
    public List<WatchlistDTO> getList(int userId) throws SQLException {
        String sql = "SELECT w.*, s.stock_name, s.current_price " +
                     "FROM watchlist w " +
                     "LEFT JOIN stocks s ON w.symbol = s.symbol " +
                     "WHERE w.user_id=? ORDER BY w.added_at DESC";
        List<WatchlistDTO> list = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                WatchlistDTO dto = new WatchlistDTO();
                dto.setId(rs.getInt("id"));
                dto.setUserId(rs.getInt("user_id"));
                dto.setSymbol(rs.getString("symbol"));
                dto.setStockName(rs.getString("stock_name") != null
                        ? rs.getString("stock_name") : rs.getString("symbol"));
                dto.setBuyPrice(rs.getDouble("buy_price"));
                dto.setCurrentPrice(rs.getDouble("current_price"));
                dto.setAddedAt(rs.getTimestamp("added_at"));
                list.add(dto);
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return list;
    }

    /** 기존 JSP 호환용: 관심 종목 목록 조회 */
    public List<WatchlistDTO> getWatchlist(int userId) throws SQLException {
        return getList(userId);
    }

    /** 이미 관심 종목에 있는지 확인 */
    public boolean exists(int userId, String symbol) throws SQLException {
        String sql = "SELECT id FROM watchlist WHERE user_id=? AND symbol=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, symbol);
            return pstmt.executeQuery().next();
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }
    public boolean updateBuyPrice(int userId, String symbol, double buyPrice) throws SQLException {
    String sql = "UPDATE watchlist SET buy_price=? WHERE user_id=? AND symbol=?";
    Connection conn = null;

    try {
        conn = DBConnectionMgr.getConnection();
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setDouble(1, buyPrice);
        pstmt.setInt(2, userId);
        pstmt.setString(3, symbol);
        return pstmt.executeUpdate() > 0;
    } finally {
        DBConnectionMgr.freeConnection(conn);
    }
}
}
