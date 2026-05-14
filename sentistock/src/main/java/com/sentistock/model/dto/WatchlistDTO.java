package com.sentistock.model.dto;

import java.sql.Timestamp;

public class WatchlistDTO {
    private int id;
    private int userId;
    private String symbol;
    private String stockName;
    private double buyPrice;
    private double currentPrice;
    private Timestamp addedAt;

    public WatchlistDTO() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getSymbol() { return symbol; }
    public void setSymbol(String symbol) { this.symbol = symbol; }

    public String getStockName() { return stockName; }
    public void setStockName(String stockName) { this.stockName = stockName; }

    public double getBuyPrice() { return buyPrice; }
    public void setBuyPrice(double buyPrice) { this.buyPrice = buyPrice; }

    public double getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(double currentPrice) { this.currentPrice = currentPrice; }

    public Timestamp getAddedAt() { return addedAt; }
    public void setAddedAt(Timestamp addedAt) { this.addedAt = addedAt; }

    /** ?섏씡瑜?怨꾩궛 (%) */
    public double getProfitRate() {
        if (buyPrice == 0) return 0.0;
        return Math.round(((currentPrice - buyPrice) / buyPrice) * 10000.0) / 100.0;
    }

    /** ?섏씡/?먯떎 ?щ? */
    public boolean isProfit() {
        return getProfitRate() >= 0;
    }
}
