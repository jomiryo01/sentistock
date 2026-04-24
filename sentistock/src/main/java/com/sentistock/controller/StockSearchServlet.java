package com.sentistock.controller;

import com.sentistock.model.dao.*;
import com.sentistock.model.dto.*;
import com.sentistock.util.PythonApiClient;
import javax.servlet.ServletException;
import javax.servlet.http.*;

import java.io.IOException;
import java.util.List;
import java.util.Map;

public class StockSearchServlet extends HttpServlet {

    private final StockDAO stockDAO = new StockDAO();
    private final NewsSentimentDAO sentimentDAO = new NewsSentimentDAO();
    private final SearchLogDAO searchLogDAO = new SearchLogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String symbol = req.getParameter("symbol");

        if (symbol == null || symbol.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/");
            return;
        }
        symbol = symbol.trim().toUpperCase();

        try {
            // 강제 업데이트 여부 확인
            boolean forceUpdate = "true".equals(req.getParameter("forceUpdate"));
            
            // 1. 검색 로그 기록
            searchLogDAO.insertLog(symbol);

            // 2. 캐시 확인 (강제 업데이트가 아닐 때만 1시간 이내 데이터 사용)
            NewsSentimentDTO sentiment;
            StockDTO stock = stockDAO.findBySymbol(symbol);

            if (forceUpdate || !sentimentDAO.hasRecentAnalysis(symbol)) {
                // 3. Python 서버에 분석 요청
                NewsSentimentDTO fromApi = PythonApiClient.analyzeStock(symbol);
                if (fromApi != null) {
                    sentimentDAO.save(fromApi);
                    stockDAO.upsert(symbol, fromApi.getStockName(), fromApi.getCurrentPrice());
                    sentiment = fromApi;
                    stock = stockDAO.findBySymbol(symbol);
                } else {
                    sentiment = sentimentDAO.findLatestBySymbol(symbol);
                }
            } else {
                sentiment = sentimentDAO.findLatestBySymbol(symbol);
            }

            // 4. 인기 종목 TOP 5
            List<Map<String, Object>> trendingStocks = searchLogDAO.getTopSymbols(5);

            // 5. 로그인 사용자 관심 종목 여부
            boolean isInWatchlist = false;
            HttpSession session = req.getSession(false);
            if (session != null && session.getAttribute("user") != null) {
                UserDTO user = (UserDTO) session.getAttribute("user");
                WatchlistDAO watchlistDAO = new WatchlistDAO();
                isInWatchlist = watchlistDAO.exists(user.getId(), symbol);
            }

            // 6. JSP에 데이터 전달
            req.setAttribute("stock", stock);
            req.setAttribute("sentiment", sentiment);
            req.setAttribute("trendingStocks", trendingStocks);
            req.setAttribute("isInWatchlist", isInWatchlist);
            req.setAttribute("searchedSymbol", symbol);
            req.getRequestDispatcher("/index.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "종목 분석 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/index.jsp").forward(req, resp);
        }
    }
}
