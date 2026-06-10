# 📈 SentiStock

AI 기반 주식 정보 분석 및 커뮤니티 플랫폼

---

## 1. 프로젝트 소개

SentiStock은 개인 투자자를 위한 주식 정보 분석 웹 서비스입니다.

사용자는 종목명 또는 종목코드로 주식을 검색할 수 있고, 실시간 현재가, 기간별 주가 차트, 뉴스 감성분석 결과, AI 투자 요약, 관심종목, 커뮤니티, 알림 기능을 사용할 수 있습니다.

또한 관리자 계정으로 로그인하면 관리자 대시보드에서 회원, 게시글, 댓글을 관리할 수 있습니다.

---

## 2. 주요 기능

### 2.1 회원 기능

* 회원가입
* 로그인 / 로그아웃
* 비밀번호 찾기
* 프로필 수정
* 프로필 이미지 변경
* 관리자 계정 로그인 시 관리자 대시보드 자동 이동

---

### 2.2 주식 검색 기능

* 종목코드 검색
* 종목명 검색
* 한글 종목명 자동완성
* 잘못된 검색어 인기검색어 저장 방지
* 종목명/종목코드 검색 통합
* 검색 결과 캐싱
* 인기검색어 TOP 표시

예시

```text
005930 검색 → 삼성전자 조회
삼성전자 검색 → 005930으로 변환 후 조회
삼성 검색 → 자동완성 목록 표시
```

---

### 2.3 종목 상세 기능

* 종목명 표시
* 종목코드 표시
* 현재가 표시
* 시장 구분 표시
* 기간별 주가 차트 표시
* 1개월 / 3개월 / 6개월 / 1년 차트 전환
* 관심종목 등록 버튼
* 해당 종목 토론방 이동 버튼

---

### 2.4 주가 차트 기능

Python 서버에서 네이버 금융 일별시세를 크롤링하여 주가 히스토리를 반환합니다.

프론트에서는 Chart.js를 이용하여 주가 추이를 표시합니다.

지원 기간

```text
1개월
3개월
6개월
1년
```

---

### 2.5 관심종목 기능

* 관심종목 등록
* 관심종목 제거
* 관심종목 현재가 표시
* 관심종목 관련 게시글 작성 시 알림 생성
* 관심종목 저장 시 종목명을 종목코드로 정규화

예시

```text
삼성전자 관심등록
→ DB에는 삼성전자가 아니라 005930으로 저장
```

---

### 2.6 뉴스 감성분석 기능

Python FastAPI 서버에서 종목 관련 뉴스를 수집하고 감성분석을 수행합니다.

기능

* 네이버 금융 뉴스 수집
* 뉴스 제목 기반 감성분석
* 긍정 / 부정 / 중립 판단
* 감성 점수 계산
* AI 뉴스 요약 브리핑 제공
* 분석 뉴스 수 표시

---

### 2.7 AI 대시보드 기능

별도의 AI 서버인 `sentistock_chatbot`에서 네이버 뉴스 API와 Hugging Face 감성분석 모델을 사용합니다.

기능

* 종목 관련 최신 뉴스 검색
* 뉴스별 감성분석
* 투자 지수 계산
* 긍정 비율 계산
* 부정 비율 계산
* 리스크 뉴스 수 계산
* 대시보드 JSON 반환
* 프론트 대시보드 탭에 표시

---

### 2.8 뉴스 원문 이동 기능

종목 상세 페이지의 뉴스 제목을 클릭하면 원문 기사로 이동합니다.

```text
뉴스 제목 클릭
→ 새 탭에서 원문 기사 열림
```

---

### 2.9 AI 투자 챗봇

`sentistock_chatbot` 서버의 `/chat` API를 사용합니다.

기능

* 사용자의 질문 입력
* Ollama LLM 기반 답변 생성
* 시스템 사용법 설명
* 투자 지수 의미 설명
* 분석 결과 해석
* 챗봇 대화 기록 유지
* 답변 완료 알림 표시

---

### 2.10 커뮤니티 기능

* 게시글 작성
* 게시글 수정
* 게시글 삭제
* 게시글 목록 조회
* 종목별 토론방
* 게시글 상세 조회
* 조회수 증가
* 댓글 수 표시
* 숨김 게시글 일반 사용자에게 미표시

---

### 2.11 댓글 기능

* 댓글 작성
* 댓글 조회
* 댓글 삭제
* 관리자 댓글 숨김
* 관리자 댓글 숨김 해제
* 숨김 댓글 일반 사용자에게 미표시
* 댓글 작성 시 원글 작성자에게 알림 생성

