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
import pandas as pd
import yfinance as yf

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

def clean_number(text: str) -> float:
    if not text:
        return 0.0
    text = text.replace(",", "").strip()
    text = re.sub(r"[^0-9.\-]", "", text)
    try:
        return float(text)
    except:
        return 0.0


def search_stock_code_by_name(keyword: str) -> dict | None:
    """
    종목명 또는 종목코드 입력 시 6자리 종목코드로 변환
    예: 삼성전자 -> 005930
    예: 005930 -> 005930
    """
    keyword = keyword.strip()

    if re.fullmatch(r"\d{6}", keyword):
        name = get_stock_name_from_naver(keyword)
        if name:
            return {
                "symbol": keyword,
                "stock_name": name
            }
        return None

    url = "https://ac.finance.naver.com/ac"
    params = {
        "q": keyword,
        "q_enc": "UTF-8",
        "st": "111",
        "r_lt": "111"
    }
    headers = {
        "User-Agent": "Mozilla/5.0",
        "Referer": "https://finance.naver.com/"
    }

    try:
        resp = requests.get(url, params=params, headers=headers, timeout=5)
        data = resp.json()

        items = data.get("items", [])
        if not items:
            return None

        first = items[0][0]
        symbol = first.get("code")
        name = first.get("name")

        if symbol and name:
            return {
                "symbol": symbol,
                "stock_name": name
            }

    except Exception as e:
        print(f"[종목 검색 오류] {keyword}: {e}")

    return None


