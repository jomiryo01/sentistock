package com.sentistock.model.dto;

import java.sql.Timestamp;

public class NewsSentimentDTO {
    private int id;
    private String symbol;
    private double score;
    private String summary;
    private Timestamp createdAt;

    // Python API에서 함께 받아오는 추가 필드
    private double currentPrice;
    private String stockName;
    private String priceHistory;

    public NewsSentimentDTO() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getSymbol() { return symbol; }
    public void setSymbol(String symbol) { this.symbol = symbol; }

    public double getScore() { return score; }
    public void setScore(double score) { this.score = score; }

    public String getSummary() { return summary; }
    public void setSummary(String summary) { this.summary = summary; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public double getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(double currentPrice) { this.currentPrice = currentPrice; }

    public String getStockName() { return stockName; }
    public void setStockName(String stockName) { this.stockName = stockName; }

    public String getPriceHistory() { return priceHistory; }
    public void setPriceHistory(String priceHistory) { this.priceHistory = priceHistory; }

    /** 점수를 -100 ~ 100 퍼센트로 변환 (UI 표시용) */
    public int getScorePercent() {
        return (int)(score * 100);
    }

    /** 감성 라벨 반환 */
    public String getSentimentLabel() {
        if (score >= 0.5)  return "매우 긍정";
        if (score >= 0.1)  return "긍정";
        if (score >= -0.1) return "중립";
        if (score >= -0.5) return "부정";
        return "매우 부정";
    }

    /** CSS 색상 클래스 반환 */
    public String getSentimentColor() {
        if (score >= 0.1)  return "positive";
        if (score <= -0.1) return "negative";
        return "neutral";
    }
}