---

### 2.12 알림 기능

상단 종 모양 알림 버튼을 통해 알림을 확인할 수 있습니다.

기능

* 알림 개수 표시
* 1개 이상일 때 숫자 표시
* 10개 이상일 때 `9+` 표시
* 알림 드롭다운 표시
* 알림 읽음 처리
* 알림 클릭 시 해당 게시글 상세로 이동

알림 발생 조건

```text
커뮤니티 새 글 작성
관심종목 관련 새 글 작성
내 글에 댓글 작성
```

---

### 2.13 관리자 기능

관리자 계정

```text
ID : admin
PW : admin
```

관리자 기능

* 관리자 로그인 시 `/admin` 자동 이동
* 관리자만 `/admin` 접근 가능
* 전체 회원 수 확인
* 전체 게시글 수 확인
* 전체 댓글 수 확인
* 회원 목록 조회
* 회원 탈퇴
* 게시글 목록 조회
* 게시글 숨김 처리
* 게시글 숨김 해제
* 게시글 삭제
* 댓글 목록 조회
* 댓글 숨김 처리
* 댓글 숨김 해제
* 댓글 삭제

---

## 3. 시스템 구성

```text
사용자 브라우저
    ↓
JSP / JavaScript
    ↓
Java Servlet
    ↓
MySQL

별도 AI 서버
    ↓
Python FastAPI
    ↓
네이버 금융 / 네이버 뉴스 API / Hugging Face / Ollama
```

---

## 4. 기술 스택

| 구분            | 사용 기술                                |
| ------------- | ------------------------------------ |
| OS            | Windows + WSL Ubuntu 22.04           |
| IDE           | VS Code + WSL 확장                     |
| Frontend      | JSP, HTML, CSS, JavaScript, Chart.js |
| Backend       | Java Servlet                         |
| WAS           | Apache Tomcat 10.1.55                |
| Database      | MySQL                                |
| Build Tool    | Maven                                |
| Python Server | FastAPI                              |
| Python Env    | Miniconda                            |
| AI 감성분석       | Hugging Face Transformers            |
| AI 챗봇         | Ollama LLM                           |
| News API      | Naver News API                       |
| Branch        | BYE                                  |

---

## 5. 프로젝트 구조

```text
sentistock/
├── sentistock/
│   ├── src/
│   │   └── main/
│   │       ├── java/
│   │       │   └── com/sentistock/
│   │       │       ├── controller/
│   │       │       ├── model/
│   │       │       │   ├── dao/
│   │       │       │   └── dto/
│   │       │       └── util/
│   │       │
│   │       └── webapp/
│   │           ├── WEB-INF/
│   │           │   └── views/
│   │           │       ├── admin/
│   │           │       ├── board/
│   │           │       └── user/
│   │           ├── common/
│   │           ├── css/
│   │           ├── index.jsp
│   │           ├── stock_detail.jsp
│   │           └── watchlist.jsp
│   │
│   ├── python_server/
│   │   ├── main.py
│   │   ├── requirements.txt
│   │   └── .env
│   │
│   ├── sentistock_chatbot/
│   │   ├── main.py
│   │   ├── config.py
│   │   ├── schemas.py
│   │   ├── sentiment_service.py
│   │   ├── chatbot_service.py
│   │   ├── ollama_client.py
│   │   ├── news_api_service.py
│   │   ├── requirements.txt
│   │   ├── .env
│   │   ├── .env.example
│   │   └── .gitignore
│   │
│   ├── schema.sql
│   ├── pom.xml
│   └── README.md
```

---

# 6. WSL 개발 환경 설정 가이드

## 6.1 기본 개발 환경

```text
OS: Windows + WSL Ubuntu 22.04
IDE: VS Code + WSL 확장
Java: JDK 17
WAS: Apache Tomcat 10.1.55
DB: MySQL
Python: Miniconda 가상환경
기본 브랜치: BYE
```

JDK 17과 Tomcat 10.1.55는 WSL 홈 디렉터리 `~`에 설치하는 것을 권장합니다.

---

# 7. Git Clone 및 브랜치 설정

```bash
cd ~

git clone https://github.com/jomiryo01/sentistock.git

cd ~/sentistock/sentistock
```

브랜치 확인

```bash
git branch -a
```

merge-bye-ydy-jjw 브랜치로 변경

```bash
git checkout -b merge-bye-ydy-jjw origin/merge-bye-ydy-jjw
```

이미 로컬에 merge-bye-ydy-jjw 브랜치가 있으면

