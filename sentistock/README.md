# Sentistock (AI 주식 감성 분석 서비스)

AI를 활용하여 실시간 주가 정보와 뉴스 감성을 분석하여 시각화해주는 웹 서비스입니다.

## 🛠 기술 스택
- **Backend (Java)**: Java 1.8 (Java 8), JSP/Servlet (Jakarta EE 9)
- **Backend (Python)**: Python 3.11, FastAPI, yfinance, OpenAI API
- **Database**: MySQL 8.0
- **Server**: Apache Tomcat 10.0 (Jakarta EE 9 기반)
- **Build Tool**: Maven 3.9.6
- **Authentication**: Session 기반, BCrypt 비밀번호 암호화
- **Email**: JavaMail API (비밀번호 재설정 이메일 발송)

## ⚙️ 환경 설정
dk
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
>
> **중요**: `python main.py`를 실행하기 전에 반드시 `pip install -r requirements.txt`를 동일한 가상환경에서 실행해야 합니다.
> 만약 `ModuleNotFoundError: No module named 'bs4'`가 발생하면, 가상환경이 활성화되지 않았거나 `requirements.txt` 설치가 누락된 상태입니다.

### 2. Database 설정
MySQL에 접속하여 `schema.sql` 파일을 실행해 테이블을 생성합니다.
- 데이터베이스 명: `sentistock`
- 기본 DB 접속 정보는 `src/main/java/com/sentistock/util/DBConnectionMgr.java`에서 수정 가능합니다.

### 3. API Key 설정
`python_server` 폴더에 `.env` 파일을 생성하고 OpenAI API 키를 입력합니다.
```env
OPENAI_API_KEY=your_api_key_here
```

### 4. 이메일 전송 설정
Java 백엔드에서 비밀번호 재설정 이메일을 전송하려면 아래 환경 변수를 설정해야 합니다.
```bash
export EMAIL_SMTP_HOST=smtp.example.com
export EMAIL_SMTP_PORT=587
export EMAIL_SMTP_USER=your_smtp_username
export EMAIL_SMTP_PASS=your_smtp_password
export EMAIL_FROM=no-reply@yourdomain.com
```

## 🚀 실행 방법

### 로컬 개발 환경

#### Step 1 - 환경 설정
1. MySQL 데이터베이스 설정
   ```bash
   mysql -u root -p
   CREATE DATABASE sentistock;
   USE sentistock;
   SOURCE schema.sql;
   ```
   - 데이터베이스 명: `sentistock`
   - DB 접속 정보: [src/main/java/com/sentistock/util/DBConnectionMgr.java](src/main/java/com/sentistock/util/DBConnectionMgr.java)에서 수정

2. OpenAI API 키 설정
   ```bash
   cd python_server
   cat > .env << EOF
   OPENAI_API_KEY=your_api_key_here
   EOF
   ```

3. 이메일 전송 설정 (옵션)
   ```bash
   export EMAIL_SMTP_HOST=smtp.example.com
   export EMAIL_SMTP_PORT=587
   export EMAIL_SMTP_USER=your_smtp_username
   export EMAIL_SMTP_PASS=your_smtp_password
   export EMAIL_FROM=no-reply@yourdomain.com
   ```

#### Step 2 - Python 서버 실행
```bash  
# Python 가상환경 생성 및 활성화
cd python_server
conda create -n sentistock python=3.11
conda activate sentistock

# 필수 패키지 설치
pip install -r requirements.txt

# FastAPI 서버 실행
python main.py
```
✅ 확인: `http://localhost:8001/` 또는 `curl http://localhost:8001/` 

#### Step 3 - Java 웹 앱 빌드
```bash
cd /path/to/sentistock
mvn clean package -DskipTests
```
✅ 확인: `target/sentistock.war` 파일 생성

#### Step 4 - Tomcat 10 실행
```bash
# sentistock.war를 Tomcat webapps에 복사
sudo cp target/sentistock.war /opt/tomcat10/webapps/

# Tomcat 시작
sudo /opt/tomcat10/bin/startup.sh

# 로그 확인
tail -f /opt/tomcat10/logs/catalina.out
```
✅ 확인: `http://localhost:8080/sentistock/` 또는 `curl http://localhost:8080/sentistock`

#### Step 5 - 브라우저에서 접속
```
http://localhost:8080/sentistock/
```

---

### 프로덕션 환경 (AWS EC2 배포)

