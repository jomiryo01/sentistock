# Sentistock (AI 주식 감성 분석 서비스)

AI를 활용하여 실시간 주가 정보와 뉴스 감성을 분석하여 시각화해주는 웹 서비스입니다.

## 🛠 기술 스택
- **Backend (Java)**: Java 1.8 (Java 8), JSP/Servlet (javax namespace)
- **Backend (Python)**: Python 3.11, FastAPI, yfinance, OpenAI API
- **Database**: MySQL 8.0
- **Server**: Apache Tomcat 9.0
- **Build Tool**: Maven 3.9.6

## ⚙️ 환경 설정

### 1. Python 가상환경 (Anaconda)
파이썬 서버 실행을 위해 아나콘다 가상환경이 필요합니다.
```bash
# 가상환경 생성
conda create -n sentistock python=3.11

# 가상환경 활성화
conda activate sentistock

# 라이브러리 설치
cd python_server
pip install -r requirements.txt
```
> **아나콘다가 없는 경우**, 파이썬 기본 가상환경으로 대체 가능합니다.
> ```bash
> python -m venv venv
> .\venv\Scripts\activate
> pip install -r requirements.txt
> ```

### 2. Database 설정
MySQL에 접속하여 `schema.sql` 파일을 실행해 테이블을 생성합니다.
- 데이터베이스 명: `sentistock`
- 기본 DB 접속 정보는 `src/main/java/com/sentistock/util/DBConnectionMgr.java`에서 수정 가능합니다.

### 3. API Key 설정
`python_server` 폴더에 `.env` 파일을 생성하고 OpenAI API 키를 입력합니다.
```env
OPENAI_API_KEY=your_api_key_here
```

## 🚀 실행 방법

### 1. 파이썬 분석 서버 실행
```bash
cd python_server
conda activate sentistock
python main.py
```
*서버는 http://localhost:8001 에서 대기합니다.*

### 2. 자바 웹 서버 실행
1. Maven을 이용해 프로젝트를 빌드합니다.
   ```bash
   mvn clean package
   ```
2. 생성된 `target/sentistock.war` 파일을 Tomcat 9.0의 `webapps` 폴더에 복사합니다.
3. 톰캣을 실행합니다. (`bin/startup.bat`)

## ✨ 주요 기능
- **실시간 주가 조회**: yfinance를 통한 실시간 한국 주식 데이터 수집
- **진짜 주가 기록 차트**: 최근 30일간의 실제 종가 데이터를 Chart.js로 시각화
- **AI 뉴스 감성 분석**: 최신 뉴스 5건을 분석하여 감성 점수(-1 ~ 1) 산출
- **관심 종목**: 검색한 종목을 내 관심 리스트에 추가 (로그인 필요)
- **네이버 카페형 커뮤니티**: 사이드바 기반의 편리한 종목 토론 게시판 (게시글 검색, 알림 기능 포함)
- **실시간 새로고침**: 캐시를 무시하고 즉시 최신 정보를 가져오는 기능

## 📋 변경 이력

### [2026-05-09] 회원가입, 로그인 및 커뮤니티 UI 전면 개편
- **커뮤니티(게시판) 리디자인**: 네이버 카페 스타일의 레이아웃(좌측 사이드바, 상단 배너) 도입
- **게시글 검색 기능**: 제목 및 내용 통합 검색 기능 추가
- **알림 기능**: 커뮤니티 상단에 유튜브 스타일의 알림 종 아이콘 및 유틸리티 바 배치
- **인증 UI 최적화**: 로그인 및 회원가입 페이지를 독립적인 데스크톱 카드 레이아웃으로 변경
- **보안 및 라우팅**: 모든 JSP 파일을 `WEB-INF` 내부로 이동하여 보안 강화, 경로 기반(`path-based`) URL 라우팅 적용
- **로고 적용**: 모든 페이지에 공식 `logo.png` 이미지 적용 및 텍스트 로고와 통합

### [2026-05-09] 메인화면 UI 변경
- 헤더 로고 텍스트 렌더링 오류 수정 (`Senti stock` → `Sentistock`)
- 챗봇(AI 투자 비서) 버튼을 우측 하단 고정 플로팅 버튼으로 이동
- 기존 챗봇 버튼 위치에 프로필 아이콘 추가 (로그인 전: 사람 아이콘, 로그인 후: 이니셜 아바타)
- 메인 화면 위젯 영역(관심 종목, 실시간 인기 검색) 상단 여백 조정

### [2026-05-09] 버그 수정
- `WatchlistDAO.exists()` — `ResultSet` / `PreparedStatement` 리소스 누수 수정
- `NewsSentimentDAO.hasRecentAnalysis()` — 동일한 리소스 누수 수정
- `watchlist.jsp` — `<title>` 태그가 `<head>` 외부에 렌더링되던 문제 수정
- `header.jsp` — 감성 점수 중립(`neutral`) CSS 클래스 미정의 문제 수정, 페이지별 동적 타이틀 지원 추가
- `index.jsp` — 메인화면 '내 보유 주식' 하드코딩 더미 데이터를 실제 DB 관심 종목 데이터로 교체

### [2026-05-25] 감성 차트 UI 화면구성
- UI 구성
