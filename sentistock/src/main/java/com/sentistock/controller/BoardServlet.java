package com.sentistock.controller;

import com.sentistock.model.dao.BoardDAO;
import com.sentistock.model.dao.SearchLogDAO;
import com.sentistock.model.dto.BoardDTO;
import com.sentistock.model.dto.UserDTO;
import com.sentistock.model.dao.CommentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.sentistock.model.dao.NotificationDAO;
import com.sentistock.model.dao.StockDAO;
import com.sentistock.model.dto.StockDTO;
import java.io.IOException;
import java.util.List;

public class BoardServlet extends HttpServlet {

    private final BoardDAO boardDAO = new BoardDAO();
    private final SearchLogDAO searchLogDAO = new SearchLogDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final CommentDAO commentDAO = new CommentDAO();
    private final StockDAO stockDAO = new StockDAO();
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
            System.out.println("[BoardServlet] unknown action = " + action);
            handleList(req, resp);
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
            String action = path.substring(1);

            // JSP 파일로 forward된 경우에는 list 처리
            if (action.endsWith(".jsp")) {
                return "list";
            }

            return action;
        }

        String action = req.getParameter("action");
        return action != null ? action : "";
    }

    private void handleList(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String symbol = req.getParameter("symbol");
        symbol = normalizeSymbol(symbol);

        int page = 1;
        try {
            String pageParam = req.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                page = Integer.parseInt(pageParam);
            }
        } catch (Exception ignored) {
            page = 1;
        }

        try {
            List<BoardDTO> posts = boardDAO.getList(symbol, page, PAGE_SIZE);

            int total = 0;
            try {
                total = boardDAO.getTotalCount(symbol);
            } catch (Exception countError) {
                countError.printStackTrace();
            }

            int totalPages = (int) Math.ceil((double) total / PAGE_SIZE);

            req.setAttribute("posts", posts);
            req.setAttribute("currentPage", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("filterSymbol", symbol);

            req.setAttribute("trendingStocks", new java.util.ArrayList<>());

            // try {
            //     req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));
            // } catch (Exception trendingError) {
            //     trendingError.printStackTrace();
            //     req.setAttribute("trendingStocks", new java.util.ArrayList<>());
            // }

            req.getRequestDispatcher("/WEB-INF/views/board/list.jsp").forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();

            req.setAttribute("posts", new java.util.ArrayList<BoardDTO>());
            req.setAttribute("currentPage", 1);
            req.setAttribute("totalPages", 0);
            req.setAttribute("filterSymbol", symbol);
            req.setAttribute("trendingStocks", new java.util.ArrayList<>());

            req.getRequestDispatcher("/WEB-INF/views/board/list.jsp").forward(req, resp);
        }
    }

    private void handleView(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int postId = Integer.parseInt(req.getParameter("postId"));

        try {
            BoardDTO post = boardDAO.getPost(postId);

            if (post == null) {
                resp.sendRedirect(req.getContextPath() + "/board?action=list");
                return;
            }

            if (post.isHidden()) {
                resp.sendRedirect(req.getContextPath() + "/board?action=list");
                return;
            }

            req.setAttribute("post", post);
            req.setAttribute("comments", commentDAO.findByPostId(postId));
            req.setAttribute("trendingStocks", searchLogDAO.getTopSymbols(5));

            req.getRequestDispatcher("/WEB-INF/views/board/view.jsp")
            .forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board?action=list");
        }
    }

    private void handleWrite(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        requireLogin(req, resp);
        if (resp.isCommitted()) return;
        UserDTO user = (UserDTO) req.getSession().getAttribute("user");

        BoardDTO dto = new BoardDTO();
        dto.setUserId(user.getId());
        dto.setSymbol(normalizeSymbol(req.getParameter("symbol")));
        dto.setTitle(req.getParameter("title"));
        dto.setContent(req.getParameter("content"));

        try {
            int newPostId = boardDAO.insertAndReturnId(dto);

            String symbol = dto.getSymbol();
            String title = dto.getTitle();

            String link = req.getContextPath() + "/board?action=view&postId=" + newPostId;
            String stockName = symbol;

            try {
                StockDTO stock = stockDAO.findBySymbol(symbol);
                if (stock != null && stock.getStockName() != null) {
                    stockName = stock.getStockName();
                }
            } catch (Exception ignored) {}

            notificationDAO.insertForWatchlistUsersExcept(
                    user.getId(),
                    symbol,
                    "관심종목 " + stockName + "에 새 글이 올라왔습니다",
                    link
            );

            notificationDAO.insertForAllExceptWatchlistUsers(
                    user.getId(),
                    symbol,
                    "커뮤니티에 새 글이 등록되었습니다",
                    link
            );

            resp.sendRedirect(req.getContextPath() + "/board?action=list");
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
                resp.sendRedirect(req.getContextPath() + "/board?action=list");
                return;
            }
            req.setAttribute("post", post);
            req.getRequestDispatcher("/WEB-INF/views/board/edit.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board?action=list");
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
        dto.setSymbol(normalizeSymbol(req.getParameter("symbol")));
        dto.setTitle(req.getParameter("title"));
        dto.setContent(req.getParameter("content"));

        try {
            boardDAO.update(dto);
            resp.sendRedirect(req.getContextPath() + "/board?action=view&postId=" + dto.getPostId());
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/board?action=list");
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
        resp.sendRedirect(req.getContextPath() + "/board?action=list");
    }

    /** 로그인 안 되어 있으면 로그인 페이지로 */
    private void requireLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
        }
    }
    private String normalizeSymbol(String input) {
        if (input == null) return null;

        String value = input.trim();
        if (value.isEmpty()) return null;

        if ("삼성전자".equals(value)) return "005930";

        try {
            StockDTO stock = stockDAO.findBySymbol(value);
            if (stock != null) {
                return stock.getSymbol();
            }
        } catch (Exception ignored) {}

        return value;
    }
}
