from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from analyzer_service import analyze_news, calculate_investment_summary
from chatbot_service import answer_question
from ollama_client import OLLAMA_MODEL, OLLAMA_URL, OllamaError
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

from news_api_service import fetch_naver_news
from schemas import FetchAnalyzeRequest, FetchChatRequest


app = FastAPI(
    title="Stock AI API",
    version="0.1.0",
    description="FastAPI + Ollama 기반 뉴스 감성 분석 및 주식 챗봇 API",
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
        model=OLLAMA_MODEL,
    )


@app.post("/analyze-news", response_model=NewsAnalysisResult)
async def analyze_single_news(news: NewsItem):
    try:
        return analyze_news(news)
    except OllamaError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@app.post("/analyze-batch", response_model=BatchAnalyzeResponse)
async def analyze_batch(request: BatchAnalyzeRequest):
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

    except OllamaError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@app.post("/chat", response_model=ChatResponse)
async def chat_with_stock_bot(request: ChatRequest):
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
    
@app.post("/fetch-analyze", response_model=BatchAnalyzeResponse)
async def fetch_and_analyze(request: FetchAnalyzeRequest):
    try:
        news_list = fetch_naver_news(request.query, request.display)

        analyzed_items = []
        analysis_only = []

        for item in news_list:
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


@app.post("/fetch-chat", response_model=ChatResponse)
async def fetch_and_chat(request: FetchChatRequest):
    try:
        news_list = fetch_naver_news(request.query, request.display)

        analyses = []
        for item in news_list:
            item.stock_name = request.stock_name
            analyses.append(analyze_news(item))

        answer, keywords, label, investment_index = answer_question(
            stock_name=request.stock_name,
            question=request.question,
            news_list=news_list,
            analyses=analyses,
        )

        return ChatResponse(
            stock_name=request.stock_name,
            answer=answer,
            evidence_keywords=keywords,
            overall_label=label,
            investment_index=investment_index,
        )

    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc