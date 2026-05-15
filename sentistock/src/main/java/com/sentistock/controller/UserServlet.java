package com.sentistock.controller;

import com.sentistock.model.dao.UserDAO;
import com.sentistock.model.dto.UserDTO;
import com.sentistock.util.EmailUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.UUID;

public class UserServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String action = getAction(req);

        switch (action) {

            case "login":
                req.getRequestDispatcher("/WEB-INF/views/user/login.jsp").forward(req, resp);
                break;

            case "register":
                req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
                break;

            case "findPassword":
                req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
                break;

            case "resetPassword":
                showResetPassword(req, resp);
                break;

            case "logout":
                HttpSession session = req.getSession(false);
                if (session != null) {
                    session.invalidate();
                }
                resp.sendRedirect(req.getContextPath() + "/");
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        System.out.println("=== LOGIN POST TEST ===");
        System.out.println("action = " + req.getParameter("action"));
        System.out.println("username = " + req.getParameter("username"));
        System.out.println("password = " + req.getParameter("password"));

        String action = getAction(req);

        switch (action) {

            case "login":
                handleLogin(req, resp);
                break;

            case "register":
                handleRegister(req, resp);
                break;

            case "findPassword":
                handleFindPassword(req, resp);
                break;

            case "resetPassword":
                handleResetPassword(req, resp);
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    private String getAction(HttpServletRequest req) {
        String path = req.getPathInfo();

        if (path != null && path.length() > 1) {
            return path.substring(1);
        }

        String action = req.getParameter("action");

        return action != null ? action : "";
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        try {
            UserDTO user = userDAO.login(username, password);

            if (user != null) {

                HttpSession session = req.getSession(true);

                session.setAttribute("user", user);
                resp.sendRedirect(req.getContextPath() + "/");

            } else {

                req.setAttribute("errorMsg", "이메일 또는 비밀번호가 올바르지 않습니다.");

                req.getRequestDispatcher("/WEB-INF/views/user/login.jsp").forward(req, resp);
            }

        } catch (Exception e) {

            e.printStackTrace();

            req.setAttribute("errorMsg", "로그인 처리 중 오류가 발생했습니다.");

            req.getRequestDispatcher("/WEB-INF/views/user/login.jsp").forward(req, resp);
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        String email = req.getParameter("email");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String name = req.getParameter("name");

        try {

            if (userDAO.isEmailExists(email)) {

                req.setAttribute("errorMsg", "이미 사용 중인 이메일입니다.");

                req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);

                return;
            }

            UserDTO user = new UserDTO();

            user.setEmail(email);
            user.setUsername(username);
            user.setPassword(password);
            user.setName(name);

            if (userDAO.register(user)) {

                resp.sendRedirect(
                        req.getContextPath() + "/user?action=login&registered=1"
                );

            } else {

                req.setAttribute("errorMsg",
                        "회원가입에 실패했습니다.");

                req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
            }

        } catch (Exception e) {

            e.printStackTrace();

            req.setAttribute("errorMsg", "회원가입 처리 중 오류가 발생했습니다.");

            req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
        }
    }

    private void handleFindPassword(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {

        String email = req.getParameter("email");
        if (email != null) {
            email = email.trim().toLowerCase();
        }

        try {

            if (email == null || email.isEmpty()) {

                req.setAttribute("errorMsg", "이메일을 입력해주세요.");

                req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);

                return;
            }

            if (!userDAO.isEmailExists(email)) {

                req.setAttribute("errorMsg", "등록되지 않은 이메일 주소입니다.");

                req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);

                return;
            }

            String resetToken = UUID.randomUUID().toString();
            Timestamp expiration = new Timestamp(System.currentTimeMillis() + 60 * 60 * 1000); // 1시간 유효
            userDAO.setResetToken(email, resetToken, expiration);

            String resetLink = req.getRequestURL().append("?action=resetPassword&token=").append(resetToken).toString();

            EmailUtil.sendPasswordResetEmail(email, resetLink);

            resp.sendRedirect(
                    req.getContextPath() + "/user?action=findPassword&success=1"
            );

        } catch (Exception e) {

            e.printStackTrace();

            req.setAttribute("errorMsg", "이메일 발송 중 오류: " + e.getMessage());

            req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
        }
    }

    private void showResetPassword(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String token = req.getParameter("token");
        if (token == null || token.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/user?action=findPassword");
            return;
        }

        try {
            UserDTO user = userDAO.getUserByResetToken(token);
            if (user == null) {
                req.setAttribute("errorMsg", "유효하지 않거나 만료된 비밀번호 재설정 링크입니다.");
                req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
                return;
            }

            req.setAttribute("resetToken", token);
            req.getRequestDispatcher("/WEB-INF/views/user/resetPassword.jsp").forward(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "비밀번호 재설정 페이지를 불러오는 중 오류가 발생했습니다.");
            req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
        }
    }

    private void handleResetPassword(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        String token = req.getParameter("token");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");

        if (token == null || token.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/user?action=findPassword");
            return;
        }

        if (password == null || password.trim().isEmpty() || confirmPassword == null || confirmPassword.trim().isEmpty()) {
            req.setAttribute("errorMsg", "새 비밀번호와 확인 비밀번호를 모두 입력해주세요.");
            req.setAttribute("resetToken", token);
            req.getRequestDispatcher("/WEB-INF/views/user/resetPassword.jsp").forward(req, resp);
            return;
        }

        if (!password.equals(confirmPassword)) {
            req.setAttribute("errorMsg", "비밀번호 확인이 일치하지 않습니다.");
            req.setAttribute("resetToken", token);
            req.getRequestDispatcher("/WEB-INF/views/user/resetPassword.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 4) {
            req.setAttribute("errorMsg", "비밀번호는 4자 이상이어야 합니다.");
            req.setAttribute("resetToken", token);
            req.getRequestDispatcher("/WEB-INF/views/user/resetPassword.jsp").forward(req, resp);
            return;
        }

        try {
            if (userDAO.updatePasswordByResetToken(token, password)) {
                resp.sendRedirect(req.getContextPath() + "/user?action=login&reset=1");
            } else {
                req.setAttribute("errorMsg", "비밀번호 변경에 실패했습니다. 다시 시도해주세요.");
                req.setAttribute("resetToken", token);
                req.getRequestDispatcher("/WEB-INF/views/user/resetPassword.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "비밀번호 변경 중 오류가 발생했습니다.");
            req.setAttribute("resetToken", token);
            req.getRequestDispatcher("/WEB-INF/views/user/resetPassword.jsp").forward(req, resp);
        }
    }
}
