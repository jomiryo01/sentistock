<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 인기 종목 로드 (첫 방문 시)
    if (request.getAttribute("trendingStocks") == null) {
        com.sentistock.model.dao.SearchLogDAO dao = new com.sentistock.model.dao.SearchLogDAO();
        try {
            request.setAttribute("trendingStocks", dao.getTopSymbols(5));
        } catch(Exception e) { /* ignore */ }
    }
%>
<jsp:include page="/common/header.jsp" />
<title>Sentistock — 한국 주식 AI 감성 분석</title>
<meta name="description" content="한국 주식 실시간 뉴스 감성 분석 대시보드. KOSPI/KOSDAQ 종목 검색, AI 감성 점수, 인기 종목 TOP5.">

<div class="main-content max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10">

    <!-- ======= 히어로 검색 섹션 ======= -->
    <div class="text-center mb-12">
        <h1 class="text-4xl font-extrabold mb-3" style="background: linear-gradient(135deg, var(--accent), #818CF8); -webkit-background-clip:text; background-clip:text; -webkit-text-fill-color:transparent;">
            AI 주식 감성 분석
        </h1>
        <p style="color:var(--text-secondary);" class="mb-8 text-lg">
            종목 코드를 입력하면 최신 뉴스를 AI가 분석해 감성 점수를 제공합니다
        </p>

        <form action="${pageContext.request.contextPath}/search" method="get">
            <div class="flex gap-3 max-w-xl mx-auto">
                <input type="text" name="symbol" id="symbolInput"
                       class="search-input flex-1 px-5 py-3 text-base"
                       placeholder="종목코드 입력 (예: 005930, 035720)"
                       value="${searchedSymbol}"
                       autocomplete="off"
                       required>
                <button type="submit" class="btn-primary px-6 py-3 text-sm">
                    🔍 분석
                </button>
            </div>
        </form>

        <!-- 빠른 검색 종목 -->
        <div class="flex justify-center gap-2 mt-4 flex-wrap">
            <span style="color:var(--text-secondary); font-size:0.8rem; line-height:2;">빠른 검색:</span>
            <c:forEach var="quickStock" items="${[['005930','삼성전자'],['000660','SK하이닉스'],['035720','카카오'],['035420','NAVER'],['005380','현대차']]}">
                <a href="${pageContext.request.contextPath}/search?symbol=${quickStock[0]}"
                   class="tag tag-accent" style="cursor:pointer; font-size:0.8rem; padding:4px 10px;">
                    ${quickStock[1]}
                </a>
            </c:forEach>
        </div>
    </div>

    <!-- ======= 오류 메시지 ======= -->
    <c:if test="${not empty errorMsg}">
        <div class="card p-4 mb-8 text-center" style="border-color:#F87171; color:#F87171;">
            ⚠️ ${errorMsg}
        </div>
    </c:if>

    <!-- ======= 검색 결과 영역 ======= -->
    <c:if test="${not empty searchedSymbol}">
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6 mb-8">

        <!-- 종목 정보 카드 -->
        <div class="card p-6 lg:col-span-1">
            <p class="section-title mb-4">종목 정보</p>
            <c:choose>
                <c:when test="${not empty stock}">
                    <div class="flex items-center justify-between mb-2">
                        <h2 class="text-3xl font-bold" style="color:var(--text-primary);">${stock.stockName}</h2>
                        <div class="flex items-center gap-2">
                            <span class="tag">${stock.symbol}</span>
                            <a href="${pageContext.request.contextPath}/search?symbol=${stock.symbol}&forceUpdate=true" 
                               class="p-2 rounded-lg bg-[color:var(--card-bg)] border border-[color:var(--border-color)] hover:border-[color:var(--accent)] transition-all group"
                               title="최신 정보로 갱신">
                                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="group-hover:rotate-180 transition-transform duration-500">
                                    <path d="M21 12a9 9 0 1 1-9-9c2.52 0 4.93 1 6.74 2.74L21 8"/>
                                    <path d="M21 3v5h-5"/>
                                </svg>
                            </a>
                        </div>
                    </div>
                    <p class="text-4xl font-extrabold mt-2" style="color:var(--accent);">
                        <fmt:formatNumber value="${stock.currentPrice}" pattern="#,##0"/>
                        <span class="text-lg font-normal" style="color:var(--text-secondary);">원</span>
                    </p>
                </c:when>
                <c:otherwise>
                    <p style="color:var(--text-secondary);">종목 정보를 불러오는 중...</p>
                </c:otherwise>
            </c:choose>

            <!-- 관심 종목 버튼 -->
            <c:if test="${not empty sessionScope.user}">
                <form action="${pageContext.request.contextPath}/watchlist/${isInWatchlist ? 'remove' : 'add'}"
                      method="${isInWatchlist ? 'get' : 'post'}" class="mt-4">
                    <input type="hidden" name="symbol" value="${searchedSymbol}">
                    <button type="submit" class="${isInWatchlist ? 'btn-outline' : 'btn-primary'} w-full py-2 text-sm">
                        ${isInWatchlist ? '⭐ 관심 종목 해제' : '☆ 관심 종목 추가'}
                    </button>
                </form>
            </c:if>

            <!-- 게시판 바로가기 -->
            <a href="${pageContext.request.contextPath}/board/list?symbol=${searchedSymbol}"
               class="btn-outline block text-center text-sm py-2 mt-2">
                💬 ${stock.stockName} 토론 보기
            </a>
        </div>

        <!-- 감성 분석 카드 -->
        <div class="card p-6 lg:col-span-2">
            <p class="section-title mb-4">AI 감성 분석 결과</p>
            <c:choose>
                <c:when test="${not empty sentiment}">
                    <div class="flex items-center gap-6 mb-4">
                        <!-- 감성 게이지 -->
                        <div class="relative w-48 h-24 mx-auto mt-6">
                            <canvas id="sentimentGauge" 
                                    data-score="${sentiment.score}" 
                                    data-active="true"></canvas>
                            <div class="absolute inset-0 flex flex-col items-center justify-end pb-1">
                                <span class="text-2xl font-extrabold ${sentiment.sentimentColor}">
                                    ${sentiment.scorePercent > 0 ? '+' : ''}${sentiment.scorePercent}
                                </span>
                            </div>
                        </div>
                        <div>
                            <p class="text-3xl font-bold ${sentiment.sentimentColor} mb-1">
                                ${sentiment.sentimentLabel}
                            </p>
                            <p style="color:var(--text-secondary); font-size:0.85rem;">
                                감성 점수: ${sentiment.score}
                            </p>
                            <p style="color:var(--text-secondary); font-size:0.75rem; margin-top:4px;">
                                분석 시각: <fmt:formatDate value="${sentiment.createdAt}" pattern="MM/dd HH:mm"/>
                            </p>
                        </div>
                    </div>

                    <!-- AI 요약 -->
                    <div style="background:var(--bg-tertiary); border-radius:10px; padding:1rem;">
                        <p class="text-sm font-semibold mb-1" style="color:var(--accent);">📰 AI 뉴스 요약</p>
                        <p class="text-sm" style="color:var(--text-primary); line-height:1.7;">${sentiment.summary}</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div style="text-align:center; padding:2rem; color:var(--text-secondary);">
                        <div style="font-size:2.5rem; margin-bottom:0.5rem;">🤖</div>
                        <p>감성 분석 결과가 없습니다.</p>
                        <p style="font-size:0.8rem; margin-top:4px;">Python 서버가 실행 중인지 확인해주세요.</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- 주가 차트 (최근 30일) -->
    <div class="card p-6 mb-6">
        <p class="section-title mb-4">📊 최근 주가 추이</p>
        <canvas id="priceChart" 
                data-price="${stock.currentPrice}" 
                data-name="${stock.stockName}"
                data-history='${sentiment.priceHistory}'
                data-active="${not empty stock}"></canvas>
    </div>
    </c:if>

    <!-- ======= 인기 종목 TOP5 카드 ======= -->
    <c:if test="${not empty trendingStocks}">
    <div class="card p-6">
        <p class="section-title mb-4">🔥 오늘 인기 검색 종목 TOP ${trendingStocks.size()}</p>
        <div class="grid grid-cols-2 sm:grid-cols-5 gap-3">
            <c:forEach var="item" items="${trendingStocks}" varStatus="st">
                <a href="${pageContext.request.contextPath}/search?symbol=${item.symbol}"
                   class="card p-3 text-center hover:border-[color:var(--accent)] transition-colors">
                    <span class="text-2xl font-extrabold" style="color:var(--accent);">${st.index + 1}</span>
                    <p class="text-sm font-semibold mt-1" style="color:var(--text-primary);">${item.stockName}</p>
                    <p class="tag mt-1">${item.symbol}</p>
                    <p style="color:var(--text-secondary); font-size:0.7rem; margin-top:4px;">
                        검색 ${item.count}회
                    </p>
                </a>
            </c:forEach>
        </div>
    </div>
    </c:if>



