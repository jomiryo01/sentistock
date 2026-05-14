package com.sentistock.util;

import org.apache.commons.dbcp2.BasicDataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.Duration;

/**
 * JDBC 커넥션 풀 관리 클래스
 * - 미리 연결을 여러 개 만들어두고 재사용 → 속도 향상
 */
public class DBConnectionMgr {

    private static final BasicDataSource dataSource;

    static {
        dataSource = new BasicDataSource();
        dataSource.setDriverClassName("com.mysql.cj.jdbc.Driver");
        dataSource.setUrl(
            "jdbc:mysql://localhost:3306/sentistock" +
            "?useSSL=false&serverTimezone=Asia/Seoul&characterEncoding=UTF-8&allowPublicKeyRetrieval=true"
        );
        dataSource.setUsername("root");
        dataSource.setPassword("1256");

        dataSource.setInitialSize(5);   // 시작 시 연결 5개 생성
        dataSource.setMaxTotal(20);     // 최대 20개까지 허용
        dataSource.setMinIdle(5);       // 최소 유지 개수
        dataSource.setMaxWait(Duration.ofMillis(3000)); // 3초 내 연결 못 받으면 에러
    }

    /** DB 연결 가져오기 */
    public static Connection getConnection() throws SQLException {
        return dataSource.getConnection();
    }

    /** DB 연결 반납 (커넥션 풀에 돌려줌) */
    public static void freeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
