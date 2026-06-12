<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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

<div class="main-content max-w-screen-2xl mx-auto px-4 sm:px-6 lg:px-8 py-10">

    <!-- ======= 검색 결과 영역 (종목을 검색한 경우) ======= -->
    <c:if test="${not empty searchedSymbol}">
    <div class="mb-8">
        <h2 class="text-xl font-bold mb-4">🔍 '${searchedSymbol}' 검색 결과</h2>
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
            <!-- 종목 정보 카드 -->
            <div class="card p-6 lg:col-span-1 border-t-4" style="border-top-color: var(--accent);">
                <p class="text-sm font-semibold text-gray-500 mb-4 uppercase tracking-wider">종목 정보</p>
                <c:choose>
                    <c:when test="${not empty stock}">
                        <div class="flex items-center justify-between mb-2">
                            <h2 class="text-3xl font-bold" style="color:var(--text-primary);">${stock.stockName}</h2>
                            <div class="flex items-center gap-2">
                                <span class="bg-gray-100 text-gray-600 px-2 py-1 rounded text-sm font-semibold">${stock.symbol}</span>
                            </div>
                        </div>
                        <p class="text-4xl font-extrabold mt-2" style="color:var(--accent);">
                            <span id="searchCurrentPrice" data-symbol="${stock.symbol}">
                                <fmt:formatNumber value="${stock.currentPrice}" pattern="#,##0"/>
                            </span>
                            <span class="text-lg font-normal" style="color:var(--text-secondary);">원</span>
                        </p>
                        <p id="searchLastUpdated"
                            style="color:var(--text-secondary); font-size:0.75rem; margin-top:4px;">
                                마지막 갱신: -
                            </p>
                    </c:when>
                    <c:otherwise>
                        <p style="color:var(--text-secondary);">종목 정보를 불러오는 중...</p>
                    </c:otherwise>
                </c:choose>

                <!-- 관심 종목 버튼 -->
                <c:if test="${not empty sessionScope.user}">
                    <form action="${pageContext.request.contextPath}/watchlist" method="post" class="mt-4">
                        <input type="hidden" name="action" value="${isInWatchlist ? 'remove' : 'add'}">
                        <input type="hidden" name="symbol" value="${searchedSymbol}">
                        <button type="submit" class="${isInWatchlist ? 'btn-outline' : 'btn-primary'} w-full py-2.5 text-sm">

                        ${isInWatchlist ? '⭐ 관심 종목 해제' : '☆ 관심 종목 추가'}

                        </button>
                    </form>
                </c:if>

                <!-- 게시판 바로가기 -->
                <a href="${pageContext.request.contextPath}/board?action=list&symbol=${searchedSymbol}"
                   class="btn-outline block text-center text-sm py-2.5 mt-2">
                    💬 ${stock.stockName} 토론 보기
                </a>
            </div>

            <!-- 감성 분석 카드 -->
            <div class="card p-6 lg:col-span-2 border-t-4" style="border-top-color: var(--accent);">
                <p class="text-sm font-semibold text-gray-500 mb-4 uppercase tracking-wider">AI 감성 분석 결과</p>
                <c:choose>
                    <c:when test="${not empty sentiment}">
                        <div class="flex flex-col md:flex-row items-center gap-6 mb-4">
                            <!-- 감성 게이지 -->
                            <div class="relative w-48 h-24 flex-shrink-0 mt-4 md:mt-0">
                                <canvas id="sentimentGauge" 
                                        data-score="${sentiment.score}" 
                                        data-active="true"></canvas>
                                <div class="absolute inset-0 flex flex-col items-center justify-end pb-1">
                                    <span class="text-2xl font-extrabold ${sentiment.sentimentColor}">
                                        ${sentiment.scorePercent > 0 ? '+' : ''}${sentiment.scorePercent}
                                    </span>
                                </div>
                            </div>
                            <div class="text-center md:text-left">
                                <p class="text-3xl font-bold ${sentiment.sentimentColor} mb-1">
                                    ${sentiment.sentimentLabel}
                                </p>
                                <p style="color:var(--text-secondary); font-size:0.85rem;">
                                    AI 감성 점수: <span class="font-bold text-black">${sentiment.score}</span> / 1.0
                                </p>
                                <p style="color:var(--text-secondary); font-size:0.75rem; margin-top:4px;">
                                    마지막 분석: <fmt:formatDate value="${sentiment.createdAt}" pattern="MM/dd HH:mm"/>
                                </p>
                            </div>
                        </div>

                        <!-- AI 요약 -->
                        <div style="background:var(--bg-tertiary); border-radius:10px; padding:1.25rem;">
                            <p class="text-sm font-bold mb-2 flex items-center gap-2" style="color:var(--accent);">
                                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 22h16a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2H8a2 2 0 0 0-2 2v16a2 2 0 0 1-2 2Zm0 0a2 2 0 0 1-2-2v-9c0-1.1.9-2 2-2h2"></path><path d="M18 14h-8"></path><path d="M15 18h-5"></path><path d="M10 6h8v4h-8V6Z"></path></svg>
                                AI 뉴스 요약 브리핑
                            </p>
                            <p class="text-sm" style="color:var(--text-primary); line-height:1.7;">${sentiment.summary}</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div style="text-align:center; padding:2rem; color:var(--text-secondary);">
                            <p>감성 분석 결과가 없습니다.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
        
        <!-- 주가 차트 (최근 30일) -->
        <div class="card p-6 mt-6 border-t-4" style="border-top-color: var(--accent);">
            <p class="text-sm font-semibold text-gray-500 mb-4 uppercase tracking-wider">📊 최근 주가 추이</p>
            <div style="height: 300px;">
                <canvas id="priceChart" 
                        data-price="${stock.currentPrice}" 
                        data-name="${stock.stockName}"
                        data-history='[]'
                        data-active="${not empty stock}"></canvas>
            </div>
        </div>
    </div>
    <hr class="my-10 border-gray-200">
    </c:if>

    <!-- ======= 오류 메시지 ======= -->
    <c:if test="${not empty errorMsg}">
        <div class="card p-4 mb-8 text-center bg-red-50 border-red-200 text-red-600">
            ⚠️ ${errorMsg}
        </div>
    </c:if>

    <!-- ======= 기본 메인 레이아웃 (검색 결과가 없거나, 검색 결과 아래에 표시) ======= -->
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-8" style="margin-top: 1.5rem;">
        
        <!-- 왼쪽 영역: 관심 종목 위젯 (실제 DB 데이터) -->
        <div class="lg:col-span-2">
            <div class="flex items-center justify-between mb-4">
                <h2 class="text-2xl font-bold flex items-center gap-2">
                    ⭐ 내 관심 종목
                </h2>
                <a href="${pageContext.request.contextPath}/watchlist?action=list" class="text-sm font-semibold text-[color:var(--accent)] hover:underline">전체보기</a>
            </div>
            
            <div class="card p-0 overflow-hidden">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="bg-[color:var(--bg-tertiary)] border-b border-[color:var(--border)] text-sm text-gray-600 uppercase tracking-wide">
                            <th class="p-4 font-semibold">종목명</th>
                            <th class="p-4 font-semibold">매입가</th>
                            <th class="p-4 font-semibold">현재가</th>
                            <th class="p-4 font-semibold text-right">수익률</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty sessionScope.user}">
                                <%
                                    // 관심 종목 목록 조회 (최대 5개만 미리보기)
                                    com.sentistock.model.dto.UserDTO u = (com.sentistock.model.dto.UserDTO) session.getAttribute("user");
                                    java.util.List<com.sentistock.model.dto.WatchlistDTO> previewList = null;
                                    try {
                                        com.sentistock.model.dao.WatchlistDAO wDao = new com.sentistock.model.dao.WatchlistDAO();
                                        previewList = wDao.getWatchlist(u.getId());
                                        request.setAttribute("previewWatchlist", previewList);
                                    } catch(Exception e) { /* ignore */ }
                                %>
                                <c:choose>
                                    <c:when test="${not empty previewWatchlist}">
                                        <c:forEach var="item" items="${previewWatchlist}" end="4">
                                            <tr class="border-b border-[color:var(--border)] hover:bg-gray-50 transition-colors cursor-pointer"
                                                onclick="location.href='${pageContext.request.contextPath}/search?symbol=${item.symbol}'">
                                                <td class="p-4">
                                                    <p class="font-bold text-gray-900">${item.stockName}</p>
                                                    <p class="text-xs text-gray-400">${item.symbol}</p>
                                                </td>
                                                <td class="p-4 font-semibold text-gray-800">
                                                    <fmt:formatNumber value="${item.buyPrice}" pattern="#,##0"/>원
                                                </td>
                                                <td class="p-4 font-semibold text-gray-800">
                                                    <span class="watch-price" data-symbol="${item.symbol}">
                                                        <fmt:formatNumber value="${item.currentPrice}" pattern="#,##0"/>
                                                    </span>원

                                                    <p class="watch-updated text-xs mt-1"
                                                    data-symbol="${item.symbol}"
                                                    style="color:var(--text-secondary);">
                                                        갱신: -
                                                    </p>
                                                </td>
                                                <td class="p-4 text-right font-bold">
                                                    <span class="watch-profit ${item.profitRate >= 0 ? 'text-[color:var(--positive)]' : 'text-[color:var(--negative)]'}"
                                                        data-symbol="${item.symbol}"
                                                        data-buy-price="${item.buyPrice}">
                                                        ${item.profitRate >= 0 ? '▲' : '▼'}
                                                        <fmt:formatNumber value="${item.profitRate}" pattern="0.00"/>%
                                                    </span>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="4" class="p-10 text-center text-gray-500">
                                                <div class="mb-3" style="font-size:2rem;">⭐</div>
                                                <p class="mb-2 font-medium">관심 종목이 없습니다.</p>
                                                <p class="text-sm text-gray-400 mb-4">종목을 검색하고 관심 종목에 추가해보세요!</p>
                                            </td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="4" class="p-10 text-center text-gray-500">
                                        <div class="mb-4">
                                            <svg xmlns="http://www.w3.org/2000/svg" class="mx-auto h-12 w-12 text-gray-300" fill="none" viewBox="0 0 24 24" stroke="currentColor"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" /></svg>
                                        </div>
                                        <p class="mb-2 font-medium">로그인하고 관심 종목을 편리하게 관리하세요.</p>
                                        <a href="${pageContext.request.contextPath}/user?action=login" class="btn-primary inline-block px-6 py-2.5 text-sm mt-3">로그인 하기</a>
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
            
            <!-- 시장 지수 임시 위젯 (investing.com 느낌) -->
            <div class="grid grid-cols-2 gap-6 mt-8">
                <div class="card p-5 flex flex-col justify-between border-l-4 shadow-sm hover:shadow-md transition-shadow" style="border-left-color: var(--positive);">
                    <div class="flex justify-between items-start mb-2">
                        <p class="text-sm text-gray-500 font-bold uppercase">코스피 (KOSPI)</p>
                        <span id="kospiStatus" class="bg-gray-50 text-gray-500 text-xs font-bold px-2 py-1 rounded">조회중</span>
                    </div>
                    <p id="kospiValue" class="text-3xl font-extrabold text-gray-900 mb-1">조회중</p>
                    <div class="flex gap-2 items-center text-[color:var(--positive)]">
                        <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="m18 15-6-6-6 6"/></svg>
                        <span id="kospiChange" class="font-bold">-</span>
                    </div>
                </div>
                <div class="card p-5 flex flex-col justify-between border-l-4 shadow-sm hover:shadow-md transition-shadow" style="border-left-color: var(--negative);">
                    <div class="flex justify-between items-start mb-2">
                        <p class="text-sm text-gray-500 font-bold uppercase">코스닥 (KOSDAQ)</p>
                        <span id="kosdaqStatus" class="bg-gray-50 text-gray-500 text-xs font-bold px-2 py-1 rounded">조회중</span>
                    </div>
                    <p id="kosdaqValue" class="text-3xl font-extrabold text-gray-900 mb-1">조회중</p>
                    <div class="flex gap-2 items-center text-[color:var(--negative)]">
                        <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6"/></svg>
                        <span id="kosdaqChange" class="font-bold">-</span>
                        <span class="font-medium text-sm">(-0.48%)</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- 오른쪽 영역: 인기 종목 / 실시간 트렌드 -->
        <div class="lg:col-span-1">
            <h2 class="text-xl font-bold mb-4 flex items-center gap-2">
                <span class="text-[color:var(--accent)]">🔥</span> 실시간 인기 검색
            </h2>
            <div class="card p-0 overflow-hidden">
                <c:choose>
                    <c:when test="${not empty trendingStocks}">
                        <ul class="divide-y divide-[color:var(--border)]">
                            <c:forEach var="item" items="${trendingStocks}" varStatus="st">
                                <li>
                                    <a href="${pageContext.request.contextPath}/search?symbol=${item.symbol}"
                                       class="flex items-center justify-between p-4 hover:bg-gray-50 transition-colors group">
                                        <div class="flex items-center gap-4">
                                            <span class="text-xl w-6 text-center font-extrabold ${st.index < 3 ? 'text-[color:var(--accent)]' : 'text-gray-300'}">
                                                ${st.index + 1}
                                            </span>
                                            <div>
                                                <p class="font-bold text-gray-900 group-hover:text-[color:var(--accent)] transition-colors">${item.symbol}</p>
                                                <p class="text-xs text-gray-500 font-medium">검색 ${item.count}회</p>
                                            </div>
                                        </div>
                                        <div class="text-right">
                                            <span class="bg-gray-100 text-gray-600 text-xs font-semibold px-2.5 py-1 rounded-full border border-gray-200">조회 ${item.count}</span>
                                        </div>
                                    </a>
                                </li>
                            </c:forEach>
                        </ul>
                    </c:when>
                    <c:otherwise>
                        <div class="p-8 text-center text-gray-400 text-sm">
                            <p>인기 검색 종목 데이터가 없습니다.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

    </div>

