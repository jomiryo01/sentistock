package com.sentistock.model.dao;

import com.sentistock.model.dto.UserDTO;
import com.sentistock.util.DBConnectionMgr;

import java.sql.*;

public class UserDAO {

    /** 로그인 - email + password 일치 시 UserDTO 반환 */
    public UserDTO login(String email, String password) throws SQLException {
        String sql = "SELECT id, email, name FROM users WHERE email=? AND password=?";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            pstmt.setString(2, password);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                UserDTO user = new UserDTO();
                user.setId(rs.getInt("id"));
                user.setEmail(rs.getString("email"));
                user.setName(rs.getString("name"));
                return user;
            }
        } finally {
            DBConnectionMgr.freeConnection(conn);
        }
        return null;
    }

    /** 회원가입 */
    public boolean register(UserDTO user) throws SQLException {
        String sql = "INSERT INTO users (email, password, name) VALUES (?,?,?)";
        Connection conn = null;
        try {
            conn = DBConnectionMgr.getConnection();
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user.getEmail());
            pstmt.setString(2, user.getPassword());
            pstmt.setString(3, user.getName());
            return pstmt.executeUpdate() > 0;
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
}
