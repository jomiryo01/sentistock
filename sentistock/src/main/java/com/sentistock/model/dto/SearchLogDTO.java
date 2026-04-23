package com.sentistock.model.dto;

import java.sql.Timestamp;

public class SearchLogDTO {
    private int logId;
    private String symbol;
    private Timestamp searchTime;

    public SearchLogDTO() {}

    public int getLogId() { return logId; }
    public void setLogId(int logId) { this.logId = logId; }

    public String getSymbol() { return symbol; }
    public void setSymbol(String symbol) { this.symbol = symbol; }

    public Timestamp getSearchTime() { return searchTime; }
    public void setSearchTime(Timestamp searchTime) { this.searchTime = searchTime; }
}