</div>

<%-- Chart.js --%>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
<script>

async function loadMarketIndex() {
    try {
        const res = await fetch('http://localhost:8001/market-index?t=' + Date.now());
        const data = await res.json();

        updateMarketCard('kospi', data.kospi);
        updateMarketCard('kosdaq', data.kosdaq);

    } catch (e) {
        console.error('시장 지수 조회 실패:', e);
        document.getElementById('kospiValue').textContent = '조회 실패';
        document.getElementById('kosdaqValue').textContent = '조회 실패';
    }
}

function updateMarketCard(prefix, item) {
    const valueEl = document.getElementById(prefix + 'Value');
    const changeEl = document.getElementById(prefix + 'Change');
    const statusEl = document.getElementById(prefix + 'Status');

    valueEl.textContent = item.value || '조회 실패';
    changeEl.textContent = item.change || '-';

    if (item.status === 'up') {
        statusEl.textContent = '상승';
        statusEl.className = 'bg-red-50 text-[color:var(--positive)] text-xs font-bold px-2 py-1 rounded';
    } else if (item.status === 'down') {
        statusEl.textContent = '하락';
        statusEl.className = 'bg-blue-50 text-[color:var(--negative)] text-xs font-bold px-2 py-1 rounded';
    } else {
        statusEl.textContent = '보합';
        statusEl.className = 'bg-gray-50 text-gray-500 text-xs font-bold px-2 py-1 rounded';
    }
}

    const SEARCH_SYMBOL = '${searchedSymbol}';

    async function refreshSearchPrice() {
        const priceEl = document.getElementById('searchCurrentPrice');
        if (!priceEl) return;

        const timeEl = document.getElementById('searchLastUpdated');

        const symbol = priceEl.dataset.symbol;
        if (!symbol) return;

        try {
            const res = await fetch('http://localhost:8001/price?symbol=' + encodeURIComponent(symbol) + '&t=' + Date.now());
            if (!res.ok) return;

            const data = await res.json();

            priceEl.textContent = Number(data.current_price).toLocaleString();
            if (timeEl) {
                timeEl.textContent =
                    '마지막 갱신: ' +
                    new Date().toLocaleTimeString('ko-KR');
            }

            console.log('검색 결과 현재가 갱신:', symbol, data.current_price);

        } catch (e) {
            console.error('검색 결과 현재가 갱신 실패:', e);
        }
    }

    async function refreshWatchlistPrices() {
        const priceEls = document.querySelectorAll('.watch-price');

        if (!priceEls || priceEls.length === 0) return;

        for (const priceEl of priceEls) {
            const symbol = priceEl.dataset.symbol;
            if (!symbol) continue;

            try {
                const res = await fetch('http://localhost:8001/price?symbol=' + encodeURIComponent(symbol) + '&t=' + Date.now());
                if (!res.ok) continue;

                const data = await res.json();
                const currentPrice = Number(data.current_price);

                priceEl.textContent = currentPrice.toLocaleString();

                const updatedEl =
                    document.querySelector('.watch-updated[data-symbol="' + symbol + '"]');

                if (updatedEl) {
                    updatedEl.textContent =
                        '갱신: ' +
                        new Date().toLocaleTimeString('ko-KR');
                }

                const profitEl = document.querySelector('.watch-profit[data-symbol="' + symbol + '"]');

                if (profitEl) {
                    const buyPrice = Number(profitEl.dataset.buyPrice);

                    if (buyPrice > 0) {
                        const profitRate = ((currentPrice - buyPrice) / buyPrice) * 100;
                        const sign = profitRate >= 0 ? '▲ ' : '▼ ';

                        profitEl.textContent = sign + profitRate.toFixed(2) + '%';

                        profitEl.classList.remove('text-[color:var(--positive)]', 'text-[color:var(--negative)]');

                        if (profitRate >= 0) {
                            profitEl.classList.add('text-[color:var(--positive)]');
                        } else {
                            profitEl.classList.add('text-[color:var(--negative)]');
                        }
                    }
                }

                console.log('관심종목 현재가 갱신:', symbol, currentPrice);

            } catch (e) {
                console.error('관심종목 현재가 갱신 실패:', symbol, e);
            }
        }
    }

    window.addEventListener('DOMContentLoaded', () => {
        loadMarketIndex();
        refreshSearchPrice();
        refreshWatchlistPrices();

        setInterval(loadMarketIndex, 5000);
        setInterval(refreshSearchPrice, 3000);
        setInterval(refreshWatchlistPrices, 3000);
    });

