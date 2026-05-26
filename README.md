# SentiStock AI Server

SentiStock의 AI 서버는 주식 관련 뉴스를 가져와 감성분석을 수행하고, 사용자의 질문에 답변하는 챗봇 기능을 제공합니다.

본 서버는 FastAPI 기반으로 동작하며, 두 가지 AI 모델을 분리해서 사용합니다.

- Hugging Face 감성분석 모델: 뉴스가 호재인지, 악재인지, 중립인지 판단
- Ollama LLM 모델: 시스템 사용법 및 분석 결과에 대한 챗봇 답변 생성

---

## 1. 주요 기능

### 1) 뉴스 감성분석

외부 뉴스 API를 통해 주식 관련 뉴스를 가져온 뒤, Hugging Face 감성분석 모델을 사용하여 각 뉴스의 감성을 분석합니다.

분석 결과는 다음과 같은 형태로 제공됩니다.

- 감성 분류: positive / neutral / negative
- 감성 점수: -1.0 ~ 1.0
- 모델 확신도
- 리스크 수준: low / medium / high
- 주요 키워드
- 뉴스 요약
- 판단 근거

### 2) 감성 대시보드 데이터 생성

여러 뉴스의 감성분석 결과를 종합하여 대시보드에서 사용할 수 있는 데이터를 생성합니다.

제공되는 값은 다음과 같습니다.

- 투자 지수
- 평균 감성 점수
- 긍정 뉴스 비율
- 부정 뉴스 비율
- 리스크 뉴스 개수
- 전체 분위기 라벨

### 3) 챗봇 기능

챗봇은 뉴스 감성분석을 직접 수행하지 않습니다.

대신 사용자가 시스템 사용법이나 분석 결과의 의미를 질문하면, Ollama LLM을 통해 답변을 생성합니다.

예시 질문:

- 이 시스템은 어떻게 뉴스를 분석하나요?
- 투자 지수는 무슨 뜻인가요?
- positive와 negative는 어떤 기준으로 나뉘나요?
- 대시보드 결과를 쉽게 설명해주세요.

---

## 2. 프로젝트 구조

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

## 3. 실행환경
권장 Python 버전

```text
Python 3.11 또는 Python 3.12
```

## 4. 설치 방법
### 1) 가상환경 생성
```bash
python -m venv .venv
```

### 2) 가상환경 실행( Windows 기준 )
```bash
.venv\Scripts\activate
```

### 3) 라이브러리 설치
```bash
pip install -r requirements.txt
```

## 5. Ollama 모델 준비
본 프로젝트는 챗봇 기능을 위해 Ollama를 사용합니다.

먼저 Ollama를 설치한 뒤, 사용할 LLM 모델을 다운로드 합니다.
```bash
ollama pull qwen2.5:7b
```
모델 실행 확인:
```bash
ollama run qwen2.5:7b
```
정상적으로 채팅이 실행되면 준비 완료입니다.
---
## 6. 서버 실행 방법
FastAPI 서버 실행:
```bash
uvicorn main:app --reload
```
정상적으로 실행되면 다음과 같은 주소에서 서버가 동작합니다.
```bash
http://127.0.0.1:8000
```
API 문서 확인
```
http://127.0.0.1:8000/docs
```
## 7. 주요 API
### 1) 서버 상태 확인
```http
GET /health
```

서버와 사용중인 모델 정보를 확인합니다.
응답 예시:
```JSON
{
  "status": "ok",
  "ollama_url": "http://localhost:11434/api/generate",
  "ollama_model": "qwen2.5:7b",
  "hf_sentiment_model": "nlptown/bert-base-multilingual-uncased-sentiment"
}
```
### 2) 뉴스 1개 감성분석
```http
POST /analyze-news
```
요청 예시:
```
{
  "title": "삼성전자, 1분기 실적 시장 기대치 상회",
  "content": "삼성전자가 올해 1분기 실적에서 시장 예상치를 상회하는 영업이익을 기록했다.",
  "published_at": "2026-04-23",
  "stock_name": "삼성전자"
}
```


### 3) 여러 뉴스 감성분석
```http
POST /analyze-batch
```
요청 예시
```JSON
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

### 4) 대시보드 데이터 조회
```http
GET /dashboard/{stock_name}?display=5
```
예시:
```
GET /dashboard/삼성전자?display=5
```
동작과정:
```text
종목명 입력
-> 네이버 뉴스 API에서 관련 뉴스 검색
-> Hugging Face 감성분석 모델로 뉴스 분석
-> 투자 지수 계산
-> 대시보드용 JSON 반환
```

### 5) 챗봇 질문
```http
POST /chat
```
요청 예시:
```JSON
{
  "question": "투자 지수는 어떻게 계산돼?"
}
```
분석 결과를 함께 설명하게 하고 싶을 경우
```JSON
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
## 📋 변경 이력

### [2026-05-14] AI 모델 오류 수정
- 감성분석 및 챗봇 역할 분류
- 챗봇에 요청을 보내도 답변이 오지 않는 오류 수정
