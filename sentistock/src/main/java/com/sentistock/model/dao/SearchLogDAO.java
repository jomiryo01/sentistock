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

    /** 기존 BYE 코드 호환용 */
    public void logSearch(String symbol) throws SQLException {
        insertLog(symbol);
    }

    /** 인기 검색 종목 TOP N 가져오기 */
    public List<Map<String, Object>> getTopSymbols(int limit) throws SQLException {
        String sql =
                "SELECT symbol, COUNT(*) AS count " +
                "FROM search_log " +
                "WHERE search_time > NOW() - INTERVAL 24 HOUR " +
                "GROUP BY symbol " +
                "ORDER BY count DESC " +
                "LIMIT ?";

        List<Map<String, Object>> list = new ArrayList<>();
        Connection conn = null;

        try {
            conn = DBConnectionMgr.getConnection();

            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);

            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();

                map.put("symbol", rs.getString("symbol"));
                map.put("count", rs.getInt("count"));

                list.add(map);
            }

        } finally {
            DBConnectionMgr.freeConnection(conn);
        }

        return list;
    }
}