```bash
git checkout merge-bye-ydy-jjw
```

최신 코드 받기

```bash
git pull origin merge-bye-ydy-jjw
```

현재 브랜치 확인

```bash
git rev-parse --abbrev-ref HEAD
```

---

# 8. JDK 17 설치

```bash
sudo apt update

sudo apt install openjdk-17-jdk -y
```

설치 확인

```bash
java -version

javac -version
```

정상적으로 설치되면 Java 17 버전이 출력됩니다.

---

# 9. Apache Tomcat 10.1.55 설치

홈 디렉터리로 이동

```bash
cd ~
```

Tomcat 다운로드

```bash
wget https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.55/bin/apache-tomcat-10.1.55.tar.gz
```

압축 해제

```bash
tar -xzf apache-tomcat-10.1.55.tar.gz
```

실행 권한 부여

```bash
chmod +x ~/apache-tomcat-10.1.55/bin/*.sh
```

Tomcat 실행

```bash
~/apache-tomcat-10.1.55/bin/startup.sh
```

Tomcat 접속 확인

```text
http://localhost:8080
```

Tomcat 종료

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh
```

---

# 10. Miniconda 설치

홈 디렉터리로 이동

```bash
cd ~
```

Miniconda 다운로드

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
```

설치

```bash
bash Miniconda3-latest-Linux-x86_64.sh
```

설치 중 입력

```text
Enter
yes
Enter
yes
```

설정 적용

```bash
source ~/.bashrc
```

설치 확인

```bash
conda --version
```

---

# 11. Python 주식 분석 서버 설정

이 서버는 `python_server` 폴더에서 실행됩니다.

역할

```text
종목명/종목코드 검색
현재가 조회
네이버 금융 뉴스 수집
뉴스 감성분석
주가 히스토리 조회
시장지수 조회
자동완성 API 제공
```

---

## 11.1 가상환경 생성

```bash
conda create -n sentistock python=3.11
```

가상환경 활성화

```bash
conda activate sentistock
```

Python 서버 폴더로 이동

```bash
cd ~/sentistock/sentistock/python_server
```

라이브러리 설치

```bash
pip install -r requirements.txt
```

httpx proxies 관련 오류 방지

```bash
pip uninstall httpx -y

pip install httpx==0.27.2

pip install --upgrade openai
```

---

## 11.2 .env 파일 생성

```bash
nano .env
```

내용 입력

```env
OPENAI_API_KEY=YOUR_OPENAI_API_KEY
```

저장

```text
Ctrl + O
Enter
Ctrl + X
```

`.env` 파일은 GitHub에 업로드하지 않습니다.

---

## 11.3 Python 서버 실행

```bash
python main.py
```

접속 확인

```text
http://localhost:8001/
```

또는

```bash
curl http://localhost:8001/
```

---

## 11.4 Python 주식 분석 서버 주요 API

### 서버 상태 확인

```http
GET /
```

예시

```bash
curl http://localhost:8001/
```

---

### 종목 자동완성

```http
GET /suggest?keyword=삼성
```

예시

```bash
curl "http://localhost:8001/suggest?keyword=삼성"
```

---

### 현재가 조회

```http
GET /price?symbol=005930
GET /price?symbol=삼성전자
```

예시

```bash
curl "http://localhost:8001/price?symbol=005930"
```

---

### 종목 분석

```http
GET /analyze?symbol=005930
GET /analyze?symbol=삼성전자
```

반환 데이터

```json
{
  "symbol": "005930",
  "stock_name": "삼성전자",
  "current_price": 297000,
  "sentiment_score": -0.24,
  "summary": "삼성전자 관련 최근 뉴스 분석 결과...",
  "articles_analyzed": 5,
  "market": "KOSPI/KOSDAQ",
  "history": [
    {
      "date": "2026-06-10",
      "price": 297000
    }
  ]
}
```

---

### 시장 지수 조회

```http
GET /market-index
```

예시

```bash
curl http://localhost:8001/market-index
```

---

# 12. SentiStock AI Server 실행 가이드

`sentistock_chatbot` 서버는 주식 관련 뉴스를 가져와 감성분석을 수행하고, 사용자의 질문에 답변하는 챗봇 기능을 제공하는 FastAPI 기반 서버입니다.

본 서버는 두 가지 AI 모델을 분리해서 사용합니다.

```text
Hugging Face 감성분석 모델
→ 뉴스가 호재인지, 악재인지, 중립인지 판단

Ollama LLM 모델
→ 시스템 사용법 및 분석 결과에 대한 챗봇 답변 생성
```

