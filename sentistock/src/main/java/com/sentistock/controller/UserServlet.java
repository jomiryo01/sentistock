package com.sentistock.controller;

import com.sentistock.model.dao.UserDAO;
import com.sentistock.model.dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 15    // 15MB
)
public class UserServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        if (action == null) action = "login";

        String viewPath = "/WEB-INF/views/user/";
        switch (action) {
            case "register":
                req.getRequestDispatcher(viewPath + "register.jsp").forward(req, resp);
                break;
            case "login":
                req.getRequestDispatcher(viewPath + "login.jsp").forward(req, resp);
                break;
            case "logout":
                handleLogout(req, resp);
                break;
            case "profile":
                handleViewProfile(req, resp);
                break;
            case "findPassword":
                req.getRequestDispatcher(viewPath + "findPassword.jsp").forward(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        if ("register".equals(action)) {
            handleRegister(req, resp);
        } else if ("login".equals(action)) {
            handleLogin(req, resp);
        } else if ("updateProfile".equals(action)) {
            handleUpdateProfile(req, resp);
        } else if ("updateImage".equals(action)) {
            handleUpdateImage(req, resp);
        } else if ("findPassword".equals(action)) {
            handleFindPassword(req, resp);
        }
    }

    private void handleLogout(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        // 쿠키 삭제
        Cookie cookie = new Cookie("rememberMe", "");
        cookie.setMaxAge(0);
        cookie.setPath(req.getContextPath());
        resp.addCookie(cookie);

        resp.sendRedirect(req.getContextPath() + "/");
    }

    private void handleViewProfile(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(req, resp);
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String rememberMe = req.getParameter("rememberMe");

        try {
            UserDTO user = userDAO.login(username, password);
            if (user != null) {
                HttpSession session = req.getSession(true);
                session.setAttribute("user", user);

                // 로그인 유지 처리
                if ("on".equals(rememberMe)) {
                    Cookie cookie = new Cookie("rememberMe", username);
                    cookie.setMaxAge(60 * 60 * 24 * 7); // 7일간 유지
                    cookie.setPath(req.getContextPath());
                    resp.addCookie(cookie);
                }

                resp.sendRedirect(req.getContextPath() + "/");
            } else {
                req.setAttribute("errorMsg", "아이디 또는 비밀번호가 일치하지 않습니다.");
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
        String name     = req.getParameter("name");
        String username = req.getParameter("username");
        String email    = req.getParameter("email");
        String password = req.getParameter("password");

        try {
            if (userDAO.isUsernameExists(username)) {
                req.setAttribute("errorMsg", "이미 사용 중인 아이디입니다.");
                req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
                return;
            }
            if (userDAO.isEmailExists(email)) {
                req.setAttribute("errorMsg", "이미 사용 중인 이메일입니다.");
                req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
                return;
            }
            UserDTO user = new UserDTO();
            user.setName(name);
            user.setUsername(username);
            user.setEmail(email);
            user.setPassword(password);

            if (userDAO.register(user)) {
                resp.sendRedirect(req.getContextPath() + "/user?action=login&registered=1");
            } else {
                req.setAttribute("errorMsg", "회원가입에 실패했습니다. 다시 시도해주세요.");
                req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "회원가입 처리 중 오류가 발생했습니다.");
            req.getRequestDispatcher("/WEB-INF/views/user/register.jsp").forward(req, resp);
        }
    }

    private void handleUpdateProfile(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        HttpSession session = req.getSession(false);
        UserDTO sessionUser = (UserDTO) (session != null ? session.getAttribute("user") : null);

        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
            return;
        }

        String newName = req.getParameter("name");
        try {
            if (newName == null || newName.trim().isEmpty()) {
                req.setAttribute("errorMsg", "닉네임을 입력해주세요.");
                req.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(req, resp);
                return;
            }

            if (userDAO.updateName(sessionUser.getId(), newName)) {
                // 세션 정보 갱신
                sessionUser.setName(newName);
                session.setAttribute("user", sessionUser);
                resp.sendRedirect(req.getContextPath() + "/user?action=profile&updated=1");
            } else {
                req.setAttribute("errorMsg", "프로필 수정에 실패했습니다.");
                req.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "오류가 발생했습니다.");
            req.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(req, resp);
        }
    }

    private void handleUpdateImage(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        HttpSession session = req.getSession(false);
        UserDTO sessionUser = (UserDTO) (session != null ? session.getAttribute("user") : null);

        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/user?action=login");
            return;
        }

        try {
            Part filePart = req.getPart("profileImage");
            if (filePart == null || filePart.getSize() == 0) {
                resp.sendRedirect(req.getContextPath() + "/user?action=profile");
                return;
            }

            // 파일 정보 추출
            String originalFileName = filePart.getSubmittedFileName();
            String extension = originalFileName.substring(originalFileName.lastIndexOf("."));
            String savedFileName = UUID.randomUUID().toString() + extension;

            // 실제 저장 경로 (톰캣 배포 경로 내)
            String uploadPath = req.getServletContext().getRealPath("/uploads/profiles");
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            // 파일 저장
            filePart.write(uploadPath + File.separator + savedFileName);

            // DB 업데이트
            if (userDAO.updateProfileImage(sessionUser.getId(), savedFileName)) {
                // 세션 유지 정보 업데이트
                sessionUser.setProfileImage(savedFileName);
                session.setAttribute("user", sessionUser);
                resp.sendRedirect(req.getContextPath() + "/user?action=profile&imgUpdated=1");
            } else {
                req.setAttribute("errorMsg", "이미지 업데이트에 실패했습니다.");
                req.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(req, resp);
            }

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "이미지 업로드 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(req, resp);
        }
    }

    private void handleFindPassword(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        String email = req.getParameter("email");
        try {
            // 실제 메일 서버 연동 전 가상 작업 (이메일 존재 여부만 체크하거나 가상 성공 처리)
            if (email != null && !email.trim().isEmpty()) {
                if (userDAO.isEmailExists(email)) {
                    resp.sendRedirect(req.getContextPath() + "/user?action=findPassword&success=1");
                } else {
                    req.setAttribute("errorMsg", "등록되지 않은 이메일 주소입니다.");
                    req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
                }
            } else {
                req.setAttribute("errorMsg", "이메일을 입력해주세요.");
                req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMsg", "오류가 발생했습니다.");
            req.getRequestDispatcher("/WEB-INF/views/user/findPassword.jsp").forward(req, resp);
        }
    }
}
