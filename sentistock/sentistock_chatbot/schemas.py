from typing import List, Literal, Optional
from pydantic import BaseModel, Field


SentimentType = Literal["positive", "neutral", "negative"]
RiskType = Literal["low", "medium", "high"]


class NewsItem(BaseModel):
    title: str = Field(..., min_length=1)
    content: str = Field(..., min_length=1)
    published_at: Optional[str] = None
    stock_name: Optional[str] = None


class NewsAnalysisResult(BaseModel):
    sentiment: SentimentType
    score: float = Field(..., ge=-1.0, le=1.0)
    confidence: float = Field(..., ge=0.0, le=1.0)
    risk_level: RiskType
    keywords: List[str]
    summary: str
    reason: str


class AnalyzedNews(BaseModel):
    title: str
    published_at: Optional[str] = None
    stock_name: Optional[str] = None
    analysis: NewsAnalysisResult


class BatchAnalyzeRequest(BaseModel):
    stock_name: str
    news_list: List[NewsItem] = Field(..., min_length=1, max_length=20)


class BatchAnalyzeResponse(BaseModel):
    stock_name: str
    results: List[AnalyzedNews]
    investment_index: float
    avg_score: float
    positive_ratio: float
    negative_ratio: float
    risk_count: int
    label: Literal["positive", "neutral", "negative"]


class ChatRequest(BaseModel):
    stock_name: str
    question: str = Field(..., min_length=1)
    news_list: List[NewsItem] = Field(..., min_length=1, max_length=20)


class ChatResponse(BaseModel):
    stock_name: str
    answer: str
    evidence_keywords: List[str]
    overall_label: Literal["positive", "neutral", "negative"]
    investment_index: float


class HealthResponse(BaseModel):
    status: str
    ollama_url: str
    model: str

class FetchAnalyzeRequest(BaseModel):
    stock_name: str
    query: str
    display: int = Field(default=5, ge=1, le=20)


class FetchChatRequest(BaseModel):
    stock_name: str
    query: str
    question: str
    display: int = Field(default=5, ge=1, le=20)