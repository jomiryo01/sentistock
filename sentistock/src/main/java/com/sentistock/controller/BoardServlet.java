package com.sentistock.controller;

import com.sentistock.model.dao.BoardDAO;
import com.sentistock.model.dao.SearchLogDAO;
import com.sentistock.model.dto.BoardDTO;
import com.sentistock.model.dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

public class BoardServlet extends HttpServlet {

    private final BoardDAO boardDAO = new BoardDAO();
    private final SearchLogDAO searchLogDAO = new SearchLogDAO();
    private static final int PAGE_SIZE = 10;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = getAction(req);

        if (action == null || action.isEmpty() || "list".equals(action)) {
            handleList(req, resp);
        } else if ("view".equals(action)) {
            handleView(req, resp);
        } else if ("write".equals(action)) {
            requireLogin(req, resp);
            if (resp.isCommitted()) return;
            req.getRequestDispatcher("/WEB-INF/views/board/write.jsp").forward(req, resp);
        } else if ("edit".equals(action)) {
            handleEditForm(req, resp);
        } else if ("delete".equals(action)) {
            handleDelete(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/board/list");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = getAction(req);

        if ("write".equals(action)) {
            handleWrite(req, resp);
        } else if ("edit".equals(action)) {
            handleEdit(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    /** pathInfo 또는 action 파라미터에서 액션 추출 */
    private String getAction(HttpServletRequest req) {
        String path = req.getPathInfo();
        if (path != null && path.length() > 1) {
            return path.substring(1); // "/list" -> "list"
        }
        String action = req.getParameter("action");
        return action != null ? action : "";
    }

    private void handleList(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String symbol = req.getParameter("symbol");
        String keyword = req.getParameter("keyword");
        int page = 1;
        try { page = Integer.parseInt(req.getParameter("page")); } catch (Exception ignored) {}

        try {
            List<BoardDTO> posts = boardDAO.getList(symbol, keyword, page, PAGE_SIZE);
            int total = boardDAO.getTotalCount(symbol, keyword);
            int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

            System.out.println("[BOARD] symbol = " + symbol);
            System.out.println("[BOARD] keyword = " + keyword);
            System.out.println("[BOARD] posts size = " + posts.size());
            System.out.println("[BOARD] total = " + total);

            req.setAttribute("posts", posts);
            req.setAttribute("currentPage", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("filterSymbol", symbol);
            req.setAttribute("searchKeyword", keyword);
            req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));
            req.getRequestDispatcher("/WEB-INF/views/board/list.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            if (!resp.isCommitted()) {
                resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "게시판 로딩 실패: " + e.getMessage());
            }
        }
    }

    private void handleView(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int postId = Integer.parseInt(req.getParameter("postId"));
        try {
            BoardDTO post = boardDAO.getPost(postId);
            req.setAttribute("post", post);
            req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));
            req.getRequestDispatcher("/WEB-INF/views/board/view.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board/list");
        }
    }

    private void handleWrite(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        requireLogin(req, resp);
        if (resp.isCommitted()) return;
        UserDTO user = (UserDTO) req.getSession().getAttribute("user");

        BoardDTO dto = new BoardDTO();
        dto.setUserId(user.getId());
        dto.setSymbol(req.getParameter("symbol"));
        dto.setTitle(req.getParameter("title"));
        dto.setContent(req.getParameter("content"));

        try {
            boardDAO.insert(dto);
            resp.sendRedirect(req.getContextPath() + "/board/list");
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "글 작성에 실패했습니다.");
            req.getRequestDispatcher("/WEB-INF/views/board/write.jsp").forward(req, resp);
        }
    }

    private void handleEditForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        requireLogin(req, resp);
        if (resp.isCommitted()) return;
        int postId = Integer.parseInt(req.getParameter("postId"));
        try {
            BoardDTO post = boardDAO.getPost(postId);
            UserDTO user = (UserDTO) req.getSession().getAttribute("user");
            if (post == null || post.getUserId() != user.getId()) {
                resp.sendRedirect(req.getContextPath() + "/board/list");
                return;
            }
            req.setAttribute("post", post);
            req.getRequestDispatcher("/WEB-INF/views/board/edit.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board/list");
        }
    }

    private void handleEdit(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        requireLogin(req, resp);
        if (resp.isCommitted()) return;
        UserDTO user = (UserDTO) req.getSession().getAttribute("user");

        BoardDTO dto = new BoardDTO();
        dto.setPostId(Integer.parseInt(req.getParameter("postId")));
        dto.setUserId(user.getId());
        dto.setSymbol(req.getParameter("symbol"));
        dto.setTitle(req.getParameter("title"));
        dto.setContent(req.getParameter("content"));

        try {
            boardDAO.update(dto);
            resp.sendRedirect(req.getContextPath() + "/board/view?postId=" + dto.getPostId());
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board/list");
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        requireLogin(req, resp);
        if (resp.isCommitted()) return;
        UserDTO user = (UserDTO) req.getSession().getAttribute("user");
        int postId = Integer.parseInt(req.getParameter("postId"));
        try {
            boardDAO.delete(postId, user.getId());
        } catch (Exception e) {
            e.printStackTrace();
        }
        resp.sendRedirect(req.getContextPath() + "/board/list");
    }

    /** 로그인 안되어 있으면 로그인 페이지로 */
    private void requireLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
        }
    }
}
