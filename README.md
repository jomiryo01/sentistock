# SentiStock AI Server 실행 가이드

SentiStock AI Server는 주식 관련 뉴스를 가져와 감성분석을 수행하고, 사용자의 질문에 답변하는 챗봇 기능을 제공하는 FastAPI 기반 서버입니다.

본 서버는 두 가지 AI 모델을 분리해서 사용합니다.

* **Hugging Face 감성분석 모델**: 뉴스가 호재인지, 악재인지, 중립인지 판단
* **Ollama LLM 모델**: 시스템 사용법 및 분석 결과에 대한 챗봇 답변 생성

---

## 1. 프로젝트 구조

```text
python_server/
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

## 2. 실행 환경

권장 Python 버전은 다음과 같습니다.

```bash
Python 3.11 또는 Python 3.12
```

Python 3.14는 일부 라이브러리와 호환 문제가 발생할 수 있으므로 권장하지 않습니다.

---

## 3. 가상환경 생성 및 실행

프로젝트의 `python_server` 폴더로 이동합니다.

```bash
cd python_server
```

가상환경을 생성합니다.

```bash
python -m venv .venv
```

Windows에서 가상환경을 실행합니다.

```bash
.venv\Scripts\activate
```

Mac 또는 Linux에서는 다음 명령어를 사용합니다.

```bash
source .venv/bin/activate
```

---

## 4. 라이브러리 설치

필요한 패키지를 설치합니다.

```bash
pip install -r requirements.txt
```

`requirements.txt`에는 다음 라이브러리가 포함됩니다.

```txt
fastapi
uvicorn
requests
pydantic
python-dotenv
transformers
torch
```

---

## 5. Ollama 설치 및 모델 준비

챗봇 기능은 Ollama를 사용합니다.

Ollama를 설치한 뒤, 사용할 LLM 모델을 다운로드합니다.

```bash
ollama pull qwen2.5:7b
```

모델이 정상적으로 실행되는지 확인합니다.

```bash
ollama run qwen2.5:7b
```

채팅 화면이 정상적으로 뜨면 준비가 완료된 것입니다.

종료하려면 다음을 입력합니다.

```bash
/bye
```

---

## 6. 환경변수 설정

프로젝트 폴더에 `.env` 파일을 생성합니다.

```env
OLLAMA_URL=http://localhost:11434/api/generate
OLLAMA_MODEL=qwen2.5:7b

HF_SENTIMENT_MODEL=nlptown/bert-base-multilingual-uncased-sentiment

NAVER_CLIENT_ID=본인_네이버_Client_ID
NAVER_CLIENT_SECRET=본인_네이버_Client_Secret
```

`.env` 파일에는 실제 API 키가 들어가므로 GitHub에 업로드하지 않습니다.

`.gitignore`에 다음 내용이 포함되어 있어야 합니다.

```gitignore
.env
__pycache__/
*.pyc
.venv/
venv/
```

다른 팀원이 실행할 수 있도록 `.env.example` 파일은 GitHub에 올립니다.

```env
OLLAMA_URL=http://localhost:11434/api/generate
OLLAMA_MODEL=qwen2.5:7b

HF_SENTIMENT_MODEL=nlptown/bert-base-multilingual-uncased-sentiment

NAVER_CLIENT_ID=your_naver_client_id
NAVER_CLIENT_SECRET=your_naver_client_secret
```

팀원은 `.env.example`을 복사해서 `.env` 파일을 만들고, 본인의 API 키를 입력하면 됩니다.

---

## 7. 네이버 뉴스 API 키 발급

뉴스 데이터를 가져오기 위해 네이버 뉴스 검색 API를 사용합니다.

네이버 개발자센터에서 애플리케이션을 등록한 뒤 다음 값을 발급받아야 합니다.

* Client ID
* Client Secret

발급받은 값은 `.env` 파일에 입력합니다.

```env
NAVER_CLIENT_ID=발급받은_Client_ID
NAVER_CLIENT_SECRET=발급받은_Client_Secret
```

---

## 8. 서버 실행

FastAPI 서버를 실행합니다.

```bash
uvicorn main:app --reload
```

정상 실행되면 다음 주소에서 서버가 실행됩니다.

```text
http://127.0.0.1:8000
```

API 문서는 아래 주소에서 확인할 수 있습니다.

```text
http://127.0.0.1:8000/docs
```

---

## 9. 주요 API

### 1) 서버 상태 확인

```http
GET /health
```

서버 상태와 사용 중인 모델 정보를 확인합니다.

응답 예시:

```json
{
  "status": "ok",
  "ollama_url": "http://localhost:11434/api/generate",
  "ollama_model": "qwen2.5:7b",
  "hf_sentiment_model": "nlptown/bert-base-multilingual-uncased-sentiment"
}
```

---

### 2) 뉴스 1개 감성분석

```http
POST /analyze-news
```

요청 예시:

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

### 3) 여러 뉴스 감성분석

```http
POST /analyze-batch
```

요청 예시:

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

### 4) 대시보드 데이터 조회

```http
GET /dashboard/{stock_name}?display=5
```

예시:

```text
GET /dashboard/삼성전자?display=5
```

동작 과정은 다음과 같습니다.

```text
종목명 입력
→ 네이버 뉴스 API에서 관련 뉴스 검색
→ Hugging Face 감성분석 모델로 뉴스 분석
→ 투자 지수 계산
→ 대시보드용 JSON 반환
```

프론트엔드는 이 API의 결과를 받아 대시보드 화면에 표시하면 됩니다.

---

### 5) 챗봇 질문

```http
POST /chat
```

요청 예시:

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

## 10. 전체 작동 흐름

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

### 챗봇 흐름

```text
사용자가 질문 입력
→ FastAPI 서버의 /chat 호출
→ Ollama LLM에 질문 전달
→ 시스템 사용법 또는 분석 결과 의미 설명
→ 사용자에게 답변 반환
```

---

## 11. 모델 역할 분리

본 프로젝트는 감성분석과 챗봇 기능을 분리하여 설계했습니다.

```text
Hugging Face 감성분석 모델
→ 뉴스 호재 / 악재 / 중립 판단 담당

Ollama LLM 모델
→ 사용자 질문 응답 및 시스템 설명 담당
```

챗봇은 직접 뉴스 감성분석을 수행하지 않고, 시스템 구조나 이미 생성된 분석 결과를 설명하는 역할만 담당합니다.

---

## 12. 실행 시 주의 사항

* `.env` 파일은 GitHub에 업로드하지 않습니다.
* 네이버 뉴스 API를 사용하려면 각자 Client ID와 Client Secret을 발급받아야 합니다.
* Hugging Face 모델은 첫 실행 시 자동으로 다운로드되므로 시간이 걸릴 수 있습니다.
* Ollama가 설치되어 있고, 사용할 모델이 다운로드되어 있어야 합니다.
* Ollama가 정상적으로 실행되지 않으면 `/chat` API가 동작하지 않습니다.
* 네이버 뉴스 API는 기사 본문 전체가 아니라 제목과 요약 정보를 제공합니다.
* 대시보드 감성분석 결과는 투자 참고용이며, 실제 투자 판단은 추가 확인이 필요합니다.

```
```