def get_naver_stock_price(symbol: str) -> dict | None:
    """
    네이버 금융에서 현재가 직접 조회
    """
    symbol = symbol.strip().zfill(6)

    url = f"https://finance.naver.com/item/main.naver?code={symbol}&t={int(pd.Timestamp.now().timestamp())}"
    headers = {
        "User-Agent": "Mozilla/5.0",
        "Referer": "https://finance.naver.com/",
        "Cache-Control": "no-cache",
        "Pragma": "no-cache"
    }

    try:
        resp = requests.get(url, headers=headers, timeout=5)
        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

        name = get_stock_name_from_naver(symbol)
        price_tag = soup.select_one("p.no_today span.blind")

        if not name or not price_tag:
            return None

        current_price = clean_number(price_tag.get_text(strip=True))

        return {
            "symbol": symbol,
            "stock_name": name,
            "current_price": current_price,
            "market": "KOSPI/KOSDAQ"
        }

    except Exception as e:
        print(f"[네이버 현재가 조회 오류] {symbol}: {e}")
        return None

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
    한국 주식 현재가 조회
    기존 yfinance 대신 네이버 금융 기준으로 조회
    """
    result = search_stock_code_by_name(symbol)

    if not result:
        print(f"[종목 검색 실패] {symbol}")
        return None

    price_info = get_naver_stock_price(result["symbol"])

    if not price_info:
        print(f"[현재가 조회 실패] {result['symbol']}")
        return None

    return {
        "symbol": price_info["symbol"],
        "stock_name": price_info["stock_name"],
        "current_price": price_info["current_price"],
        "suffix": ".KS",
        "market": price_info.get("market", "KOSPI/KOSDAQ")
    }

def get_price_history(symbol: str, pages: int = 26):
    """
    네이버 금융 일별시세에서 최근 주가 추이 가져오기
    pages=6이면 대략 60거래일 정도
    """
    history = []
    symbol = symbol.strip().zfill(6)

    headers = {
        "User-Agent": "Mozilla/5.0",
        "Referer": "https://finance.naver.com/"
    }

    for page in range(1, pages + 1):
        url = f"https://finance.naver.com/item/sise_day.naver?code={symbol}&page={page}"

        try:
            resp = requests.get(url, headers=headers, timeout=10)
            soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

            rows = soup.select("table.type2 tr")

            for row in rows:
                cols = row.select("td")
                if len(cols) < 7:
                    continue

                date = cols[0].get_text(strip=True)
                close = cols[1].get_text(strip=True).replace(",", "")

                if not date or not close or not close.isdigit():
                    continue

                history.append({
                    "date": date.replace(".", "-"),
                    "price": float(close)
                })

        except Exception as e:
            print(f"[네이버 일별시세 오류] {symbol} page={page}: {e}")

    history.reverse()
    return history

# ============================================================
# 2. 네이버 금융 뉴스 크롤링
# ============================================================
def get_naver_news(symbol: str, count: int = 5) -> list[dict]:
    url = f"https://finance.naver.com/item/main.naver?code={symbol}"
    headers = {"User-Agent": "Mozilla/5.0"}

    try:
        resp = requests.get(url, headers=headers, timeout=10)
        resp.raise_for_status()

        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")
        articles = []
        seen = set()

        for a in soup.select("div.sub_section.news_section ul.news_list li a, ul.news_list li a, div.section ul li a"):
            title = a.get_text(strip=True)
            href = a.get("href")

            if not title or title in seen:
                continue

            if href:
                if href.startswith("/"):
                    href = "https://finance.naver.com" + href

                articles.append({
                    "title": title,
                    "url": href
                })
                seen.add(title)

            if len(articles) >= count:
                break

        print(f"[네이버 금융 뉴스] {symbol}: {len(articles)}개 수집")
        return articles

    except Exception as e:
        print(f"[네이버 금융 뉴스 오류] {symbol}: {e}")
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

    for article in articles:
        title = article["title"] if isinstance(article, dict) else str(article)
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


def get_naver_index(code: str) -> dict:
    url = f"https://finance.naver.com/sise/sise_index.naver?code={code}"
    headers = {"User-Agent": "Mozilla/5.0"}

    try:
        resp = requests.get(url, headers=headers, timeout=10)
        soup = BeautifulSoup(resp.content, "html.parser", from_encoding="euc-kr")

        value_tag = soup.select_one("#now_value")
        change_tag = soup.select_one("#change_value_and_rate")

        value = value_tag.get_text(strip=True) if value_tag else "조회 실패"
        raw_change = change_tag.get_text(" ", strip=True) if change_tag else ""

        nums = re.findall(r"[+-]?\d+(?:,\d{3})*(?:\.\d+)?%?", raw_change)

        change = "전일 대비 -"
        status = "same"

        if len(nums) >= 2:
            point = nums[0]
            rate = nums[1]

            change = f"전일 대비 {point} ({rate})"

            if "상승" in raw_change:
                status = "up"
            elif "하락" in raw_change:
                status = "down"
            else:
                status = "same"

        return {
            "code": code,
            "value": value,
            "change": change,
            "status": status
        }

    except Exception as e:
        print(f"[지수 조회 오류] {code}: {e}")
        return {
            "code": code,
            "value": "조회 실패",
            "change": "전일 대비 -",
            "status": "same"
        }

_stock_list_cache = None

def load_krx_stock_list():
    global _stock_list_cache

    if _stock_list_cache is not None:
        return _stock_list_cache

    url = "https://kind.krx.co.kr/corpgeneral/corpList.do?method=download&searchType=13"

    try:
        df = pd.read_html(url, encoding="euc-kr")[0]

        df["종목코드"] = df["종목코드"].astype(str).str.zfill(6)

        _stock_list_cache = df[["회사명", "종목코드"]].rename(
            columns={
                "회사명": "name",
                "종목코드": "symbol"
            }
        )

        print(f"[KRX 종목 리스트 로드 완료] {_stock_list_cache.shape[0]}개")
        return _stock_list_cache

    except Exception as e:
        print(f"[KRX 종목 리스트 로드 실패] {e}")
        return None


def search_stock_code_by_name(keyword: str) -> dict | None:
    keyword = keyword.strip()

    if re.fullmatch(r"\d{6}", keyword):
        name = get_stock_name_from_naver(keyword)
        if name:
            return {
                "symbol": keyword,
                "stock_name": name
            }
        return None

    df = load_krx_stock_list()

    if df is None or df.empty:
        return None

    exact = df[df["name"] == keyword]

    if not exact.empty:
        row = exact.iloc[0]
        return {
            "symbol": row["symbol"],
            "stock_name": row["name"]
        }

    contains = df[df["name"].str.contains(keyword, case=False, na=False)]

    if not contains.empty:
        row = contains.iloc[0]
        return {
            "symbol": row["symbol"],
            "stock_name": row["name"]
        }

    return None

# ============================================================
# API 엔드포인트
# ============================================================
@app.get("/")
def root():
    return {"message": "Sentistock Python API 서버 실행 중", "version": "1.0.0"}

@app.get("/suggest")
def suggest_stocks(keyword: str, limit: int = 8):
    keyword = keyword.strip()

    if not keyword:
        return {"items": []}

    df = load_krx_stock_list()

    if df is None or df.empty:
        return {"items": []}

    matched = df[
        df["name"].str.contains(keyword, case=False, na=False) |
        df["symbol"].str.contains(keyword, case=False, na=False)
    ].head(limit)

    items = []

    for _, row in matched.iterrows():
        items.append({
            "name": row["name"],
            "symbol": row["symbol"],
            "label": f"{row['name']} ({row['symbol']})"
        })

    return {"items": items}


@app.get("/price")
def get_price(symbol: str):
    """
    GET /price?symbol=005930
    GET /price?symbol=삼성전자
    """
    stock_info = get_korean_stock_info(symbol)

    if not stock_info:
        raise HTTPException(
            status_code=404,
            detail=f"종목 '{symbol}'을 찾을 수 없습니다."
        )

    return {
        "symbol": stock_info["symbol"],
        "stock_name": stock_info["stock_name"],
        "current_price": stock_info["current_price"],
        "market": stock_info.get("market", "KOSPI/KOSDAQ")
    }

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
    resolved_symbol = stock_info["symbol"]
    articles = get_naver_news(resolved_symbol, count=5)
    history = get_price_history(resolved_symbol)


    # 3. 감성 분석
    score, summary = analyze_sentiment_with_gpt(articles, stock_info["stock_name"])
    print(f"[감성] score={score:.2f}, summary={summary[:30]}...")

    return {
        "symbol": resolved_symbol,
        "stock_name": stock_info["stock_name"],
        "current_price": stock_info["current_price"],
        "sentiment_score": round(score, 4),
        "summary": summary,
        "articles_analyzed": len(articles),
        "market": stock_info.get("market", "KOSPI/KOSDAQ"),
        "history": history,
        "articles": articles,
    }

@app.get("/market-index")
def market_index():
    return {
        "kospi": get_naver_index("KOSPI"),
        "kosdaq": get_naver_index("KOSDAQ")
    }

@app.get("/health")
def health_check():
    return {"status": "ok"}

if __name__ == "__main__":
    import uvicorn
    print("Server running at: http://localhost:8080/sentistock")
    uvicorn.run("main:app", host="0.0.0.0", port=8001, reload=True)


