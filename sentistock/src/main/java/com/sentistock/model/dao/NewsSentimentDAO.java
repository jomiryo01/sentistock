package com.sentistock.model.dao;

import com.sentistock.model.dto.NewsSentimentDTO;
import com.sentistock.util.DBConnectionMgr;
import com.sentistock.util.PythonApiClient;
import org.json.JSONObject;

import java.sql.*;

public class NewsSentimentDAO {

    /** 최신 감성 분석 데이터 가져오기 (forceUpdate가 true면 무조건 새로 요청) */
    public NewsSentimentDTO getLatestSentiment(String symbol, boolean forceUpdate) throws SQLException {
        if (forceUpdate) return null; // 강제 업데이트면 null 반환해서 requestAnalysis 타게 함

        String sql = "SELECT * FROM news_sentiment WHERE symbol=? AND created_at > NOW() - INTERVAL 1 HOUR ORDER BY created_at DESC LIMIT 1";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, symbol);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return mapRow(rs);
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return null;
    }

    /** Python API 호출하여 분석 수행 및 DB 저장 */
    public NewsSentimentDTO requestAnalysis(String symbol) throws Exception {
        NewsSentimentDTO dto = PythonApiClient.analyzeStock(symbol);
        
        if (dto != null) {
            save(dto);
        }
        return dto;
    }

    private void save(NewsSentimentDTO dto) throws SQLException {
        String sql = "INSERT INTO news_sentiment (symbol, score, summary) VALUES (?,?,?)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, dto.getSymbol());
            pstmt.setDouble(2, dto.getScore());
            pstmt.setString(3, dto.getSummary());
            pstmt.executeUpdate();
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    private NewsSentimentDTO mapRow(ResultSet rs) throws SQLException {
        NewsSentimentDTO dto = new NewsSentimentDTO();
        dto.setId(rs.getInt("id"));
        dto.setSymbol(rs.getString("symbol"));
        dto.setScore(rs.getDouble("score"));
        dto.setSummary(rs.getString("summary"));
        dto.setCreatedAt(rs.getTimestamp("created_at"));
        return dto;
    }
}
