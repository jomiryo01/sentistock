from collections import Counter
from typing import Dict, List

from pydantic import ValidationError

from ollama_client import OllamaError, generate_with_schema
from schemas import NewsAnalysisResult, NewsItem


NEWS_ANALYSIS_SCHEMA = {
    "type": "object",
    "properties": {
        "sentiment": {
            "type": "string",
            "enum": ["positive", "neutral", "negative"]
        },
        "score": {
            "type": "number"
        },
        "confidence": {
            "type": "number"
        },
        "risk_level": {
            "type": "string",
            "enum": ["low", "medium", "high"]
        },
        "keywords": {
            "type": "array",
            "items": {"type": "string"}
        },
        "summary": {
            "type": "string"
        },
        "reason": {
            "type": "string"
        }
    },
    "required": [
        "sentiment",
        "score",
        "confidence",
        "risk_level",
        "keywords",
        "summary",
        "reason"
    ]
}


def build_news_prompt(news: NewsItem) -> str:
    stock_text = news.stock_name or "알 수 없는 종목"

    return f"""
너는 금융 뉴스 감성 분석 시스템이다.
반드시 JSON만 출력하라.
마크다운, 코드블록, 설명 문장은 절대 출력하지 마라.

분석 대상 종목: {stock_text}

판단 기준:
- positive: 실적 개선, 투자 확대, 수주 증가, 성장 기대, 기술 경쟁력 강화
- negative: 실적 악화, 규제, 소송, 수요 둔화, 불확실성, 비용 증가
- neutral: 영향이 제한적이거나 긍부정이 혼재

점수 기준:
- score: -1.0 ~ 1.0
- confidence: 0.0 ~ 1.0

기사 제목:
{news.title}

기사 본문:
{news.content}
""".strip()


def analyze_news(news: NewsItem) -> NewsAnalysisResult:
    prompt = build_news_prompt(news)
    raw = generate_with_schema(prompt, NEWS_ANALYSIS_SCHEMA)

    try:
        return NewsAnalysisResult(**raw)
    except ValidationError as exc:
        raise OllamaError(f"Structured response validation failed: {exc}") from exc


def calculate_investment_summary(results: List[NewsAnalysisResult]) -> Dict:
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
    keywords = []

    for result in results:
        keywords.extend(result.keywords)

    counter = Counter(k.strip() for k in keywords if k.strip())
    return [word for word, _ in counter.most_common(limit)]