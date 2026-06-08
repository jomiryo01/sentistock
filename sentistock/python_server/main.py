"""
Sentistock Python FastAPI 서버
- 한국 주식 현재가 조회 (yfinance)
- 네이버 금융 뉴스 크롤링
- OpenAI GPT로 감성 분석
"""


import json
import re
import requests
from bs4 import BeautifulSoup
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from dotenv import load_dotenv
from transformers import pipeline

# .env 파일 로드
load_dotenv()

app = FastAPI(title="Sentistock API", version="1.0.0")

sentiment_pipe = pipeline(
    "sentiment-analysis",
    model="WhitePeak/bert-base-cased-Korean-sentiment"
)

# CORS 설정 (Java 서버에서 호출 허용)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# OpenAI 클라이언트
# client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

def get_stock_name_from_naver(symbol: str) -> str | None:
    url = f"https://finance.naver.com/item/main.naver?code={symbol}"
    headers = {
        "User-Agent": "Mozilla/5.0"
    }

    try:
        resp = requests.get(url, headers=headers, timeout=10)
        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

        name_tag = soup.select_one("div.wrap_company h2 a")
        if name_tag:
            return name_tag.get_text(strip=True)

        name_tag = soup.select_one("div.wrap_company h2")
        if name_tag:
            return name_tag.get_text(strip=True)

    except Exception as e:
        print(f"[네이버 종목명 조회 오류] {symbol}: {e}")

    return None

def get_stock_price_from_naver(symbol: str) -> float:
    """
    네이버 금융에서 현재가 조회
    """
    url = f"https://finance.naver.com/item/main.naver?code={symbol}"
    headers = {
        "User-Agent": "Mozilla/5.0"
    }

    try:
        resp = requests.get(url, headers=headers, timeout=10)
        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

        price_tag = soup.select_one("p.no_today span.blind")
        if price_tag:
            price_text = price_tag.get_text(strip=True).replace(",", "")
            return float(price_text)

        price_tag = soup.select_one("div.today p.no_today span.blind")
        if price_tag:
            price_text = price_tag.get_text(strip=True).replace(",", "")
            return float(price_text)

    except Exception as e:
        print(f"[네이버 현재가 조회 오류] {symbol}: {e}")

    return 0.0

def get_market_index_from_naver(code: str) -> dict:
    url = f"https://finance.naver.com/sise/sise_index.naver?code={code}"
    headers = {"User-Agent": "Mozilla/5.0"}

    try:
        resp = requests.get(url, headers=headers, timeout=10)
        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

        value_tag = soup.select_one("#now_value")
        change_tag = soup.select_one("#change_value_and_rate")

        value = value_tag.get_text(strip=True) if value_tag else "조회 실패"
        raw_change = change_tag.get_text(" ", strip=True) if change_tag else "-"

        # 예: "262.56 -3.04% 상승" → 숫자/퍼센트만 추출
        nums = re.findall(r"[+-]?\d+(?:,\d{3})*(?:\.\d+)?%?", raw_change)

        change = "-"
        status = "same"

        if len(nums) >= 2:
            point = nums[0]
            rate = nums[1]

            if rate.startswith("-"):
                status = "down"
                change = f"{point} ({rate})"
            elif rate.startswith("+"):
                status = "up"
                change = f"{point} ({rate})"
            else:
                status = "same"
                change = f"{point} ({rate})"

        elif len(nums) == 1:
            change = nums[0]

        return {
            "code": code,
            "value": value,
            "change": change,
            "status": status
        }

    except Exception as e:
        print(f"[시장 지수 조회 오류] {code}: {e}")
        return {
            "code": code,
            "value": "조회 실패",
            "change": "-",
            "status": "same"
        }


# ============================================================
# 1. 한국 종목 정보 조회
# ============================================================
def get_korean_stock_info(symbol: str) -> dict | None:
    """
    KRX 한국 주식 정보 조회
    - 종목명: 네이버 금융에서 조회
    - 현재가: yfinance fast_info 실패 시 history로 보조 조회
    """
    symbol = symbol.strip().zfill(6)

    stock_name = get_stock_name_from_naver(symbol)

    if not stock_name:
        print(f"[종목명 조회 실패] {symbol}")
        return None

    current_price = get_stock_price_from_naver(symbol)
    suffix_used = ".KS"

    return {
        "symbol": symbol,
        "stock_name": stock_name,
        "current_price": current_price,
        "suffix": suffix_used
    }


