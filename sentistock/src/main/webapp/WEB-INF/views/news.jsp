<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>뉴스 — Sentistock</title>
    <style>
        body { margin: 0; font-family: 'Inter', sans-serif; background: #F5F7FA; color: #111; }
        .container { width: min(1100px, calc(100% - 40px)); margin: 60px auto; }
        .page-title { font-size: 2rem; font-weight: 800; margin-bottom: 16px; }
        .page-subtitle { margin-bottom: 32px; color: #6B7280; line-height: 1.6; }
        .alert { padding: 16px 18px; border-radius: 14px; margin-bottom: 24px; background: #FEF3C7; color: #92400E; border: 1px solid #FCD34D; }
        .news-grid { display: grid; gap: 18px; }
        .news-card { background: white; border-radius: 18px; padding: 24px; box-shadow: 0 10px 40px rgba(15,23,42,0.06); }
        .news-meta { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; margin-bottom: 14px; }
        .symbol { font-size: 1rem; font-weight: 700; letter-spacing: 0.06em; color: #111827; }
        .badge { padding: 6px 12px; border-radius: 999px; font-size: 0.85rem; font-weight: 700; }
        .badge.positive { background: #DCFCE7; color: #166534; }
        .badge.neutral { background: #E5E7EB; color: #374151; }
        .badge.negative { background: #FEE2E2; color: #991B1B; }
        .score { font-weight: 700; color: #111827; }
        .summary { margin-bottom: 18px; line-height: 1.8; color: #4B5563; }
        .card-footer { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 10px; font-size: 0.9rem; color: #6B7280; }
        .card-footer a { color: #fd6f22; text-decoration: none; font-weight: 700; }
        .empty-state { padding: 40px 24px; background: white; text-align: center; border-radius: 18px; color: #6B7280; }
    </style>
</head>
<body>
<div class="container">
    <div class="page-title">뉴스</div>
    <div class="page-subtitle">최근 저장된 뉴스 감성 분석 결과를 확인하고, 각 종목의 최신 분석 페이지로 이동할 수 있습니다.</div>

    <c:if test="${not empty errorMsg}">
        <div class="alert">${errorMsg}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty newsList}">
            <div class="empty-state">현재 뉴스 감성 분석 결과가 없습니다. 관심 종목을 검색해 분석을 생성해보세요.</div>
        </c:when>
        <c:otherwise>
            <div class="news-grid">
                <c:forEach var="item" items="${newsList}">
                    <div class="news-card">
                        <div class="news-meta">
                            <div class="symbol">${item.symbol}</div>
                            <div class="badge ${item.sentimentColor}">${item.sentimentLabel}</div>
                            <div class="score">${item.scorePercent > 0 ? '+' : ''}${item.scorePercent}%</div>
                        </div>
                        <div class="summary">${item.summary}</div>
                        <div class="card-footer">
                            <div>마지막 분석: <fmt:formatDate value="${item.createdAt}" pattern="yyyy.MM.dd HH:mm"/></div>
                            <a href="${pageContext.request.contextPath}/search?symbol=${item.symbol}">상세 분석 보기 →</a>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
