package com.sentistock.controller;

import com.sentistock.model.dao.NewsSentimentDAO;
import com.sentistock.model.dao.SearchLogDAO;
import com.sentistock.model.dto.NewsSentimentDTO;
import com.sentistock.model.dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;

public class StockSearchServlet extends HttpServlet {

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

        symbol = symbol.toUpperCase().trim();

        try {
            // 강제 업데이트 여부 확인
            boolean forceUpdate = "true".equals(req.getParameter("force"));

            // 1. 검색 로그 기록
            searchLogDAO.logSearch(symbol);

            // 2. 데이터 확인 (강제 업데이트가 아닐 경우 1시간 이내 데이터 사용)
            NewsSentimentDTO sentiment = sentimentDAO.getLatestSentiment(symbol, forceUpdate);

            // 3. Python 서버에 분석 요청 (데이터가 없거나 업데이트가 필요한 경우)
            if (sentiment == null) {
                sentiment = sentimentDAO.requestAnalysis(symbol);
            }

            // 4. 인기 종목 TOP 5
            req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));

            // 5. 로그인 정보에 따른 검색 기록 업데이트 (필요 시)
            
            // 6. JSP에 데이터 전달
            req.setAttribute("sentiment", sentiment);
            req.getRequestDispatcher("/index.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "종목 분석 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/index.jsp").forward(req, resp);
        }
    }

    /** pathInfo 또는 action 파라미터에서 액션 추출 */
    private String getAction(HttpServletRequest req) {
        String path = req.getPathInfo();
        if (path != null && path.length() > 1) {
            return path.substring(1);
        }
        String action = req.getParameter("action");
        return action != null ? action : "";
    }
}
