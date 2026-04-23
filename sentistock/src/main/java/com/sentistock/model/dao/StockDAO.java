package com.sentistock.model.dao;

import com.sentistock.model.dto.StockDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;

public class StockDAO {

    /** 종목 코드로 조회 */
    public StockDTO findBySymbol(String symbol) throws SQLException {
        String sql = "SELECT * FROM stocks WHERE symbol=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, symbol);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                StockDTO stock = new StockDTO();
                stock.setSymbol(rs.getString("symbol"));
                stock.setStockName(rs.getString("stock_name"));
                stock.setCurrentPrice(rs.getDouble("current_price"));
                return stock;
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return null;
    }

    /** 종목 정보 저장 또는 업데이트 (UPSERT) */
    public void upsert(String symbol, String stockName, double currentPrice) throws SQLException {
        String sql = "INSERT INTO stocks (symbol, stock_name, current_price) VALUES (?,?,?) " +
                     "ON DUPLICATE KEY UPDATE stock_name=VALUES(stock_name), current_price=VALUES(current_price)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, symbol);
            pstmt.setString(2, stockName);
            pstmt.setDouble(3, currentPrice);
            pstmt.executeUpdate();
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }
}