---

## 12.1 AI Server 프로젝트 구조

```text
sentistock_chatbot/
├─ main.py
├─ config.py
├─ schemas.py
├─ sentiment_service.py
├─ chatbot_service.py
├─ ollama_client.py
├─ news_api_service.py
├─ requirements.txt
├─ .env
├─ .env.example
└─ .gitignore
```

---

## 12.2 실행 환경

권장 Python 버전

```text
Python 3.11
Python 3.12
```

Python 3.14는 일부 라이브러리와 호환 문제가 발생할 수 있으므로 권장하지 않습니다.

---

## 12.3 가상환경 생성 및 실행

프로젝트의 chatbot 폴더로 이동합니다.

```bash
cd ~/sentistock/sentistock/sentistock_chatbot
```

가상환경 생성

```bash
python -m venv .venv
```

Windows에서 가상환경 실행

```bash
.venv\Scripts\activate
```

Mac 또는 Linux에서 가상환경 실행

```bash
source .venv/bin/activate
```

WSL Ubuntu에서는 아래 명령어를 사용합니다.

```bash
source .venv/bin/activate
```

---

## 12.4 라이브러리 설치

```bash
pip install -r requirements.txt
```

requirements.txt 주요 라이브러리

```text
fastapi
uvicorn
requests
pydantic
python-dotenv
transformers
torch
```

---

## 12.5 Ollama 설치 및 모델 준비

챗봇 기능은 Ollama를 사용합니다.

Ollama를 설치한 뒤 사용할 LLM 모델을 다운로드합니다.

```bash
ollama pull qwen2.5:7b
```

모델 실행 확인

```bash
ollama run qwen2.5:7b
```

채팅 화면이 정상적으로 뜨면 준비가 완료된 것입니다.

종료

```text
/bye
```

---

## 12.6 AI Server 환경변수 설정

프로젝트 폴더에 `.env` 파일을 생성합니다.

```bash
nano .env
```

내용 입력

```env
OLLAMA_URL=http://localhost:11434/api/generate
OLLAMA_MODEL=qwen2.5:7b

HF_SENTIMENT_MODEL=nlptown/bert-base-multilingual-uncased-sentiment

NAVER_CLIENT_ID=YOUR_NAVER_CLIENT_ID
NAVER_CLIENT_SECRET=YOUR_NAVER_CLIENT_SECRET
```

`.env` 파일에는 실제 API 키가 들어가므로 GitHub에 업로드하지 않습니다.

---

## 12.7 .gitignore 설정

`.gitignore`에 다음 내용이 포함되어 있어야 합니다.

```gitignore
.env
__pycache__/
*.pyc
.venv/
venv/
```

다른 팀원이 실행할 수 있도록 `.env.example` 파일은 GitHub에 올립니다.

`.env.example`

```env
OLLAMA_URL=http://localhost:11434/api/generate
OLLAMA_MODEL=qwen2.5:7b

HF_SENTIMENT_MODEL=nlptown/bert-base-multilingual-uncased-sentiment

NAVER_CLIENT_ID=your_naver_client_id
NAVER_CLIENT_SECRET=your_naver_client_secret
```

팀원은 `.env.example`을 복사해서 `.env` 파일을 만들고 본인의 API 키를 입력하면 됩니다.

---

## 12.8 네이버 뉴스 API 키 발급

뉴스 데이터를 가져오기 위해 네이버 뉴스 검색 API를 사용합니다.

네이버 개발자센터에서 애플리케이션을 등록한 뒤 다음 값을 발급받아야 합니다.

```text
Client ID
Client Secret
```

발급받은 값은 `.env` 파일에 입력합니다.

```env
NAVER_CLIENT_ID=발급받은_Client_ID
NAVER_CLIENT_SECRET=발급받은_Client_Secret
```

---

## 12.9 AI Server 실행

FastAPI 서버 실행

```bash
python -m uvicorn main:app --host 0.0.0.0 --port 8002 --reload
```

정상 실행 주소

```text
http://127.0.0.1:8002
```

API 문서

```text
http://127.0.0.1:8002/docs
```

프론트의 `stock_detail.jsp`와 `common/header.jsp`에서는 AI 서버 주소를 다음과 같이 사용합니다.

```javascript
const AI_SERVER = 'http://localhost:8002';
```

---

## 12.10 AI Server 주요 API

### 1. 서버 상태 확인

```http
GET /health
```

응답 예시

