from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from chatbot_service import answer_question
from config import HF_SENTIMENT_MODEL, OLLAMA_MODEL, OLLAMA_URL
from ollama_client import OllamaError
from schemas import (
    AnalyzedNews,
    BatchAnalyzeRequest,
    BatchAnalyzeResponse,
    ChatRequest,
    ChatResponse,
    HealthResponse,
    NewsAnalysisResult,
    NewsItem,
)
from sentiment_service import analyze_news, calculate_investment_summary


app = FastAPI(
    title="SentiStock AI API",
    version="0.2.0",
    description="Hugging Face 감성분석 + Ollama 챗봇 기반 주식 뉴스 분석 API",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(
        status="ok",
        ollama_url=OLLAMA_URL,
        ollama_model=OLLAMA_MODEL,
        hf_sentiment_model=HF_SENTIMENT_MODEL,
    )


@app.post("/analyze-news", response_model=NewsAnalysisResult)
async def analyze_single_news(news: NewsItem):
    """
    뉴스 1개를 Hugging Face 감성분석 모델로 분석한다.
    """
    try:
        return analyze_news(news)

    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@app.post("/analyze-batch", response_model=BatchAnalyzeResponse)
async def analyze_batch(request: BatchAnalyzeRequest):
    """
    여러 뉴스 기사를 분석하고 종합 투자 지수를 계산한다.
    """
    try:
        analyzed_items = []
        analysis_only = []

        for item in request.news_list:
            item.stock_name = request.stock_name

            result = analyze_news(item)
            analysis_only.append(result)

            analyzed_items.append(
                AnalyzedNews(
                    title=item.title,
                    published_at=item.published_at,
                    stock_name=request.stock_name,
                    analysis=result,
                )
            )

        summary = calculate_investment_summary(analysis_only)

        return BatchAnalyzeResponse(
            stock_name=request.stock_name,
            results=analyzed_items,
            investment_index=summary["investment_index"],
            avg_score=summary["avg_score"],
            positive_ratio=summary["positive_ratio"],
            negative_ratio=summary["negative_ratio"],
            risk_count=summary["risk_count"],
            label=summary["label"],
        )

    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@app.post("/chat", response_model=ChatResponse)
async def chat_with_stock_bot(request: ChatRequest):
    """
    뉴스 감성분석 결과를 바탕으로 Ollama 챗봇이 사용자 질문에 답한다.
    """
    try:
        analyses = []

        for item in request.news_list:
            item.stock_name = request.stock_name
            analyses.append(analyze_news(item))

        answer, keywords, label, investment_index = answer_question(
            stock_name=request.stock_name,
            question=request.question,
            news_list=request.news_list,
            analyses=analyses,
        )

        return ChatResponse(
            stock_name=request.stock_name,
            answer=answer,
            evidence_keywords=keywords,
            overall_label=label,
            investment_index=investment_index,
        )

    except OllamaError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc

    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc