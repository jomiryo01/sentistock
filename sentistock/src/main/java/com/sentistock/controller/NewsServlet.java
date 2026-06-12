package com.sentistock.controller;

import com.sentistock.model.dao.NewsSentimentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;

public class NewsServlet extends HttpServlet {
    private final NewsSentimentDAO newsDAO = new NewsSentimentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String symbol = req.getParameter("symbol");

        if (symbol != null && !symbol.trim().isEmpty()) {
            String apiUrl = "http://localhost:8001/analyze?symbol=" +
                    URLEncoder.encode(symbol.trim(), StandardCharsets.UTF_8);

            StringBuilder json = new StringBuilder();
            HttpURLConnection conn = (HttpURLConnection) new URL(apiUrl).openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(20000);

            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) json.append(line);
            }

            req.setAttribute("analysisJson", json.toString());
            req.getRequestDispatcher("/WEB-INF/views/news_detail.jsp").forward(req, resp);
            return;
        }

        try {
            req.setAttribute("newsList", newsDAO.findRecent(20));
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "뉴스 데이터를 불러오는 중 오류가 발생했습니다.");
        }

        req.getRequestDispatcher("/WEB-INF/views/news.jsp").forward(req, resp);
    }
}