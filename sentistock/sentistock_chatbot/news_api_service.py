import re
from html import unescape
from typing import Dict, List

import requests

from config import NAVER_CLIENT_ID, NAVER_CLIENT_SECRET


NAVER_NEWS_URL = "https://openapi.naver.com/v1/search/news.json"


def clean_html(text: str) -> str:
    text = unescape(text)
    text = re.sub(r"<.*?>", "", text)
    return text.strip()


def fetch_naver_news(query: str, display: int = 5) -> List[Dict[str, str]]:
    if not NAVER_CLIENT_ID or not NAVER_CLIENT_SECRET:
        raise RuntimeError("NAVER_CLIENT_ID 또는 NAVER_CLIENT_SECRET이 설정되지 않았습니다.")

    headers = {
        "X-Naver-Client-Id": NAVER_CLIENT_ID,
        "X-Naver-Client-Secret": NAVER_CLIENT_SECRET,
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
    news_list = []

    for item in data.get("items", []):
        title = clean_html(item.get("title", ""))
        content = clean_html(item.get("description", ""))
        url = item.get("originallink") or item.get("link")
        published_at = item.get("pubDate")

        news_list.append(
            {
                "title": title,
                "content": content,
                "url": url,
                "source": "Naver News API",
                "published_at": published_at,
            }
        )

    return news_list