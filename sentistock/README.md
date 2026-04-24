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
- **실시간 새로고침**: 캐시를 무시하고 즉시 최신 정보를 가져오는 기능