```json
{
  "status": "ok",
  "ollama_url": "http://localhost:11434/api/generate",
  "ollama_model": "qwen2.5:7b",
  "hf_sentiment_model": "nlptown/bert-base-multilingual-uncased-sentiment"
}
```

---

### 2. 뉴스 1개 감성분석

```http
POST /analyze-news
```

요청 예시

```json
{
  "title": "삼성전자, 1분기 실적 시장 기대치 상회",
  "content": "삼성전자가 올해 1분기 실적에서 시장 예상치를 상회하는 영업이익을 기록했다.",
  "published_at": "2026-04-23",
  "stock_name": "삼성전자"
}
```

이 API는 뉴스 1개를 Hugging Face 감성분석 모델로 분석합니다.

---

### 3. 여러 뉴스 감성분석

```http
POST /analyze-batch
```

요청 예시

```json
{
  "stock_name": "삼성전자",
  "news_list": [
    {
      "title": "삼성전자, 1분기 실적 시장 기대치 상회",
      "content": "삼성전자가 시장 예상치를 상회하는 영업이익을 기록했다.",
      "published_at": "2026-04-23"
    },
    {
      "title": "삼성전자, 글로벌 수요 둔화 우려",
      "content": "글로벌 수요 둔화가 향후 실적에 부담이 될 수 있다는 분석이 나왔다.",
      "published_at": "2026-04-23"
    }
  ]
}
```

이 API는 여러 뉴스의 감성분석 결과를 종합하여 투자 지수를 계산합니다.

---

### 4. 대시보드 데이터 조회

```http
GET /dashboard/{stock_name}?display=5
```

예시

```http
GET /dashboard/삼성전자?display=5
```

동작 과정

```text
종목명 입력
→ 네이버 뉴스 API에서 관련 뉴스 검색
→ Hugging Face 감성분석 모델로 뉴스 분석
→ 투자 지수 계산
→ 대시보드용 JSON 반환
→ 프론트 종목 상세 대시보드 탭에 표시
```

---

### 5. 챗봇 질문

```http
POST /chat
```

요청 예시

```json
{
  "question": "투자 지수는 어떻게 계산돼?"
}
```

챗봇은 뉴스 감성분석을 직접 수행하지 않습니다.

시스템 사용법, 투자 지수의 의미, 대시보드 결과 해석 등에 대해 답변합니다.

분석 결과를 함께 설명시키고 싶을 경우 `context`를 추가할 수 있습니다.

```json
{
  "question": "이 분석 결과를 쉽게 설명해줘",
  "context": {
    "stock_name": "삼성전자",
    "investment_index": 32.5,
    "label": "positive",
    "avg_score": 0.42,
    "positive_ratio": 0.6,
    "negative_ratio": 0.2,
    "risk_count": 1
  }
}
```

---

## 12.11 AI Server 전체 작동 흐름

### 뉴스 감성분석 흐름

```text
프론트에서 종목명 요청
→ FastAPI 서버의 /dashboard/{stock_name} 호출
→ 네이버 뉴스 API에서 뉴스 수집
→ Hugging Face 감성분석 모델 실행
→ 뉴스별 positive / neutral / negative 판단
→ 감성 점수 및 리스크 수준 계산
→ 여러 뉴스 결과를 종합하여 투자 지수 생성
→ 프론트 대시보드에 결과 전달
```

---

### 챗봇 흐름

```text
사용자가 질문 입력
→ FastAPI 서버의 /chat 호출
→ Ollama LLM에 질문 전달
→ 시스템 사용법 또는 분석 결과 의미 설명
→ 사용자에게 답변 반환
```

---

## 12.12 모델 역할 분리

본 프로젝트는 감성분석과 챗봇 기능을 분리하여 설계했습니다.

```text
Hugging Face 감성분석 모델
→ 뉴스 호재 / 악재 / 중립 판단 담당

Ollama LLM 모델
→ 사용자 질문 응답 및 시스템 설명 담당
```

챗봇은 직접 뉴스 감성분석을 수행하지 않고, 시스템 구조나 이미 생성된 분석 결과를 설명하는 역할만 담당합니다.

---

## 12.13 AI Server 실행 시 주의 사항

* `.env` 파일은 GitHub에 업로드하지 않습니다.
* 네이버 뉴스 API를 사용하려면 각자 Client ID와 Client Secret을 발급받아야 합니다.
* Hugging Face 모델은 첫 실행 시 자동으로 다운로드되므로 시간이 걸릴 수 있습니다.
* Ollama가 설치되어 있고 사용할 모델이 다운로드되어 있어야 합니다.
* Ollama가 정상적으로 실행되지 않으면 `/chat` API가 동작하지 않습니다.
* 네이버 뉴스 API는 기사 본문 전체가 아니라 제목과 요약 정보를 제공합니다.
* 대시보드 감성분석 결과는 투자 참고용이며 실제 투자 판단은 추가 확인이 필요합니다.

