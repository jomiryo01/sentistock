<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>뉴스 상세 분석 — Sentistock</title>
    <style>
        body { margin:0; font-family: Arial, sans-serif; background:#F5F7FA; color:#111; }
        .container { width:min(1000px, calc(100% - 40px)); margin:60px auto; }
        .card { background:white; border-radius:18px; padding:24px; margin-bottom:18px; box-shadow:0 10px 40px rgba(15,23,42,0.06); }
        .title { font-size:2rem; font-weight:800; margin-bottom:12px; }
        .summary { color:#4B5563; line-height:1.8; margin-top:14px; }
        .article { padding:16px 0; border-bottom:1px solid #E5E7EB; }
        .article:last-child { border-bottom:none; }
        .article a { color:#111827; font-weight:700; text-decoration:none; }
        .article a:hover { color:#fd6f22; }
        .back { display:inline-block; margin-bottom:20px; color:#fd6f22; text-decoration:none; font-weight:700; }
    </style>
</head>
<body>
<div class="container">
    <a class="back" href="${pageContext.request.contextPath}/news">← 뉴스 목록으로</a>

    <div class="card">
        <div class="title" id="stockTitle">뉴스 상세 분석</div>
        <div id="summary" class="summary"></div>
    </div>

    <div class="card">
        <h2>수집된 뉴스 기사</h2>
        <div id="articles"></div>
    </div>
</div>

<script>
    const data = ${analysisJson};

    document.getElementById("stockTitle").innerText =
        data.stock_name + " (" + data.symbol + ") 뉴스 상세 분석";

    document.getElementById("summary").innerText = data.summary || "";

    const box = document.getElementById("articles");

    if (!data.articles || data.articles.length === 0) {
        box.innerHTML = "<p>수집된 뉴스가 없습니다.</p>";
    } else {
        data.articles.forEach(article => {
            const div = document.createElement("div");
            div.className = "article";

            const a = document.createElement("a");
            a.href = article.url;
            a.target = "_blank";
            a.rel = "noopener noreferrer";
            a.innerText = article.title;

            div.appendChild(a);
            box.appendChild(div);
        });
    }
</script>
</body>
</html>