package com.sentistock.util;

import com.sentistock.model.dto.NewsSentimentDTO;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDateTime;

/**
 * Python FastAPI 서버와 통신하는 유틸리티 클래스
 * - Java → Python 서버에 HTTP 요청 → JSON 응답 파싱
 */
public class PythonApiClient {

    private static final String PYTHON_SERVER_URL = "http://localhost:8001";
    private static final int TIMEOUT_MS = 30000; // 30초 (AI 분석 시간 고려)

    /**
     * 종목 감성 분석 요청
     * @param symbol 종목 코드 (예: 005930)
     * @return NewsSentimentDTO (실패 시 null)
     */
    public static NewsSentimentDTO analyzeStock(String symbol) {
        try {
            String encodedSymbol = URLEncoder.encode(symbol, "UTF-8");
            URL url = new URL(PYTHON_SERVER_URL + "/analyze?symbol=" + encodedSymbol);

            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(TIMEOUT_MS);
            conn.setReadTimeout(TIMEOUT_MS);
            conn.setRequestProperty("Accept", "application/json");

            int status = conn.getResponseCode();
            if (status != 200) {
                System.err.println("[PythonApiClient] HTTP 오류: " + status);
                return null;
            }

            // 응답 읽기
            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) {
                    sb.append(line);
                }
            }

            // JSON 파싱
            JSONObject json = new JSONObject(sb.toString());

            if (json.has("error")) {
                System.err.println("[PythonApiClient] 분석 오류: " + json.getString("error"));
                return null;
            }

            NewsSentimentDTO dto = new NewsSentimentDTO();
            dto.setSymbol(symbol);
            dto.setScore(json.optDouble("sentiment_score", 0.0));
            dto.setSummary(json.optString("summary", "분석 결과 없음"));
            dto.setCreatedAt(Timestamp.valueOf(LocalDateTime.now()));

            // 현재가 및 주가 기록 정보
            dto.setCurrentPrice(json.optDouble("current_price", 0.0));
            dto.setStockName(json.optString("stock_name", symbol));
            
            if (json.has("history")) {
                dto.setPriceHistory(json.getJSONArray("history").toString());
            }

            return dto;

        } catch (Exception e) {
            System.err.println("[PythonApiClient] 통신 실패: " + e.getMessage());
            return null;
        }
    }
}