---

# 13. MySQL 설치

새 터미널을 열고 실행합니다.

```bash
sudo apt update

sudo apt install mysql-server mysql-client -y
```

MySQL 실행

```bash
sudo service mysql start
```

상태 확인

```bash
sudo service mysql status
```

---

# 14. MySQL DB 생성 및 root 비밀번호 설정

처음 접속

```bash
sudo mysql
```

MySQL 안에서 실행

```sql
CREATE DATABASE IF NOT EXISTS sentistock
DEFAULT CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

root 비밀번호 설정

```sql
ALTER USER 'root'@'localhost'
IDENTIFIED WITH mysql_native_password BY 'root';
```

권한 적용

```sql
FLUSH PRIVILEGES;
EXIT;
```

이후부터는 아래 명령어로 접속합니다.

```bash
mysql -u root -p
```

비밀번호

```text
root
```

---

# 15. MySQL 포트 확인

Java 서버의 DB 연결 포트와 실제 MySQL 포트가 다르면 DB 접속 오류가 발생합니다.

현재 MySQL 포트 확인

```bash
sudo ss -ltnp | grep 330
```

예시

```text
LISTEN 0 151 127.0.0.1:3306
```

또는

```text
LISTEN 0 151 127.0.0.1:3307
```

MySQL이 3306이 아니라 3307에서 실행 중이면 `DBConnectionMgr.java`의 JDBC URL 포트도 3307로 변경해야 합니다.

Java와 같은 방식으로 접속 테스트

```bash
mysql -h 127.0.0.1 -P 3306 -u root -proot
```

3307을 쓰는 경우

```bash
mysql -h 127.0.0.1 -P 3307 -u root -proot
```

---

# 16. schema.sql 적용

프로젝트 루트로 이동

```bash
cd ~/sentistock/sentistock
```

schema.sql 적용

```bash
mysql -u root -p sentistock < schema.sql
```

테이블 확인

```bash
mysql -u root -p sentistock -e "SHOW TABLES;"
```

users 컬럼 확인

```bash
mysql -u root -p sentistock -e "DESC users;"
```

board 컬럼 확인

```bash
mysql -u root -p sentistock -e "DESC board;"
```

comments 컬럼 확인

```bash
mysql -u root -p sentistock -e "DESC comments;"
```

---

# 17. 추가 컬럼 확인

관리자 숨김 기능을 사용하려면 아래 컬럼이 필요합니다.

board 테이블

```sql
ALTER TABLE board
ADD COLUMN is_hidden TINYINT(1) DEFAULT 0;
```

comments 테이블

```sql
ALTER TABLE comments
ADD COLUMN is_hidden TINYINT(1) DEFAULT 0;
```

이미 컬럼이 있으면 실행하지 않아도 됩니다.

확인

```sql
DESC board;
DESC comments;
```

---

# 18. DBConnectionMgr.java 수정

파일 위치

```text
~/sentistock/sentistock/src/main/java/com/sentistock/util/DBConnectionMgr.java
```

DB URL 예시

```java
dataSource.setUrl(
    "jdbc:mysql://localhost:3306/sentistock" +
    "?useSSL=false" +
    "&serverTimezone=Asia/Seoul" +
    "&characterEncoding=UTF-8" +
    "&allowPublicKeyRetrieval=true"
);
```

MySQL이 3307에서 실행 중이면 아래처럼 변경합니다.

```java
dataSource.setUrl(
    "jdbc:mysql://localhost:3307/sentistock" +
    "?useSSL=false" +
    "&serverTimezone=Asia/Seoul" +
    "&characterEncoding=UTF-8" +
    "&allowPublicKeyRetrieval=true"
);
```

DB 아이디와 비밀번호

```java
dataSource.setUsername("root");
dataSource.setPassword("root");
```

DB 매칭이 안 될 경우 아래 항목을 확인합니다.

```text
MySQL 실제 실행 포트: 3306 또는 3307
DBConnectionMgr.java의 JDBC URL 포트
setUsername("root")
setPassword("root")
sentistock 데이터베이스 존재 여부
schema.sql 적용 여부
```

---

# 19. 이메일 환경변수 설정

Tomcat이 이메일 설정을 읽을 수 있도록 `setenv.sh` 파일을 생성합니다.

```bash
nano ~/apache-tomcat-10.1.55/bin/setenv.sh
```

내용 입력

```bash
export EMAIL_SMTP_HOST=smtp.gmail.com
export EMAIL_SMTP_PORT=587
export EMAIL_SMTP_USER=your_email@example.com
export EMAIL_SMTP_PASS=your_gmail_app_password
export EMAIL_FROM=your_email@example.com
```

Gmail을 사용하는 경우 일반 비밀번호가 아니라 앱 비밀번호를 사용해야 합니다.

실제 비밀번호나 앱 비밀번호는 GitHub에 올리지 마세요.

권한 부여

```bash
chmod +x ~/apache-tomcat-10.1.55/bin/setenv.sh
```

---

# 20. Java 빌드

프로젝트 루트로 이동

```bash
cd ~/sentistock/sentistock
```

Maven 빌드

```bash
mvn clean package -DskipTests
```

빌드 성공 후 확인

```bash
ls target
```

아래 파일이 있어야 합니다.

```text
sentistock.war
```

---

# 21. Tomcat 배포

기존 배포 삭제

```bash
rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock

rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war
```

새 WAR 복사

```bash
cp target/sentistock.war ~/apache-tomcat-10.1.55/webapps/
```

Tomcat 재시작

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh

~/apache-tomcat-10.1.55/bin/startup.sh
```

접속

```text
http://localhost:8080/sentistock/
```

---

# 22. Tomcat 최신 WAR 반영 확인

빌드 후에도 예전 코드가 실행되면 기존 배포 폴더나 Tomcat 캐시가 남아 있을 수 있습니다.

Tomcat 종료

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh
```

기존 배포 및 캐시 삭제

```bash
rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock

rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war

rm -rf ~/apache-tomcat-10.1.55/work/Catalina
```

새 WAR 복사

```bash
cp ~/sentistock/sentistock/target/sentistock.war ~/apache-tomcat-10.1.55/webapps/
```

Tomcat 재시작

```bash
~/apache-tomcat-10.1.55/bin/startup.sh
```

실행 중인 Tomcat 확인

```bash
ps aux | grep tomcat
```

8080 포트 확인

```bash
ss -ltnp | grep java
```

---

# 23. 전체 실행 순서 요약

## 터미널 1 : MySQL

```bash
sudo service mysql start
```

---

## 터미널 2 : Python 주식 분석 서버

```bash
conda activate sentistock

cd ~/sentistock/sentistock/python_server

python main.py
```

실행 주소

```text
http://localhost:8001
```

---

## 터미널 3 : AI 챗봇 서버

```bash
cd ~/sentistock/sentistock/sentistock_chatbot

source .venv/bin/activate

uvicorn main:app --reload --port 8002
```

실행 주소

```text
http://localhost:8002
```

API 문서

```text
http://localhost:8002/docs
```

---

## 터미널 4 : Java 서버 빌드 및 Tomcat 실행

```bash
cd ~/sentistock/sentistock

mvn clean package -DskipTests

rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock

rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war

cp target/sentistock.war ~/apache-tomcat-10.1.55/webapps/

~/apache-tomcat-10.1.55/bin/shutdown.sh