// ===== 감성 게이지 (반원형) =====
(function() {
    const canvas = document.getElementById('sentimentGauge');
    if (!canvas || canvas.dataset.active !== 'true') return;

    const score = parseFloat(canvas.dataset.score) || 0;
    const pct = (score + 1) / 2; 
    const color = score >= 0.1 ? '#ef4444' : score <= -0.1 ? '#3b82f6' : '#94A3B8'; // 한국 주식은 상승이 빨강, 하락이 파랑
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
    const gridColor = 'rgba(0,0,0,0.05)';
    const textColor = '#6B7280'; // gray-500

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
                borderColor: '#fd6f22',
                backgroundColor: 'rgba(253, 111, 34, 0.08)',
                fill: true,
                tension: 0.4,
                pointRadius: 0,
                pointHoverRadius: 6,
                borderWidth: 2.5
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: 'rgba(0,0,0,0.8)',
                    padding: 10,
                    titleFont: { size: 13 },
                    bodyFont: { size: 14, weight: 'bold' },
                    callbacks: {
                        label: ctx => ctx.parsed.y.toLocaleString() + '원'
                    }
                }
            },
            scales: {
                x: { grid: { color: gridColor }, ticks: { color: textColor, maxTicksLimit: 8, font: {family: 'Inter'} } },
                y: { grid: { color: gridColor }, ticks: { color: textColor, font: {family: 'Inter'}, callback: v => v.toLocaleString() + '원' } }
            }
        }
    });
})();
</script>

<jsp:include page="/common/footer.jsp" />