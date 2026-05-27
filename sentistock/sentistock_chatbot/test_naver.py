from news_api_service import fetch_naver_news

news = fetch_naver_news("삼성전자 주가", display=3)

for item in news:
    print("제목:", item["title"])
    print("내용:", item["content"])
    print("URL:", item["url"])
    print("날짜:", item["published_at"])
    print("-" * 50)