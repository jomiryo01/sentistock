from typing import List, Tuple

from analyzer_service import calculate_investment_summary, extract_top_keywords
from ollama_client import generate_text
from schemas import NewsAnalysisResult, NewsItem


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
                "risk_level": analysis.risk_level,
                "keywords": analysis.keywords,
                "summary": analysis.summary,
                "reason": analysis.reason,
            }
        )

    summary = calculate_investment_summary(analyses)

    return f"""
너는 주식 뉴스 분석 챗봇이다.
반드시 한국어로 답하라.
과장하지 말고, 근거 중심으로 답하라.
투자 확정 표현이나 수익 보장 표현은 금지한다.
답변은 5문장 이내로 작성하라.

종목명: {stock_name}
사용자 질문: {question}

뉴스 분석 요약:
{compact_news}

종합 요약:
{summary}

답변 규칙:
1. 질문에 직접 답할 것
2. 뉴스 근거를 1~2개 포함할 것
3. 마지막에 '투자 판단은 추가 확인이 필요합니다.' 한 문장을 붙일 것
""".strip()


def answer_question(
    stock_name: str,
    question: str,
    news_list: List[NewsItem],
    analyses: List[NewsAnalysisResult],
) -> Tuple[str, List[str], str, float]:
    prompt = build_chat_prompt(stock_name, question, news_list, analyses)
    answer = generate_text(prompt)

    summary = calculate_investment_summary(analyses)
    keywords = extract_top_keywords(analyses, limit=5)

    return (
        answer,
        keywords,
        summary["label"],
        summary["investment_index"],
    )