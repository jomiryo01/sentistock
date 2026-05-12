package com.sentistock.model.dao;

import com.sentistock.model.dto.UserDTO;
import com.sentistock.util.DBConnectionMgr;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.*;

public class UserDAO {

    /** 로그인 - username + password 일치 시 UserDTO 반환 */
    public UserDTO login(String username, String password) throws SQLException {
        String sql = "SELECT id, email, username, password, name, profile_image FROM users WHERE username=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                String hashed = rs.getString("password");
                if (BCrypt.checkpw(password, hashed)) {
                    UserDTO user = new UserDTO();
                    user.setId(rs.getInt("id"));
                    user.setEmail(rs.getString("email"));
                    user.setUsername(rs.getString("username"));
                    user.setName(rs.getString("name"));
                    user.setProfileImage(rs.getString("profile_image"));
                    return user;
                }
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return null;
    }

    /** 회원가입 */
    public boolean register(UserDTO user) throws SQLException {
        String sql = "INSERT INTO users (email, username, password, name) VALUES (?,?,?,?)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user.getEmail());
            pstmt.setString(2, user.getUsername());
            // 비밀번호 암호화 저장
            String hashed = BCrypt.hashpw(user.getPassword(), BCrypt.gensalt());
            pstmt.setString(3, hashed);
            pstmt.setString(4, user.getName());
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 아이디 중복 확인 */
    public boolean isUsernameExists(String username) throws SQLException {
        String sql = "SELECT id FROM users WHERE username=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            return pstmt.executeQuery().next();
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 이메일 중복 확인 */
    public boolean isEmailExists(String email) throws SQLException {
        String sql = "SELECT id FROM users WHERE email=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            return pstmt.executeQuery().next();
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 아이디로 사용자 정보 가져오기 (자동 로그인용) */
    public UserDTO getUserByUsername(String username) throws SQLException {
        String sql = "SELECT id, email, username, name, profile_image FROM users WHERE username=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                UserDTO user = new UserDTO();
                user.setId(rs.getInt("id"));
                user.setEmail(rs.getString("email"));
                user.setUsername(rs.getString("username"));
                user.setName(rs.getString("name"));
                user.setProfileImage(rs.getString("profile_image"));
                return user;
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return null;
    }

    /** 닉네임(이름) 업데이트 */
    public boolean updateName(int userId, String newName) throws SQLException {
        String sql = "UPDATE users SET name=? WHERE id=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, newName);
            pstmt.setInt(2, userId);
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    /** 프로필 이미지 업데이트 */
    public boolean updateProfileImage(int userId, String fileName) throws SQLException {
        String sql = "UPDATE users SET profile_image=? WHERE id=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, fileName);
            pstmt.setInt(2, userId);
            return pstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }
}
