package com.sentistock.model.dao;

import com.sentistock.model.dto.NewsSentimentDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class NewsSentimentDAO {

    /** 감성 분석 결과 저장 */
    public void save(NewsSentimentDTO dto) throws SQLException {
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

    /** 특정 종목의 가장 최근 감성 분석 결과 조회 */
    public NewsSentimentDTO findLatestBySymbol(String symbol) throws SQLException {
        String sql = "SELECT * FROM news_sentiment WHERE symbol=? ORDER BY created_at DESC LIMIT 1";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, symbol);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                NewsSentimentDTO dto = new NewsSentimentDTO();
                dto.setId(rs.getInt("id"));
                dto.setSymbol(rs.getString("symbol"));
                dto.setScore(rs.getDouble("score"));
                dto.setSummary(rs.getString("summary"));
                dto.setCreatedAt(rs.getTimestamp("created_at"));
                return dto;
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return null;
    }

    /** 최신 뉴스 감성 분석 결과 목록 조회 */
    public List<NewsSentimentDTO> findRecent(int limit) throws SQLException {
        String sql = "SELECT * FROM news_sentiment ORDER BY created_at DESC LIMIT ?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            ResultSet rs = pstmt.executeQuery();
            List<NewsSentimentDTO> list = new ArrayList<>();
            while (rs.next()) {
                NewsSentimentDTO dto = new NewsSentimentDTO();
                dto.setId(rs.getInt("id"));
                dto.setSymbol(rs.getString("symbol"));
                dto.setScore(rs.getDouble("score"));
                dto.setSummary(rs.getString("summary"));
                dto.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(dto);
            }
            return list;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 1시간 이내 분석 결과가 있는지 확인 (불필요한 API 호출 방지) */
    public boolean hasRecentAnalysis(String symbol) throws SQLException {
        String sql = "SELECT id FROM news_sentiment WHERE symbol=? " +
                     "AND created_at > DATE_SUB(NOW(), INTERVAL 1 HOUR) LIMIT 1";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, symbol);
                try (ResultSet rs = pstmt.executeQuery()) {
                    return rs.next();
                }
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }
}
