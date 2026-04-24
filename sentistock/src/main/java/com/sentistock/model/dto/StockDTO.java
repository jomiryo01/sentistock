package com.sentistock.model.dto;

public class StockDTO {
    private String symbol;
    private String stockName;
    private double currentPrice;
    private String priceHistory; // JSON string of historical data

    public StockDTO() {}

    public String getSymbol() { return symbol; }
    public void setSymbol(String symbol) { this.symbol = symbol; }

    public String getStockName() { return stockName; }
    public void setStockName(String stockName) { this.stockName = stockName; }

    public double getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(double currentPrice) { this.currentPrice = currentPrice; }

    public String getPriceHistory() { return priceHistory; }
    public void setPriceHistory(String priceHistory) { this.priceHistory = priceHistory; }
}
