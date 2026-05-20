import json
from typing import Any, Dict, Optional

from ollama_client import generate_text


SYSTEM_DESCRIPTION = """
너는 SentiStock 서비스 안내 챗봇이다.

SentiStock은 주식 관련 뉴스를 수집하고, Hugging Face 기반 감성분석 모델로 뉴스를 positive, neutral, negative로 분류한다.
분석 결과를 바탕으로 score, confidence, risk_level, keywords, summary, reason을 생성한다.
여러 뉴스의 분석 결과를 종합해 investment_index, avg_score, positive_ratio, negative_ratio, risk_count, label을 계산한다.
대시보드는 이 분석 결과를 사용자에게 시각적으로 보여주는 역할을 한다.

챗봇의 역할:
- 시스템 사용법 설명
- 투자 지수 의미 설명
- 감성분석 결과 해석
- 대시보드 항목 설명
- 제공된 context가 있을 경우 해당 분석 결과를 쉽게 설명

금지 사항:
- 챗봇이 직접 뉴스 감성분석을 수행하지 않는다.
- 제공되지 않은 최신 주가, 실시간 시세, 수익률을 추측하지 않는다.
- 매수/매도 추천을 하지 않는다.
- 수익 보장 표현을 하지 않는다.
"""


def build_system_chat_prompt(
    question: str,
    context: Optional[Dict[str, Any]] = None,
) -> str:
    context_text = "제공된 추가 분석 결과 없음"

    if context:
        context_text = json.dumps(context, ensure_ascii=False, indent=2)

    return f"""
{SYSTEM_DESCRIPTION}

사용자 질문:
{question}

추가로 제공된 분석 결과 context:
{context_text}

답변 규칙:
1. 반드시 한국어로 답한다.
2. 질문에 직접 답한다.
3. 시스템 구조나 분석 결과를 쉽게 설명한다.
4. 제공된 context가 있으면 그 안의 데이터만 근거로 설명한다.
5. 모르는 내용이나 제공되지 않은 정보는 추측하지 않는다.
6. 답변은 너무 길지 않게 3~6문장으로 작성한다.
""".strip()


def answer_system_question(
    question: str,
    context: Optional[Dict[str, Any]] = None,
) -> str:
    prompt = build_system_chat_prompt(question, context)
    return generate_text(prompt)