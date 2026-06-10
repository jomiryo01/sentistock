package com.sentistock.controller;

import com.sentistock.model.dao.BoardDAO;
import com.sentistock.model.dao.CommentDAO;
import com.sentistock.model.dao.NotificationDAO;
import com.sentistock.model.dto.BoardDTO;
import com.sentistock.model.dto.CommentDTO;
import com.sentistock.model.dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;

public class CommentServlet extends HttpServlet {

    private final CommentDAO commentDAO = new CommentDAO();
    private final BoardDAO boardDAO = new BoardDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user/login");
            return;
        }

        UserDTO user = (UserDTO) session.getAttribute("user");

        String action = req.getParameter("action");

        if ("delete".equals(action)) {
            int commentId = Integer.parseInt(req.getParameter("commentId"));
            int postId = Integer.parseInt(req.getParameter("postId"));

            try {
                commentDAO.delete(commentId, user.getId());
            } catch (Exception e) {
                e.printStackTrace();
            }

            resp.sendRedirect(req.getContextPath() + "/board?action=view&postId=" + postId);
            return;
}

        int postId = Integer.parseInt(req.getParameter("postId"));
        String content = req.getParameter("content");

        if (content == null || content.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/board?action=view&postId=" + postId);
            return;
        }

        try {
            CommentDTO comment = new CommentDTO();
            comment.setPostId(postId);
            comment.setUserId(user.getId());
            comment.setContent(content.trim());

            commentDAO.insert(comment);

            BoardDTO post = boardDAO.getPost(postId);

            if (post != null && post.getUserId() != user.getId()) {
                String link = req.getContextPath() + "/board?action=view&postId=" + postId;

                notificationDAO.insert(
                        post.getUserId(),
                        "내 글에 새 댓글이 달렸습니다: " + post.getTitle(),
                        link
                );
            }

            resp.sendRedirect(req.getContextPath() + "/board?action=view&postId=" + postId);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board?action=view&postId=" + postId);
        }
    }
}