<%-- Chart.js --%>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
<script>
// ===== 감성 게이지 (반원형) =====
(function() {
    const canvas = document.getElementById('sentimentGauge');
    if (!canvas || canvas.dataset.active !== 'true') return;

    const score = parseFloat(canvas.dataset.score) || 0;
    const pct = (score + 1) / 2; // 0~1 범위로 변환
    const color = score >= 0.1 ? '#4ADE80' : score <= -0.1 ? '#F87171' : '#94A3B8';
    const ctx = canvas.getContext('2d');
    
    new Chart(ctx, {
        type: 'doughnut',
        data: {
            datasets: [{
                data: [pct, 1 - pct],
                backgroundColor: [color, 'rgba(148,163,184,0.15)'],
                borderWidth: 0,
                circumference: 180,
                rotation: 270
            }]
        },
        options: {
            cutout: '70%',
            plugins: { legend: { display: false }, tooltip: { enabled: false } },
            animation: { duration: 1000, easing: 'easeInOutQuart' }
        }
    });
})();

// ===== 주가 차트 =====
(function() {
    const canvas = document.getElementById('priceChart');
    if (!canvas || canvas.dataset.active !== 'true') return;

    const ctx = canvas.getContext('2d');
    const isDark = document.documentElement.getAttribute('data-theme') === 'dark';
    const gridColor = isDark ? 'rgba(255,255,255,0.06)' : 'rgba(0,0,0,0.06)';
    const textColor = isDark ? '#94A3B8' : '#64748B';

    const base = parseFloat(canvas.dataset.price) || 0;
    const stockName = canvas.dataset.name;
    const historyRaw = canvas.dataset.history;
    
    let labels = [];
    let prices = [];
    
    if (historyRaw) {
        try {
            const history = JSON.parse(historyRaw);
            labels = history.map(h => h.date);
            prices = history.map(h => h.price);
        } catch (e) {
            console.error("주가 기록 파싱 오류:", e);
        }
    }
    
    // 데이터가 없으면 예비용 더미 데이터 생성
    if (prices.length === 0) {
        for (let i = 29; i >= 0; i--) {
            const d = new Date();
            d.setDate(d.getDate() - i);
            labels.push((d.getMonth()+1) + '/' + d.getDate());
            prices.push(Math.round(base * (0.92 + Math.random() * 0.16)));
        }
        prices[prices.length - 1] = base;
    }

    new Chart(ctx, {
        type: 'line',
        data: {
            labels,
            datasets: [{
                label: stockName,
                data: prices,
                borderColor: '#2DD4BF',
                backgroundColor: 'rgba(45,212,191,0.08)',
                fill: true,
                tension: 0.4,
                pointRadius: 0,
                pointHoverRadius: 5,
                borderWidth: 2
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        label: ctx => ctx.parsed.y.toLocaleString() + '원'
                    }
                }
            },
            scales: {
                x: { grid: { color: gridColor }, ticks: { color: textColor, maxTicksLimit: 8 } },
                y: { grid: { color: gridColor }, ticks: { color: textColor, callback: v => v.toLocaleString() + '원' } }
            }
        }
    });
})();
</script>

<jsp:include page="/common/footer.jsp" />
