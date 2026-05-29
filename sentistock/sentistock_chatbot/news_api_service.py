import re
import json
from html import unescape
from typing import Dict, List
import urllib.request
from urllib.parse import quote, unquote

from config import NAVER_CLIENT_ID, NAVER_CLIENT_SECRET

NAVER_NEWS_URL = "https://openapi.naver.com/v1/search/news.json"

def clean_html(text: str) -> str:
    text = unescape(text)
    text = re.sub(r"<.*?>", "", text)
    return text.strip()

def fetch_naver_news(query: str, display: int = 5) -> List[Dict[str, str]]:
    if not NAVER_CLIENT_ID or not NAVER_CLIENT_SECRET:
        raise RuntimeError("NAVER_CLIENT_ID 또는 NAVER_CLIENT_SECRET이 설정되지 않았습니다.")

    # 만약 이미 인코딩된 글자(%...)가 들어왔다면 원본 한글로 되돌린 후,
    # 네이버 API 표준 스펙에 맞게 깔끔하게 다시 인코딩합니다.
    if "%" in query:
        pure_query = unquote(query)
    else:
        pure_query = query
        
    encoded_query = quote(pure_query)
    full_url = f"{NAVER_NEWS_URL}?query={encoded_query}&display={display}&sort=date"

    # urllib 요청 객체 생성 및 헤더 주입
    req = urllib.request.Request(full_url)
    req.add_header("X-Naver-Client-Id", NAVER_CLIENT_ID)
    req.add_header("X-Naver-Client-Secret", NAVER_CLIENT_SECRET)

    # requests 대신 urllib로 다이렉트 호출하여 latin-1 에러 원천 봉쇄
    with urllib.request.urlopen(req, timeout=15) as response:
        res_code = response.getcode()
        if res_code != 200:
            raise RuntimeError(f"네이버 API 호출 실패 (상태코드: {res_code})")
            
        response_body = response.read().decode('utf-8')
        data = json.loads(response_body)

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
