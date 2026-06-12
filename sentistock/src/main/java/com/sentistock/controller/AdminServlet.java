package com.sentistock.controller;

import com.sentistock.model.dao.AdminDAO;
import com.sentistock.model.dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;

public class AdminServlet extends HttpServlet {

    private final AdminDAO adminDAO = new AdminDAO();

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return false;

        UserDTO user = (UserDTO) session.getAttribute("user");
        return user != null && "admin".equals(user.getUsername());
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
            return;
        }

        try {
            req.setAttribute("userCount", adminDAO.count("users"));
            req.setAttribute("postCount", adminDAO.count("board"));
            req.setAttribute("commentCount", adminDAO.count("comments"));

            req.setAttribute("users", adminDAO.getUsers());
            req.setAttribute("posts", adminDAO.getPosts());
            req.setAttribute("comments", adminDAO.getComments());

            req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp")
               .forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
            return;
        }

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        try {
            if ("hidePost".equals(action)) {
                int postId = Integer.parseInt(req.getParameter("postId"));
                adminDAO.updatePostHidden(postId, true);

            } else if ("showPost".equals(action)) {
                int postId = Integer.parseInt(req.getParameter("postId"));
                adminDAO.updatePostHidden(postId, false);

            } else if ("deletePost".equals(action)) {
                int postId = Integer.parseInt(req.getParameter("postId"));
                adminDAO.deletePost(postId);

            } else if ("hideComment".equals(action)) {
                int commentId = Integer.parseInt(req.getParameter("commentId"));
                adminDAO.updateCommentHidden(commentId, true);

            } else if ("showComment".equals(action)) {
                int commentId = Integer.parseInt(req.getParameter("commentId"));
                adminDAO.updateCommentHidden(commentId, false);

            } else if ("deleteComment".equals(action)) {
                int commentId = Integer.parseInt(req.getParameter("commentId"));
                adminDAO.deleteComment(commentId);

            } else if ("deleteUser".equals(action)) {
                int userId = Integer.parseInt(req.getParameter("userId"));
                adminDAO.deleteUser(userId);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        resp.sendRedirect(req.getContextPath() + "/admin");
    }
}