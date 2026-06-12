package com.sentistock.controller;

import com.sentistock.model.dao.SearchLogDAO;
import com.sentistock.model.dao.StockDAO;
import com.sentistock.model.dao.WatchlistDAO;
import com.sentistock.model.dto.StockDTO;
import com.sentistock.model.dto.UserDTO;
import com.sentistock.model.dto.WatchlistDTO;
import com.sentistock.util.PythonApiClient;
import com.sentistock.model.dto.NewsSentimentDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

public class WatchlistServlet extends HttpServlet {

    private final WatchlistDAO watchlistDAO = new WatchlistDAO();
    private final StockDAO stockDAO = new StockDAO();
    private final SearchLogDAO searchLogDAO = new SearchLogDAO();
    

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        requireLogin(req, resp);
        if (resp.isCommitted()) return;

        UserDTO user = (UserDTO) req.getSession().getAttribute("user");
        String action = getAction(req);

        if (action.isEmpty() || "list".equals(action)) {
            try {
                List<WatchlistDTO> list = watchlistDAO.getList(user.getId());
                req.setAttribute("watchlist", list);
                req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));
                req.getRequestDispatcher("/watchlist.jsp").forward(req, resp);
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/");
            }
        } else if ("remove".equals(action)) {
            String symbol = req.getParameter("symbol");
            symbol = normalizeSymbol(symbol);
            try {
                watchlistDAO.remove(user.getId(), symbol);
            } catch (Exception e) {
                e.printStackTrace();
            }
            resp.sendRedirect(req.getContextPath() + "/watchlist?action=list");
        } else if ("add".equals(action)) {
            String symbol = normalizeSymbol(req.getParameter("symbol"));

            try {
                StockDTO stock = stockDAO.findBySymbol(symbol);
                double currentPrice = stock != null ? stock.getCurrentPrice() : 0;
                watchlistDAO.add(user.getId(), symbol, currentPrice);
            } catch (Exception e) {
                e.printStackTrace();
            }

            String referer = req.getHeader("Referer");
            resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/watchlist?action=list");
        } else {
                resp.sendRedirect(req.getContextPath() + "/watchlist?action=list");
            }
    }
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        requireLogin(req, resp);
        if (resp.isCommitted()) return;

            UserDTO user = (UserDTO) req.getSession().getAttribute("user");
            String action = getAction(req);

            if ("add".equals(action)) {
                String symbol = normalizeSymbol(req.getParameter("symbol"));

                try {
                    StockDTO stock = stockDAO.findBySymbol(symbol);
                    double currentPrice = stock != null ? stock.getCurrentPrice() : 0;
                    watchlistDAO.add(user.getId(), symbol, currentPrice);
                } catch (Exception e) {
                    e.printStackTrace();
                }

                String referer = req.getHeader("Referer");
                resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/watchlist?action=list");

            } else if ("remove".equals(action)) {
                String symbol = normalizeSymbol(req.getParameter("symbol"));

                try {
                    watchlistDAO.remove(user.getId(), symbol);
                } catch (Exception e) {
                    e.printStackTrace();
                }

                String referer = req.getHeader("Referer");
                resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/watchlist?action=list");

            } else {
                resp.sendRedirect(req.getContextPath() + "/watchlist?action=list");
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

    private String normalizeSymbol(String inputSymbol) {
    if (inputSymbol == null) return null;

    String symbol = inputSymbol.trim();
    if (symbol.isEmpty()) return null;

    try {
        // 이미 005930 같은 코드면 DB에서 확인
        StockDTO stock = stockDAO.findBySymbol(symbol);
        if (stock != null && stock.getSymbol() != null) {
            return stock.getSymbol();
        }

        // 종목명/종목코드 둘 다 Python API로 분석해서 실제 종목코드 받기
        NewsSentimentDTO analyzed = PythonApiClient.analyzeStock(symbol);
        if (analyzed != null && analyzed.getSymbol() != null) {
            return analyzed.getSymbol();
        }

    } catch (Exception e) {
        e.printStackTrace();
    }

    return symbol;
}

    private void requireLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
        }
    }
}
