import re
from collections import Counter
from functools import lru_cache
from typing import Dict, List

from transformers import pipeline

from config import HF_SENTIMENT_MODEL
from schemas import NewsAnalysisResult, NewsItem


@lru_cache(maxsize=1)
def get_sentiment_pipeline():
    """
    Hugging Face 감성분석 모델을 최초 1회만 로드한다.
    첫 실행 때 모델 다운로드 시간이 걸릴 수 있다.
    """
    return pipeline(
        task="sentiment-analysis",
        model=HF_SENTIMENT_MODEL,
        tokenizer=HF_SENTIMENT_MODEL,
    )


def truncate_text(text: str, max_chars: int = 500) -> str:
    """
    너무 긴 뉴스는 모델 입력 부담을 줄이기 위해 앞부분만 사용한다.
    """
    text = text.strip()
    return text[:max_chars]


def extract_keywords(text: str, limit: int = 5) -> List[str]:
    """
    간단한 키워드 추출.
    나중에 형태소 분석기나 키워드 모델로 교체 가능.
    """
    cleaned = re.sub(r"[^가-힣a-zA-Z0-9\s]", " ", text)
    words = cleaned.split()

    stopwords = {
        "그리고", "하지만", "그러나", "대한", "관련", "이번", "최근",
        "기자", "뉴스", "분석", "통해", "있다", "했다", "되는", "것으로",
        "한다", "했다", "밝혔다", "전망", "종목", "주식"
    }

    candidates = [
        word for word in words
        if len(word) >= 2 and word not in stopwords
    ]

    counter = Counter(candidates)
    return [word for word, _ in counter.most_common(limit)]


def convert_star_label(label: str, confidence: float) -> Dict:
    """
    nlptown 모델은 보통 '1 star' ~ '5 stars' 형태로 결과를 반환한다.

    1 star  -> 강한 부정
    2 stars -> 부정
    3 stars -> 중립
    4 stars -> 긍정
    5 stars -> 강한 긍정
    """
    label = label.lower()

    if "1" in label:
        return {
            "sentiment": "negative",
            "score": -0.8,
            "risk_level": "high",
        }

    if "2" in label:
        return {
            "sentiment": "negative",
            "score": -0.4,
            "risk_level": "medium",
        }

    if "3" in label:
        return {
            "sentiment": "neutral",
            "score": 0.0,
            "risk_level": "medium",
        }

    if "4" in label:
        return {
            "sentiment": "positive",
            "score": 0.4,
            "risk_level": "low",
        }

    if "5" in label:
        return {
            "sentiment": "positive",
            "score": 0.8,
            "risk_level": "low",
        }

    return {
        "sentiment": "neutral",
        "score": 0.0,
        "risk_level": "medium",
    }


def build_reason(sentiment: str, keywords: List[str], confidence: float) -> str:
    keyword_text = ", ".join(keywords) if keywords else "주요 키워드 없음"

    if sentiment == "positive":
        return (
            f"감성분석 모델이 해당 뉴스를 긍정으로 분류했습니다. "
            f"주요 키워드는 {keyword_text}이며, 모델 확신도는 {confidence:.2f}입니다."
        )

    if sentiment == "negative":
        return (
            f"감성분석 모델이 해당 뉴스를 부정으로 분류했습니다. "
            f"주요 키워드는 {keyword_text}이며, 모델 확신도는 {confidence:.2f}입니다."
        )

    return (
        f"감성분석 모델이 해당 뉴스를 중립으로 분류했습니다. "
        f"주요 키워드는 {keyword_text}이며, 모델 확신도는 {confidence:.2f}입니다."
    )


def analyze_news(news: NewsItem) -> NewsAnalysisResult:
    """
    뉴스 1개를 Hugging Face 감성분석 모델로 분석한다.
    """
    classifier = get_sentiment_pipeline()

    text = f"{news.title}. {news.content}"
    text = truncate_text(text)

    raw_result = classifier(text)[0]

    label = raw_result["label"]
    confidence = float(raw_result["score"])

    converted = convert_star_label(label, confidence)
    keywords = extract_keywords(text)

    summary = news.content[:120]
    if len(news.content) > 120:
        summary += "..."

    return NewsAnalysisResult(
        sentiment=converted["sentiment"],
        score=converted["score"],
        confidence=round(confidence, 3),
        risk_level=converted["risk_level"],
        keywords=keywords,
        summary=summary,
        reason=build_reason(
            sentiment=converted["sentiment"],
            keywords=keywords,
            confidence=confidence,
        ),
    )


def calculate_investment_summary(results: List[NewsAnalysisResult]) -> Dict:
    """
    여러 뉴스 감성분석 결과를 종합해서 투자 지수를 계산한다.
    """
    if not results:
        return {
            "investment_index": 0.0,
            "avg_score": 0.0,
            "positive_ratio": 0.0,
            "negative_ratio": 0.0,
            "risk_count": 0,
            "label": "neutral",
        }

    total = len(results)

    avg_score = sum(r.score for r in results) / total
    positive_ratio = sum(1 for r in results if r.sentiment == "positive") / total
    negative_ratio = sum(1 for r in results if r.sentiment == "negative") / total
    risk_count = sum(1 for r in results if r.risk_level in ("medium", "high"))

    investment_index = (
        avg_score * 50
        + positive_ratio * 30
        - negative_ratio * 30
        - risk_count * 5
    )

    if investment_index >= 20:
        label = "positive"
    elif investment_index <= -20:
        label = "negative"
    else:
        label = "neutral"

    return {
        "investment_index": round(investment_index, 2),
        "avg_score": round(avg_score, 3),
        "positive_ratio": round(positive_ratio, 3),
        "negative_ratio": round(negative_ratio, 3),
        "risk_count": risk_count,
        "label": label,
    }


def extract_top_keywords(results: List[NewsAnalysisResult], limit: int = 5) -> List[str]:
    """
    여러 분석 결과에서 많이 나온 키워드를 추출한다.
    """
    keywords = []

    for result in results:
        keywords.extend(result.keywords)

    counter = Counter(k.strip() for k in keywords if k.strip())
    return [word for word, _ in counter.most_common(limit)]