#### Step 1 - EC2 인스턴스 시작
1. [AWS Console](https://aws.amazon.com)에서 로그인
2. **EC2 → 인스턴스** 메뉴로 이동
3. `sentistock-server` 체크박스 클릭
4. **인스턴스 상태 → 인스턴스 시작** 클릭
5. 상태가 '실행 중'이 될 때까지 대기 (1~2분)
6. **퍼블릭 IPv4 주소** 복사 (매번 바뀜)

#### Step 2 - EC2 서버에 SSH 접속
```bash
# Windows PowerShell 또는 Mac/Linux 터미널
ssh -i /path/to/sentistock-key.pem ubuntu@<퍼블릭_IPv4_주소>

# 접속 확인: ubuntu@ip-xxx:~$ 프롬프트 표시
```

#### Step 3 - Tomcat 실행 확인
```bash
# Tomcat 실행
sudo /opt/tomcat10/bin/startup.sh

# 정상 실행 확인
curl http://localhost:8080/sentistock
# → HTML 코드 반환되면 성공
```

#### Step 4 - Python 서버 실행
```bash
# Python 서버 디렉토리로 이동
cd ~/sentistock/sentistock/python_server

# 가상환경 활성화
source venv/bin/activate

# 백그라운드에서 실행 (nohup 사용)
nohup uvicorn main:app --host 0.0.0.0 --port 8001 &

# 정상 실행 확인
curl http://localhost:8001/
# → {"message": "..."}이 반환되면 성공
```

#### Step 5 - 브라우저에서 접속 확인
```
http://<퍼블릭_IPv4_주소>:8080/sentistock/
```
팀원들에게 이 주소 공유

---

### 코드 업데이트 (GitHub에 새 코드 올라왔을 때)

```bash
# 1. 최신 코드 받기
cd ~/sentistock/sentistock
git pull origin main

# 2. Java 프로젝트 빌드
mvn clean package -DskipTests

# 3. Tomcat에 새 WAR 배포
sudo cp target/sentistock.war /opt/tomcat10/webapps/
sudo /opt/tomcat10/bin/shutdown.sh
sudo /opt/tomcat10/bin/startup.sh

# 4. Python 서버 재시작
pkill -f uvicorn
cd ~/sentistock/sentistock/python_server
source venv/bin/activate
nohup uvicorn main:app --host 0.0.0.0 --port 8001 &
```

---

### 서버 종료

#### AWS EC2 종료
```bash
# 1. SSH 접속 종료
exit

# 2. AWS Console에서
# EC2 → 인스턴스
# sentistock-server 체크 → 인스턴스 상태 → 인스턴스 중지 → 확인
```

⚠️ **주의사항**
- `인스턴스 중지` 후 다시 시작하면 **새로운 IP가 할당**됨 → 팀원들에게 새 IP 공유 필요
- `인스턴스 종료`는 절대 누르지 말 것 (인스턴스 삭제됨)
- `sentistock-key.pem` 파일 백업 필수 (손실 시 접속 불가)

---

### 문제 해결

#### Tomcat 오류 로그 확인
```bash
tail -f /opt/tomcat10/logs/catalina.out
```

#### Python 서버 로그 확인
```bash
tail -f ~/sentistock/sentistock/python_server/nohup.out
```

#### MySQL 상태 확인
```bash
sudo systemctl status mysql
# 꺼져있으면 시작
sudo systemctl start mysql
```

#### 포트 점유 확인
```bash
# 8080 (Java)
sudo lsof -i :8080

# 8001 (Python)
sudo lsof -i :8001
```

## ✨ 주요 기능
- **실시간 주가 조회**: yfinance를 통한 실시간 한국 주식 데이터 수집
- **진짜 주가 기록 차트**: 최근 30일간의 실제 종가 데이터를 Chart.js로 시각화
- **AI 뉴스 감성 분석**: 최신 뉴스 5건을 분석하여 감성 점수(-1 ~ 1) 산출
- **관심 종목**: 검색한 종목을 내 관심 리스트에 추가 (로그인 필요)
- **네이버 카페형 커뮤니티**: 사이드바 기반의 편리한 종목 토론 게시판 (게시글 검색, 알림 기능 포함)
- **실시간 새로고침**: 캐시를 무시하고 즉시 최신 정보를 가져오는 기능

## 📋 변경 이력

### [2026-05-14] Tomcat 10 마이그레이션 및 기능 완성
- **Tomcat 업그레이드**: Tomcat 9.0 → 10.0 (Jakarta EE 9 기반)
- **패키지 마이그레이션**: `javax.servlet.*` → `jakarta.servlet.*`로 전환
- **JSTL 업데이트**: Java EE 4.0 → Jakarta EE 5.0 (오류 수정)
- **web.xml 스키마**: JavaEE 4.0 → Jakarta EE 5.0 네임스페이스로 변경
- **비밀번호 재설정 완성**: 
  - JavaMail을 통한 실제 이메일 발송 구현
  - 토큰 기반 비밀번호 재설정 링크 (30분 유효)
  - 이메일 HTML 템플릿 적용
- **뉴스 페이지 추가**: 최근 감성 분석 뉴스 목록 표시
- **배포 가이드 작성**: EC2 배포 및 로컬 개발 환경 상세 가이드 추가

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
