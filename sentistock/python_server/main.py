"""
Sentistock Python FastAPI 서버
- 한국 주식 현재가 조회 (yfinance)
- 네이버 금융 뉴스 크롤링
- OpenAI GPT로 감성 분석
"""

import os
import json
import re
import requests
from bs4 import BeautifulSoup
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import yfinance as yf
from openai import OpenAI
from dotenv import load_dotenv

# .env 파일 로드
load_dotenv()

app = FastAPI(title="Sentistock API", version="1.0.0")

# CORS 설정 (Java 서버에서 호출 허용)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# OpenAI 클라이언트
# client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))


# ============================================================
# 1. 한국 종목 정보 조회
# ============================================================
def get_korean_stock_info(symbol: str) -> dict | None:
    """
    KOSPI(.KS), KOSDAQ(.KQ) 순서로 시도하여 종목 정보 반환
    """
    for suffix in [".KS", ".KQ"]:
        try:
            ticker = yf.Ticker(symbol + suffix)
            info = ticker.fast_info
            price = getattr(info, 'last_price', None)
            if price and price > 0:
                full_info = ticker.info
                name = (full_info.get("longName")
                        or full_info.get("shortName")
                        or symbol)
                return {
                    "symbol": symbol,
                    "stock_name": name,
                    "current_price": round(price, 2),
                    "suffix": suffix
                }
        except Exception as e:
            print(f"[yfinance] {symbol}{suffix} 오류: {e}")
            continue
    return None


# ============================================================
# 2. 네이버 금융 뉴스 크롤링
# ============================================================
def get_naver_news(symbol: str, count: int = 5) -> list[str]:
    """
    네이버 금융에서 특정 종목 뉴스 헤드라인 크롤링
    """
    url = (
        f"https://finance.naver.com/item/news_news.naver"
        f"?code={symbol}&page=1&sm=title_entity_id.basic&clusterId="
    )
    headers = {
        "User-Agent": (
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/120.0.0.0 Safari/537.36"
        )
    }
    try:
        resp = requests.get(url, headers=headers, timeout=10)
        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")
        articles = []
        rows = soup.select("table.type5 tbody tr")
        for row in rows:
            title_tag = row.select_one("td.title a")
            if title_tag:
                title = title_tag.get_text(strip=True)
                if title:
                    articles.append(title)
                    if len(articles) >= count:
                        break
        print(f"[뉴스 크롤링] {symbol}: {len(articles)}개 기사 수집")
        return articles
    except Exception as e:
        print(f"[뉴스 크롤링 오류] {symbol}: {e}")
        return []


# ============================================================
# 3. OpenAI 감성 분석
# ============================================================
def analyze_sentiment_with_gpt(articles: list[str], stock_name: str) -> tuple[float, str]:
    """
    GPT-3.5-turbo로 뉴스 헤드라인 감성 분석
    - OPENAI_API_KEY 없으면 자동으로 Mock 데이터 반환 (테스트용)
    - 키 추가 후 재시작하면 실제 AI 분석으로 자동 전환
    반환: (score: -1.0 ~ 1.0, summary: str)
    """
    if not articles:
        return 0.0, "분석할 뉴스가 없습니다."

    # API 키 없으면 Mock 데이터 반환
    if not os.getenv("OPENAI_API_KEY"):
        import random
        mock_score = round(random.uniform(-0.5, 0.8), 2)
        mock_summary = (
            f"[테스트 모드] {stock_name}에 대한 최근 뉴스 {len(articles)}건을 수집했습니다. "
            f"실제 AI 분석을 위해 .env 파일에 OPENAI_API_KEY를 설정해주세요."
        )
        print(f"[Mock 모드] API 키 없음 → Mock 데이터 반환 (score={mock_score})")
        return mock_score, mock_summary

    news_text = "\n".join([f"{i+1}. {a}" for i, a in enumerate(articles)])

    prompt = f"""다음은 '{stock_name}' 주식에 관한 최근 뉴스 헤드라인입니다:

{news_text}

위 뉴스들을 분석하여 다음을 JSON 형식으로만 응답하세요:
1. "score": -1.0(매우 부정) ~ 1.0(매우 긍정) 사이의 소수점 감성 점수
2. "summary": 전체 뉴스 분위기를 한국어 2~3문장으로 요약

반드시 아래 형식만 출력하세요:
{{"score": 0.65, "summary": "요약 내용"}}"""

    try:
        response = client.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=[{"role": "user", "content": prompt}],
            temperature=0.3,
            max_tokens=300
        )
        content = response.choices[0].message.content.strip()

        # JSON 파싱
        match = re.search(r'\{.*\}', content, re.DOTALL)
        if match:
            result = json.loads(match.group())
            score = float(result.get("score", 0.0))
            score = max(-1.0, min(1.0, score))  # -1 ~ 1 범위 클램핑
            summary = result.get("summary", "요약 없음")
            return score, summary
        else:
            print(f"[GPT] JSON 파싱 실패: {content}")
            return 0.0, "감성 분석 결과를 파싱할 수 없습니다."

    except Exception as e:
        print(f"[GPT 오류] {e}")
        return 0.0, f"AI 분석 중 오류가 발생했습니다: {str(e)}"


# ============================================================
# API 엔드포인트
# ============================================================
@app.get("/")
def root():
    return {"message": "Sentistock Python API 서버 실행 중", "version": "1.0.0"}


@app.get("/analyze")
def analyze_stock(symbol: str):
    """
    한국 주식 종목 분석 메인 엔드포인트
    GET /analyze?symbol=005930
    """
    symbol = symbol.strip().upper()
    print(f"\n[분석 시작] 종목: {symbol}")

    # 1. 주가 정보 조회
    stock_info = get_korean_stock_info(symbol)
    if not stock_info:
        raise HTTPException(
            status_code=404,
            detail=f"종목 코드 '{symbol}'을 찾을 수 없습니다. KOSPI/KOSDAQ 종목 코드를 확인해주세요."
        )

    print(f"[주가] {stock_info['stock_name']}: {stock_info['current_price']:,.0f}원")

    # 2. 주가 기록 조회 (최근 30일)
    history_data = []
    try:
        ticker = yf.Ticker(symbol + stock_info["suffix"])
        hist = ticker.history(period="1mo")
        # 날짜와 종가만 추출
        for date, row in hist.iterrows():
            history_data.append({
                "date": date.strftime("%m/%d"),
                "price": round(float(row["Close"]), 0)
            })
    except Exception as e:
        print(f"[주가 기록 오류] {e}")

    # 3. 뉴스 크롤링
    articles = get_naver_news(symbol, count=5)

    # 4. 감성 분석
    score, summary = analyze_sentiment_with_gpt(articles, stock_info["stock_name"])
    print(f"[감성] score={score:.2f}, summary={summary[:30]}...")

    return {
        "symbol": symbol,
        "stock_name": stock_info["stock_name"],
        "current_price": stock_info["current_price"],
        "sentiment_score": round(score, 4),
        "summary": summary,
        "articles_analyzed": len(articles),
        "market": "KOSPI" if stock_info["suffix"] == ".KS" else "KOSDAQ",
        "history": history_data
    }


@app.get("/health")
def health_check():
    return {"status": "ok"}

if __name__ == "__main__":
    import uvicorn
    print("Server running at: http://localhost:8080/sentistock")
    uvicorn.run("main:app", host="0.0.0.0", port=8001, reload=True)
