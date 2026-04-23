package com.sentistock.model.dao;

import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.*;

public class SearchLogDAO {

    /** 검색 로그 기록 */
    public void insertLog(String symbol) throws SQLException {
        String sql = "INSERT INTO search_log (symbol) VALUES (?)";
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

    /**
     * 인기 종목 TOP N 조회 (최근 24시간 기준)
     * @return List<Map> - [{symbol, stock_name, count}, ...]
     */
    public List<Map<String, Object>> getTopSymbols(int limit) throws SQLException {
        String sql = "SELECT sl.symbol, s.stock_name, COUNT(*) AS cnt " +
                     "FROM search_log sl " +
                     "LEFT JOIN stocks s ON sl.symbol = s.symbol " +
                     "WHERE sl.search_time > DATE_SUB(NOW(), INTERVAL 24 HOUR) " +
                     "GROUP BY sl.symbol, s.stock_name " +
                     "ORDER BY cnt DESC " +
                     "LIMIT ?";
        List<Map<String, Object>> result = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("symbol", rs.getString("symbol"));
                row.put("stockName", rs.getString("stock_name") != null
                        ? rs.getString("stock_name") : rs.getString("symbol"));
                row.put("count", rs.getLong("cnt"));
                result.add(row);
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return result;
    }
}
