package com.sentistock.controller;

import com.sentistock.model.dao.NotificationDAO;
import com.sentistock.model.dto.NotificationDTO;
import com.sentistock.model.dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class NotificationServlet extends HttpServlet {

    private final NotificationDAO notificationDAO = new NotificationDAO();

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", " ")
                .replace("\r", " ");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json;charset=UTF-8");

        try {
            HttpSession session = req.getSession(false);

            if (session == null || session.getAttribute("user") == null) {
                resp.getWriter().write("{\"count\":0,\"items\":[]}");
                return;
            }

            UserDTO user = (UserDTO) session.getAttribute("user");

            int count = notificationDAO.countUnread(user.getId());
            List<NotificationDTO> list = notificationDAO.findRecentByUserId(user.getId(), 10);

            StringBuilder sb = new StringBuilder();
            sb.append("{\"count\":").append(count).append(",\"items\":[");

            for (int i = 0; i < list.size(); i++) {
                NotificationDTO n = list.get(i);

                if (i > 0) sb.append(",");

                sb.append("{")
                  .append("\"id\":").append(n.getId()).append(",")
                  .append("\"message\":\"").append(esc(n.getMessage())).append("\",")
                  .append("\"link\":\"").append(esc(n.getLink())).append("\",")
                  .append("\"read\":").append(n.isRead()).append(",")
                  .append("\"createdAt\":\"").append(n.getCreatedAt()).append("\"")
                  .append("}");
            }

            sb.append("]}");

            PrintWriter out = resp.getWriter();
            out.write(sb.toString());

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"count\":0,\"items\":[]}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json;charset=UTF-8");

        try {
            HttpSession session = req.getSession(false);

            if (session == null || session.getAttribute("user") == null) {
                resp.getWriter().write("{\"ok\":false}");
                return;
            }

            UserDTO user = (UserDTO) session.getAttribute("user");
            notificationDAO.markAllRead(user.getId());

            resp.getWriter().write("{\"ok\":true}");

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"ok\":false}");
        }
    }
}