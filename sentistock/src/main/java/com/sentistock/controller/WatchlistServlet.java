package com.sentistock.controller;

import com.sentistock.model.dao.WatchlistDAO;
import com.sentistock.model.dto.UserDTO;
import com.sentistock.model.dto.WatchlistDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

public class WatchlistServlet extends HttpServlet {

    private final WatchlistDAO watchlistDAO = new WatchlistDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        UserDTO user = (UserDTO) (session != null ? session.getAttribute("user") : null);

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
            return;
        }

        try {
            List<WatchlistDTO> list = watchlistDAO.getWatchlist(user.getId());
            req.setAttribute("watchlist", list);
            req.getRequestDispatcher("/watchlist.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        UserDTO user = (UserDTO) (session != null ? session.getAttribute("user") : null);

        if (user == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String action = req.getParameter("action");
        String symbol = req.getParameter("symbol");

        try {
            if ("add".equals(action)) {
                watchlistDAO.add(user.getId(), symbol);
            } else if ("remove".equals(action)) {
                watchlistDAO.remove(user.getId(), symbol);
            }
            resp.getWriter().print("success");
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().print("error");
        }
    }
}
