import os
import re
from html import unescape
from typing import List

import requests

from schemas import NewsItem


NAVER_NEWS_URL = "https://openapi.naver.com/v1/search/news.json"


def clean_html(text: str) -> str:
    text = unescape(text)
    text = re.sub(r"<.*?>", "", text)
    return text.strip()


def fetch_naver_news(query: str, display: int = 5) -> List[NewsItem]:
    client_id = os.getenv("NAVER_CLIENT_ID")
    client_secret = os.getenv("NAVER_CLIENT_SECRET")

    if not client_id or not client_secret:
        raise RuntimeError("NAVER_CLIENT_ID 또는 NAVER_CLIENT_SECRET 환경변수가 없습니다.")

    headers = {
        "X-Naver-Client-Id": client_id,
        "X-Naver-Client-Secret": client_secret,
    }

    params = {
        "query": query,
        "display": display,
        "sort": "date",
    }

    response = requests.get(
        NAVER_NEWS_URL,
        headers=headers,
        params=params,
        timeout=15,
    )
    response.raise_for_status()

    data = response.json()
    news_items = []

    for item in data.get("items", []):
        title = clean_html(item.get("title", ""))
        description = clean_html(item.get("description", ""))
        published_at = item.get("pubDate")

        news_items.append(
            NewsItem(
                title=title,
                content=description,
                published_at=published_at,
                stock_name=query,
            )
        )

    return news_items