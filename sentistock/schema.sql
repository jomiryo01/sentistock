-- =============================================
-- Sentistock DB 스키마
-- MySQL Workbench에서 실행하세요
-- =============================================

CREATE DATABASE IF NOT EXISTS sentistock
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE sentistock;

-- 회원 테이블
CREATE TABLE IF NOT EXISTS users (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    email    VARCHAR(100) NOT NULL UNIQUE,
    username VARCHAR(50)  NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    name     VARCHAR(50)  NOT NULL,
    profile_image VARCHAR(255) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    token      VARCHAR(255) NOT NULL UNIQUE,
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 종목 테이블 (현재가 캐시)
CREATE TABLE IF NOT EXISTS stocks (
    symbol        VARCHAR(10)  PRIMARY KEY,
    stock_name    VARCHAR(100),
    current_price DOUBLE       DEFAULT 0,
    updated_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 뉴스 감성 분석 결과
CREATE TABLE IF NOT EXISTS news_sentiment (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    symbol     VARCHAR(10) NOT NULL,
    score      DOUBLE      NOT NULL,
    summary    TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_symbol (symbol)
);

-- 종목 토론 게시판
CREATE TABLE IF NOT EXISTS board (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT         NOT NULL,
    symbol  VARCHAR(10),
    title   VARCHAR(200) NOT NULL,
    content TEXT         NOT NULL,
    regdate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 검색 로그 (실시간 인기 종목용)
CREATE TABLE IF NOT EXISTS search_log (
    log_id      INT AUTO_INCREMENT PRIMARY KEY,
    symbol      VARCHAR(10) NOT NULL,
    search_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_symbol (symbol)
);

-- 관심 종목 (위시리스트)
CREATE TABLE IF NOT EXISTS watchlist (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    user_id   INT         NOT NULL,
    symbol    VARCHAR(10) NOT NULL,
    buy_price DOUBLE      DEFAULT 0,
    added_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_symbol (user_id, symbol),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 테스트 데이터 (선택사항)
INSERT IGNORE INTO users (email, username, password, name) VALUES ('test@test.com', 'test', '$2a$10$abcdefghijklmnopqrstuuuuuuuuuuuuuuuuuuuuuuuuuuuuuu', '테스트유저');
INSERT IGNORE INTO stocks (symbol, stock_name, current_price) VALUES ('005930', '삼성전자', 71500);
INSERT IGNORE INTO stocks (symbol, stock_name, current_price) VALUES ('000660', 'SK하이닉스', 185000);
INSERT IGNORE INTO stocks (symbol, stock_name, current_price) VALUES ('035720', '카카오', 42000);
INSERT IGNORE INTO stocks (symbol, stock_name, current_price) VALUES ('035420', 'NAVER', 178000);
INSERT IGNORE INTO stocks (symbol, stock_name, current_price) VALUES ('005380', '현대차', 205000);