# ============================================================
# 2. 네이버 금융 뉴스 크롤링
# ============================================================
def get_naver_news(symbol: str, count: int = 5) -> list[str]:
    """
    네이버 금융 종목 메인 페이지에서 뉴스 제목 수집
    """
    url = f"https://finance.naver.com/item/main.naver?code={symbol}"
    headers = {
        "User-Agent": "Mozilla/5.0"
    }

    try:
        resp = requests.get(url, headers=headers, timeout=10)
        resp.raise_for_status()

        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

        articles = []

        selectors = [
            "div.sub_section.news_section ul.news_list li a",
            "ul.news_list li a",
            "div.section ul li a"
        ]

        for selector in selectors:
            for a in soup.select(selector):
                title = a.get_text(strip=True)
                if title and title not in articles:
                    articles.append(title)
                    if len(articles) >= count:
                        break
            if len(articles) >= count:
                break

        print(f"[네이버 금융 메인 뉴스] {symbol}: {len(articles)}개 기사 수집")
        return articles

    except Exception as e:
        print(f"[네이버 금융 메인 뉴스 오류] {symbol}: {e}")
        return []

# ============================================================
# 3. HuggingFace 감성 분석
# ============================================================
def analyze_sentiment_with_gpt(articles: list[str], stock_name: str) -> tuple[float, str]:
    """
    HuggingFace 감성분석 모델로 뉴스 헤드라인 분석
    - Ollama/OpenAI 사용 안 함
    - 빠른 로컬 분류 방식
    """
    if not articles:
        return 0.0, "분석할 뉴스가 없습니다."

    scores = []
    labels = []

    for title in articles:
        try:
            result = sentiment_pipe(title)[0]
            label = result["label"].lower()
            confidence = float(result["score"])

            if "positive" in label or label in ["label_1", "pos"]:
                score = confidence
                labels.append("positive")
            elif "negative" in label or label in ["label_0", "neg"]:
                score = -confidence
                labels.append("negative")
            else:
                score = 0.0
                labels.append("neutral")

            scores.append(score)

        except Exception as e:
            print(f"[HF 감성분석 오류] {title}: {e}")

    if not scores:
        return 0.0, f"{stock_name} 관련 뉴스를 수집했지만 감성분석에 실패했습니다."

    avg_score = sum(scores) / len(scores)

    positive_count = labels.count("positive")
    negative_count = labels.count("negative")
    neutral_count = labels.count("neutral")

    if avg_score > 0.2:
        mood = "긍정적"
    elif avg_score < -0.2:
        mood = "부정적"
    else:
        mood = "중립적"

    summary = (
        f"{stock_name} 관련 최근 뉴스 {len(articles)}건을 분석한 결과, "
        f"전체 분위기는 {mood}입니다. "
        f"긍정 {positive_count}건, 부정 {negative_count}건, 중립 {neutral_count}건으로 분류되었습니다."
    )

    return round(avg_score, 4), summary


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

    # 2. 뉴스 크롤링
    articles = get_naver_news(symbol, count=5)

    # 3. 감성 분석
    score, summary = analyze_sentiment_with_gpt(articles, stock_info["stock_name"])
    print(f"[감성] score={score:.2f}, summary={summary[:30]}...")

    return {
        "symbol": symbol,
        "stock_name": stock_info["stock_name"],
        "current_price": stock_info["current_price"],
        "sentiment_score": round(score, 4),
        "summary": summary,
        "articles_analyzed": len(articles),
        "market": "KOSPI" if stock_info["suffix"] == ".KS" else "KOSDAQ"
    }

@app.get("/price")
def get_price(symbol: str):
    symbol = symbol.strip().zfill(6)
    stock_info = get_korean_stock_info(symbol)

    if not stock_info:
        raise HTTPException(status_code=404, detail="종목을 찾을 수 없습니다.")

    return {
        "symbol": symbol,
        "stock_name": stock_info["stock_name"],
        "current_price": stock_info["current_price"]
    }

@app.get("/market-index")
def market_index():
    return {
        "kospi": get_market_index_from_naver("KOSPI"),
        "kosdaq": get_market_index_from_naver("KOSDAQ")
    }

@app.get("/health")
def health_check():
    return {"status": "ok"}

if __name__ == "__main__":
    import uvicorn
    print("Server running at: http://localhost:8080/sentistock")
    uvicorn.run("main:app", host="0.0.0.0", port=8001, reload=True)


