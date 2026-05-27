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

                System.out.println("[LOGIN] DB user found");
                System.out.println("[LOGIN] hashed=" + hashed);
                System.out.println("[LOGIN] BCrypt result=" + BCrypt.checkpw(password, hashed));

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

    public boolean setResetToken(String email, String token, Timestamp expiresAt) throws SQLException {
        String selectSql = "SELECT id FROM users WHERE email=?";
        String deleteSql = "DELETE FROM password_reset_tokens WHERE user_id=?";
        String insertSql = "INSERT INTO password_reset_tokens (user_id, token, expires_at) VALUES (?,?,?)";

        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement selectPstmt = conn.prepareStatement(selectSql);
            selectPstmt.setString(1, email);
            ResultSet rs = selectPstmt.executeQuery();
            if (!rs.next()) {
                return false;
            }
            int userId = rs.getInt("id");

            PreparedStatement deletePstmt = conn.prepareStatement(deleteSql);
            deletePstmt.setInt(1, userId);
            deletePstmt.executeUpdate();

            PreparedStatement insertPstmt = conn.prepareStatement(insertSql);
            insertPstmt.setInt(1, userId);
            insertPstmt.setString(2, token);
            insertPstmt.setTimestamp(3, expiresAt);
            return insertPstmt.executeUpdate() > 0;
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
    }

    public UserDTO getUserByResetToken(String token) throws SQLException {
        String sql = "SELECT u.id, u.email, u.username, u.name, u.profile_image " +
                     "FROM users u " +
                     "JOIN password_reset_tokens t ON u.id = t.user_id " +
                     "WHERE t.token = ? AND t.expires_at > NOW()";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, token);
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

    public boolean updatePasswordByResetToken(String token, String newPassword) throws SQLException {
        String selectSql = "SELECT user_id FROM password_reset_tokens WHERE token = ? AND expires_at > NOW()";
        String updateSql = "UPDATE users SET password = ? WHERE id = ?";
        String deleteSql = "DELETE FROM password_reset_tokens WHERE token = ?";

        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement selectPstmt = conn.prepareStatement(selectSql);
            selectPstmt.setString(1, token);
            ResultSet rs = selectPstmt.executeQuery();
            if (!rs.next()) {
                return false;
            }
            int userId = rs.getInt("user_id");
            String hashed = BCrypt.hashpw(newPassword, BCrypt.gensalt());

            PreparedStatement updatePstmt = conn.prepareStatement(updateSql);
            updatePstmt.setString(1, hashed);
            updatePstmt.setInt(2, userId);
            boolean updated = updatePstmt.executeUpdate() > 0;

            if (updated) {
                PreparedStatement deletePstmt = conn.prepareStatement(deleteSql);
                deletePstmt.setString(1, token);
                deletePstmt.executeUpdate();
            }
            return updated;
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

    /** 닉네임 수정 */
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
