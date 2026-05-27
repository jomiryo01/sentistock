package com.sentistock.controller;

import com.sentistock.model.dao.NewsSentimentDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class NewsServlet extends HttpServlet {

    private final NewsSentimentDAO newsDAO = new NewsSentimentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            req.setAttribute("newsList", newsDAO.findRecent(20));
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "뉴스 데이터를 불러오는 중 오류가 발생했습니다.");
        }
        req.getRequestDispatcher("/WEB-INF/views/news.jsp").forward(req, resp);
    }
}
