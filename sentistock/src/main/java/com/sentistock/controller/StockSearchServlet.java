package com.sentistock.controller;

import com.sentistock.model.dao.*;
import com.sentistock.model.dto.*;
import com.sentistock.util.PythonApiClient;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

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
            NewsSentimentDTO sentiment;
            StockDTO stock;

            // 1. 먼저 Python 서버로 종목명/종목코드 정규화
            NewsSentimentDTO fromApi = PythonApiClient.analyzeStock(symbol);

            if (fromApi == null || fromApi.getSymbol() == null || fromApi.getStockName() == null) {
                req.setAttribute("errorMsg", "존재하지 않는 종목입니다. 종목명 또는 6자리 종목코드를 다시 확인해주세요.");
                req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));
                req.getRequestDispatcher("/index.jsp").forward(req, resp);
                return;
            }

            // 2. 이제부터는 무조건 정규화된 종목코드 사용
            symbol = fromApi.getSymbol();

            // 3. 1시간 이내 캐시 확인도 정규화된 코드로 확인
            if (!sentimentDAO.hasRecentAnalysis(symbol)) {
                sentimentDAO.save(fromApi);
                stockDAO.upsert(symbol, fromApi.getStockName(), fromApi.getCurrentPrice());
                sentiment = fromApi;
            } else {
                sentiment = sentimentDAO.findLatestBySymbol(symbol);
            }

            stock = stockDAO.findBySymbol(symbol);

            if (stock == null) {
                stockDAO.upsert(symbol, fromApi.getStockName(), fromApi.getCurrentPrice());
                stock = stockDAO.findBySymbol(symbol);
            }

            // 4. 검색 로그는 종목명으로만 저장
            searchLogDAO.insertLog(fromApi.getStockName());

            // 5. 인기 종목 TOP 5
            List<Map<String, Object>> trendingStocks = searchLogDAO.getTopSymbols(5);

            // 6. 로그인 사용자 관심 종목 여부
            boolean isInWatchlist = false;
            HttpSession session = req.getSession(false);
            if (session != null && session.getAttribute("user") != null) {
                UserDTO user = (UserDTO) session.getAttribute("user");
                WatchlistDAO watchlistDAO = new WatchlistDAO();
                isInWatchlist = watchlistDAO.exists(user.getId(), symbol);
            }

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
