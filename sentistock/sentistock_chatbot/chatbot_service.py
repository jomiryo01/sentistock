from typing import List, Tuple

from ollama_client import generate_text
from schemas import NewsAnalysisResult, NewsItem
from sentiment_service import calculate_investment_summary, extract_top_keywords


def build_chat_prompt(
    stock_name: str,
    question: str,
    news_list: List[NewsItem],
    analyses: List[NewsAnalysisResult],
) -> str:
    compact_news = []

    for news, analysis in zip(news_list, analyses):
        compact_news.append(
            {
                "title": news.title,
                "published_at": news.published_at,
                "sentiment": analysis.sentiment,
                "score": analysis.score,
                "confidence": analysis.confidence,
                "risk_level": analysis.risk_level,
                "keywords": analysis.keywords,
                "summary": analysis.summary,
                "reason": analysis.reason,
            }
        )

    summary = calculate_investment_summary(analyses)

    return f"""
너는 주식 뉴스 분석 챗봇이다.

중요 규칙:
- 너는 감성분석을 직접 다시 수행하지 않는다.
- 아래 제공된 감성분석 결과와 투자 지수만 근거로 답변한다.
- 제공된 데이터에 없는 최신 주가, 실시간 시세, 미래 수익률은 추측하지 않는다.
- 투자 확정 표현, 수익 보장 표현은 금지한다.
- 반드시 한국어로 답한다.
- 답변은 5문장 이내로 작성한다.

종목명:
{stock_name}

사용자 질문:
{question}

뉴스별 감성분석 결과:
{compact_news}

종합 투자 지수:
{summary}

답변 방식:
1. 질문에 직접 답한다.
2. 감성분석 결과에서 나온 근거를 1~2개 포함한다.
3. 마지막에 "투자 판단은 추가 확인이 필요합니다."라고 덧붙인다.
""".strip()


def answer_question(
    stock_name: str,
    question: str,
    news_list: List[NewsItem],
    analyses: List[NewsAnalysisResult],
) -> Tuple[str, List[str], str, float]:
    """
    감성분석 결과를 바탕으로 Ollama 챗봇 답변을 생성한다.
    """
    prompt = build_chat_prompt(
        stock_name=stock_name,
        question=question,
        news_list=news_list,
        analyses=analyses,
    )

    answer = generate_text(prompt)

    summary = calculate_investment_summary(analyses)
    keywords = extract_top_keywords(analyses)

    return (
        answer,
        keywords,
        summary["label"],
        summary["investment_index"],
    )