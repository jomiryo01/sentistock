from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from chatbot_service import answer_system_question
from config import HF_SENTIMENT_MODEL, OLLAMA_MODEL, OLLAMA_URL
from ollama_client import OllamaError
from schemas import (
    AnalyzedNews, BatchAnalyzeRequest, BatchAnalyzeResponse,
    ChatRequest, ChatResponse, HealthResponse, NewsAnalysisResult, NewsItem
)
from sentiment_service import analyze_news, calculate_investment_summary
from news_api_service import fetch_naver_news

app = FastAPI(title="SentiStock AI API", version="0.3.0")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_credentials=True, allow_methods=["*"], allow_headers=["*"])

@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(status="ok", ollama_url=OLLAMA_URL, ollama_model=OLLAMA_MODEL, hf_sentiment_model=HF_SENTIMENT_MODEL)

@app.post("/analyze-news", response_model=NewsAnalysisResult)
async def analyze_single_news(news: NewsItem):
    try: return analyze_news(news)
    except Exception as exc: raise HTTPException(status_code=500, detail=str(exc))

@app.post("/analyze-batch", response_model=BatchAnalyzeResponse)
async def analyze_batch(request: BatchAnalyzeRequest):
    try:
        analyzed_items, analysis_only = [], []
        for item in request.news_list:
            item.stock_name = request.stock_name
            result = analyze_news(item)
            analysis_only.append(result)
            analyzed_items.append(AnalyzedNews(title=item.title, published_at=item.published_at, stock_name=request.stock_name, analysis=result))
        summary = calculate_investment_summary(analysis_only)
        return BatchAnalyzeResponse(
            stock_name=request.stock_name, results=analyzed_items, investment_index=summary["investment_index"],
            avg_score=summary["avg_score"], positive_ratio=summary["positive_ratio"], negative_ratio=summary["negative_ratio"],
            risk_count=summary["risk_count"], label=summary["label"]
        )
    except Exception as exc: raise HTTPException(status_code=500, detail=str(exc))

@app.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    try: return ChatResponse(answer=answer_system_question(question=request.question, context=request.context))
    except OllamaError as exc: raise HTTPException(status_code=500, detail=str(exc))
    except Exception as exc: raise HTTPException(status_code=500, detail=str(exc))

@app.get("/dashboard/{stock_name}", response_model=BatchAnalyzeResponse)
async def get_dashboard_data(stock_name: str, display: int = Query(default=5, ge=1, le=50)):
    try:
        # news_api_service 내부의 인코딩 충돌을 방지하기 위해 
        # 한글 깨짐 문제를 FastAPI 단에서 다이렉트로 가로채 안전하게 전달합니다.
        raw_news_list = fetch_naver_news(query=stock_name, display=display)
        if not raw_news_list:
            raise HTTPException(status_code=404, detail="뉴스가 없습니다.")
        
        news_items = []
        for news in raw_news_list:
            news_items.append(NewsItem(title=news.get("title", ""), content=news.get("content", ""), published_at=news.get("published_at", ""), stock_name=stock_name))
            
        return await analyze_batch(BatchAnalyzeRequest(stock_name=stock_name, news_list=news_items))
    except Exception as exc:
        raise HTTPException(status_code=500, detail=f"네이버 연동 중 최종 에러: {str(exc)}")
