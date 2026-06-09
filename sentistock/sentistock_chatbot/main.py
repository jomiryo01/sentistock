from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from chatbot_service import answer_system_question
from config import HF_SENTIMENT_MODEL, OLLAMA_MODEL, OLLAMA_URL
from ollama_client import OllamaError
from news_api_service import fetch_naver_news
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
    version="0.3.0",
    description="Hugging Face 감성분석 + Ollama 시스템 챗봇 기반 API",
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
    try:
        return analyze_news(news)

    except Exception as exc:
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

    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@app.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """
    사용자의 시스템 관련 질문에 답하는 챗봇.
    뉴스 감성분석은 수행하지 않는다.
    """
    try:
        answer = answer_system_question(
            question=request.question,
            context=request.context,
        )

        return ChatResponse(answer=answer)

    except OllamaError as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc

    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc
    

@app.get("/dashboard/{stock_name}")
async def dashboard(stock_name: str, display: int = 5):
    news_list = fetch_naver_news(stock_name, display)

    if not news_list:
        raise HTTPException(
            status_code=404,
            detail=f"{stock_name} 관련 뉴스를 찾을 수 없습니다."
        )

    items = []

    for news in news_list:
        title = news.get("title") or stock_name + " 관련 뉴스"
        content = news.get("content") or title or stock_name + " 관련 뉴스입니다."
        published_at = news.get("published_at") or ""

        items.append(
            NewsItem(
                title=title,
                content=content,
                published_at=published_at,
                stock_name=stock_name
            )
        )

    request = BatchAnalyzeRequest(
        stock_name=stock_name,
        news_list=items
    )

    result = await analyze_batch(request)

    result_dict = result.model_dump()

    for idx, news in enumerate(news_list):
        if idx < len(result_dict["results"]):
            result_dict["results"][idx]["url"] = news.get("url") or ""

    return result_dict