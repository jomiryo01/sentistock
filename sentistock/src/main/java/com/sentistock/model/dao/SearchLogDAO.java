package com.sentistock.model.dao;
// IDE Re-scan trigger

import com.sentistock.util.DBConnectionMgr;
import java.sql.*;
import java.util.*;

public class SearchLogDAO {

    /** 검색 로그 기록 */
    public void logSearch(String symbol) throws SQLException {
        String sql = "INSERT INTO search_logs (symbol) VALUES (?)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, symbol);
            pstmt.executeUpdate();
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 인기 검색 종목 TOP N 가져오기 */
    public List<String> getTopSymbols(int limit) throws SQLException {
        String sql = "SELECT symbol, COUNT(*) as cnt FROM search_logs " +
                     "WHERE created_at > NOW() - INTERVAL 24 HOUR " +
                     "GROUP BY symbol ORDER BY cnt DESC LIMIT ?";
        List<String> list = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(rs.getString("symbol"));
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return list;
    }
}
