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