~/apache-tomcat-10.1.55/bin/startup.sh
```

접속

```text
http://localhost:8080/sentistock/
```

---

# 24. 관리자 계정

관리자 계정은 웹 회원가입에서 아래 정보로 가입합니다.

```text
이메일: jaho0130@tukorea.ac.kr
아이디: admin
비밀번호: admin
이름: 관리자
```

관리자 로그인 시 자동으로 관리자 대시보드로 이동합니다.

관리자 접속 주소

```text
http://localhost:8080/sentistock/admin
```

DB에 직접 평문 비밀번호로 admin 계정을 넣으면 로그인되지 않을 수 있습니다.

이유는 일반 회원가입 시 비밀번호가 BCrypt 방식으로 암호화되어 저장되기 때문입니다.

---

# 25. 오류 확인 명령어

Tomcat 오류 로그

```bash
tail -n 120 ~/apache-tomcat-10.1.55/logs/catalina.out
```

Tomcat 로그 실시간 확인

```bash
tail -f ~/apache-tomcat-10.1.55/logs/catalina.out
```

MySQL 접속 확인

```bash
mysql -u root -p sentistock -e "SELECT id, email, username, name, created_at FROM users;"
```

Python 주식 분석 서버 확인

```bash
curl http://localhost:8001/
```

AI 챗봇 서버 확인

```bash
curl http://localhost:8002/health
```

MySQL 포트 확인

```bash
sudo ss -ltnp | grep 330
```

Java 서버 포트 확인

```bash
ss -ltnp | grep java
```

현재 브랜치 확인

```bash
git rev-parse --abbrev-ref HEAD
```

빌드된 클래스에 DB 비밀번호가 반영됐는지 확인

```bash
strings target/classes/com/sentistock/util/DBConnectionMgr.class | grep root
```

Tomcat에 배포된 클래스 확인

```bash
strings ~/apache-tomcat-10.1.55/webapps/sentistock/WEB-INF/classes/com/sentistock/util/DBConnectionMgr.class | grep root
```

---

# 26. 자주 발생하는 문제

## 26.1 Access denied for user 'root'@'localhost'

원인

```text
MySQL 비밀번호가 root가 아님
Java의 DB 포트와 실제 MySQL 포트가 다름
DBConnectionMgr.java가 수정되지 않음
수정 후 WAR 재배포를 하지 않음
```

확인

```bash
mysql -h 127.0.0.1 -P 3306 -u root -proot
```

또는

```bash
mysql -h 127.0.0.1 -P 3307 -u root -proot
```

---

## 26.2 Cannot create PoolableConnectionFactory

원인

```text
DB 접속 실패
MySQL 미실행
포트 불일치
계정/비밀번호 불일치
DB 이름 불일치
```

확인

```bash
sudo service mysql status

sudo ss -ltnp | grep 330
```

---

## 26.3 회원가입 후 Unknown column 'username'

원인

```text
schema.sql이 최신 코드와 맞지 않음
users 테이블에 username 컬럼이 없음
```

확인

```bash
mysql -u root -p sentistock -e "DESC users;"
```

필요 시 schema.sql을 다시 적용하거나 users 테이블 구조를 최신 코드에 맞게 수정합니다.

---

## 26.4 수정했는데 계속 예전 코드가 실행됨

원인

```text
mvn clean package 후 WAR를 Tomcat에 복사하지 않음
기존 webapps/sentistock 폴더가 남아 있음
Tomcat 캐시가 남아 있음
다른 Tomcat을 실행 중
```

해결

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh

rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock

rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war

rm -rf ~/apache-tomcat-10.1.55/work/Catalina

cp ~/sentistock/sentistock/target/sentistock.war ~/apache-tomcat-10.1.55/webapps/

~/apache-tomcat-10.1.55/bin/startup.sh
```

---

## 26.5 Python 서버 연결 실패

증상

```text
종목 상세 페이지에서 Python 서버 연결 실패 표시
```

확인

```bash
curl http://localhost:8001/
```

서버 실행

```bash
conda activate sentistock

cd ~/sentistock/sentistock/python_server

python main.py
```

---

## 26.6 AI 챗봇 서버 연결 실패

증상

```text
챗봇 서버에 연결할 수 없습니다.
대시보드 뉴스 분석이 표시되지 않음
```

확인

```bash
curl http://localhost:8002/health
```

서버 실행

```bash
cd ~/sentistock/sentistock/sentistock_chatbot

source .venv/bin/activate

uvicorn main:app --reload --port 8002
```

Ollama 확인

```bash
ollama run qwen2.5:7b
```

---

## 26.7 yfinance 데이터가 비어 있음

일부 환경에서는 yfinance가 한국 주식 데이터를 가져오지 못할 수 있습니다.

예시 오류

```text
No price data found
```

본 프로젝트에서는 네이버 금융 일별시세 크롤링 방식으로 주가 히스토리를 처리합니다.

---

# 27. 주의 사항

* `.env` 파일은 GitHub에 업로드하지 않습니다.
* Gmail 앱 비밀번호는 GitHub에 업로드하지 않습니다.
* 네이버 API 키는 GitHub에 업로드하지 않습니다.
* OpenAI API 키는 GitHub에 업로드하지 않습니다.
* AI 분석 결과는 투자 참고용이며 실제 투자 판단은 사용자가 추가 확인해야 합니다.
* 관리자 계정은 발표/테스트용이며 실제 서비스에서는 권한 테이블과 암호화 정책을 별도로 구성해야 합니다.

---

# 28. 향후 개선 사항

* 게시글 좋아요 기능
* 인기글 TOP5
* 게시글 신고 기능
* 회원 정지 기능
* WebSocket 기반 실시간 알림
* 관리자 통계 그래프
* 투자 포트폴리오 기능
* 종목별 상세 재무정보 표시
* 알림 설정 기능
* 모바일 반응형 개선
