<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/common/header.jsp" />

<style>
    .detail-wrap {
        max-width: 1400px;
        margin: 0 auto;
        padding: 2rem 1.5rem;
    }

    /* 상단 종목 헤더 */
    .stock-header {
        display: flex;
        align-items: center;
        gap: 1.25rem;
        margin-bottom: 1.5rem;
    }
    .stock-logo {
        width: 64px; height: 64px;
        border-radius: 14px;
        background: var(--accent);
        display: flex; align-items: center; justify-content: center;
        font-size: 1.5rem; font-weight: 800; color: #fff;
        flex-shrink: 0;
        box-shadow: 0 4px 12px rgba(253,111,34,0.25);
    }
    .stock-name   { font-size: 1.5rem; font-weight: 800; color: var(--text-primary); }
    .stock-code   { font-size: 0.8rem; color: #9ca3af; margin-top: 2px; }
    .stock-price  { font-size: 2rem; font-weight: 800; color: var(--accent); margin-top: 4px; letter-spacing: -0.5px; }
    .stock-change { font-size: 0.9rem; font-weight: 600; margin-left: 8px; }
    .change-up    { color: var(--positive); }
    .change-down  { color: var(--negative); }

    /* 메인 그리드 */
    .detail-grid {
        display: grid;
        grid-template-columns: 1fr 380px;
        gap: 16px;
        align-items: start;
    }

    /* 차트 영역 */
    .chart-card {
        background: var(--bg-secondary);
        border: 0.5px solid var(--border);
        border-radius: 14px;
        padding: 1.5rem;
        box-shadow: var(--card-shadow);
    }
    .chart-period-btns { display: flex; gap: 6px; margin-bottom: 1rem; }
    .period-btn {
        font-size: 11px; font-weight: 600; padding: 4px 10px;
        border-radius: 6px; border: 1px solid var(--border);
        background: var(--bg-tertiary); color: var(--text-secondary);
        cursor: pointer; transition: all 0.15s;
    }
    .period-btn.active, .period-btn:hover {
        background: var(--accent); color: #fff; border-color: var(--accent);
    }

    /* 오른쪽 패널 */
    .side-panel {
        background: var(--bg-secondary);
        border: 0.5px solid var(--border);
        border-radius: 14px;
        box-shadow: var(--card-shadow);
        overflow: hidden;
        position: sticky;
        top: 80px;
    }
    .tab-header {
        display: flex;
        border-bottom: 1px solid var(--border);
    }
    .tab-btn {
        flex: 1; padding: 14px 0;
        font-size: 13px; font-weight: 600;
        text-align: center; cursor: pointer;
        color: var(--text-secondary);
        border-bottom: 2px solid transparent;
        transition: all 0.15s;
        background: none; border-top: none; border-left: none; border-right: none;
    }
    .tab-btn.active {
        color: var(--accent);
        border-bottom: 2px solid var(--accent);
    }
    .tab-content { display: none; padding: 1.25rem; max-height: 680px; overflow-y: auto; }
    .tab-content.active { display: block; }

    /* 뉴스 아이템 */
    .news-item {
        padding: 12px 0;
        border-bottom: 1px solid var(--border);
        cursor: pointer;
        transition: background 0.1s;
    }
    .news-item:last-child { border-bottom: none; }
    .news-item:hover { background: var(--bg-tertiary); margin: 0 -1.25rem; padding: 12px 1.25rem; border-radius: 8px; }
    .news-title { font-size: 13px; font-weight: 500; color: var(--text-primary); line-height: 1.5; margin-bottom: 6px; }
    .news-meta  { font-size: 11px; color: #9ca3af; display: flex; align-items: center; gap: 8px; }
    .sentiment-badge {
        font-size: 11px; font-weight: 700;
        padding: 2px 8px; border-radius: 20px;
        display: inline-block;
    }

    /* 대시보드 탭 지표 */
    .dash-metric {
        display: flex; justify-content: space-between; align-items: center;
        padding: 10px 0; border-bottom: 1px solid var(--border);
        font-size: 13px;
    }
    .dash-metric:last-child { border-bottom: none; }
    .dash-label { color: var(--text-secondary); font-weight: 500; }
    .dash-value { font-weight: 700; color: var(--text-primary); }

    /* 감성 게이지 바 */
    .gauge-wrap { margin: 1rem 0; }
    .gauge-track {
        height: 10px; background: #f3f4f6; border-radius: 5px;
        overflow: hidden; margin: 6px 0;
        position: relative;
    }
    .gauge-fill {
        height: 100%; border-radius: 5px;
        transition: width 1s ease;
    }
    .gauge-labels {
        display: flex; justify-content: space-between;
        font-size: 10px; color: #9ca3af;
    }

    /* 로딩 */
    .skeleton-line {
        height: 14px; background: #f3f4f6; border-radius: 6px;
        margin-bottom: 10px; animation: pulse 1.5s ease-in-out infinite;
    }
    @keyframes pulse { 0%,100%{opacity:1} 50%{opacity:0.4} }
</style>

<div class="detail-wrap">

    <%-- ===== 종목 헤더 ===== --%>
    <div class="stock-header">
        <div class="stock-logo" id="stockLogo">—</div>
        <div>
            <div class="stock-name" id="stockName">종목 로딩 중...</div>
            <div class="stock-code" id="stockCode"></div>
            <div style="display:flex; align-items:baseline; gap:4px; margin-top:4px;">
                <span class="stock-price" id="stockPrice">—</span>
                <span class="stock-change" id="stockChange"></span>
            </div>
        </div>
        <div style="margin-left:auto; display:flex; gap:8px;">
            <button id="watchlistBtn" class="btn-outline px-4 py-2 text-sm" style="display:none;"
                    onclick="toggleWatchlist()">☆ 관심 종목 추가</button>
            <a id="boardBtn" href="#" class="btn-outline px-4 py-2 text-sm" style="display:none;">
                💬 토론 보기
            </a>
        </div>
    </div>

    <div class="detail-grid">

        <%-- ===== 왼쪽: 주가 차트 ===== --%>
        <div>
            <div class="chart-card">
                <div class="flex items-center justify-between mb-2">
                    <p class="text-sm font-bold" style="color:var(--text-secondary);">📈 주가 추이</p>
                    <div class="chart-period-btns">
                        <button class="period-btn active" onclick="setPeriod('1mo', this)">1개월</button>
                        <button class="period-btn" onclick="setPeriod('3mo', this)">3개월</button>
                        <button class="period-btn" onclick="setPeriod('6mo', this)">6개월</button>
                        <button class="period-btn" onclick="setPeriod('1y', this)">1년</button>
                    </div>
                </div>
                <div style="height: 380px;">
                    <canvas id="priceChart"></canvas>
                </div>
            </div>

            <%-- AI 요약 박스 --%>
            <div class="chart-card mt-4" id="summaryBox" style="display:none;">
                <p class="text-sm font-bold mb-3 flex items-center gap-2" style="color:var(--accent);">
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24"
                         fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M4 22h16a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2H8a2 2 0 0 0-2 2v16a2 2 0 0 1-2 2Zm0 0a2 2 0 0 1-2-2v-9c0-1.1.9-2 2-2h2"/>
                        <path d="M18 14h-8"/><path d="M15 18h-5"/><path d="M10 6h8v4h-8V6Z"/>
                    </svg>
                    AI 뉴스 요약 브리핑
                </p>
                <p id="summaryText" class="text-sm" style="color:var(--text-primary); line-height:1.8;"></p>
                <p id="summaryTime" class="text-xs mt-2" style="color:#9ca3af;"></p>
            </div>
        </div>

        <%-- ===== 오른쪽: 탭 패널 ===== --%>
        <div class="side-panel">
            <div class="tab-header">
                <button class="tab-btn active" onclick="switchTab('news', this)">📰 회사 뉴스</button>
                <button class="tab-btn" onclick="switchTab('dashboard', this)">📊 대시보드</button>
            </div>

            <%-- 뉴스 탭 --%>
            <div class="tab-content active" id="tab-news">
                <div id="newsLoading">
                    <c:forEach begin="1" end="5">
                        <div style="padding:12px 0; border-bottom:1px solid var(--border);">
                            <div class="skeleton-line" style="width:85%;"></div>
                            <div class="skeleton-line" style="width:50%; height:10px;"></div>
                        </div>
                    </c:forEach>
                </div>
                <div id="newsList" style="display:none;"></div>
            </div>

            <%-- 대시보드 탭 --%>
            <div class="tab-content" id="tab-dashboard">
                <div id="dashLoading">
                    <c:forEach begin="1" end="4">
                        <div class="skeleton-line" style="width:100%; height:18px; margin:14px 0;"></div>
                    </c:forEach>
                </div>
                <div id="dashContent" style="display:none;">
                    <%-- 감성 점수 게이지 --%>
                    <div class="gauge-wrap">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px;">
                            <span class="text-sm font-bold" style="color:var(--text-secondary);">AI 감성 점수</span>
                            <span id="scoreLabel" class="sentiment-badge"></span>
                        </div>
                        <div class="gauge-track">
                            <div class="gauge-fill" id="gaugeFill" style="width:50%;"></div>
                        </div>
                        <div class="gauge-labels">
                            <span>매우 부정 -1.0</span>
                            <span id="scoreNum" style="font-weight:700; color:var(--text-primary);">0.00</span>
                            <span>매우 긍정 +1.0</span>
                        </div>
                    </div>

                    <hr style="border:none; border-top:1px solid var(--border); margin:1rem 0;">

                    <%-- 지표 목록 --%>
                    <div class="dash-metric">
                        <span class="dash-label">종목명</span>
                        <span class="dash-value" id="d-name">—</span>
                    </div>
                    <div class="dash-metric">
                        <span class="dash-label">종목 코드</span>
                        <span class="dash-value" id="d-symbol">—</span>
                    </div>
                    <div class="dash-metric">
                        <span class="dash-label">시장</span>
                        <span class="dash-value" id="d-market">—</span>
                    </div>
                    <div class="dash-metric">
                        <span class="dash-label">현재가</span>
                        <span class="dash-value" id="d-price">—</span>
                    </div>
                    <div class="dash-metric">
                        <span class="dash-label">분석 뉴스 수</span>
                        <span class="dash-value" id="d-articles">—</span>
                    </div>
                    <div class="dash-metric">
                        <span class="dash-label">감성 점수</span>
                        <span class="dash-value" id="d-score">—</span>
                    </div>

                    <hr style="border:none; border-top:1px solid var(--border); margin:1rem 0;">

                    <%-- 미니 도넛 차트 --%>
                    <p class="text-xs font-bold uppercase tracking-wide mb-3" style="color:var(--text-secondary);">감성 분포</p>
                    <div style="height:160px;">
                        <canvas id="miniDonut"></canvas>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
<script>
const PYTHON   = 'http://localhost:8001';
const CTX_PATH = '${pageContext.request.contextPath}';

const AI_SERVER = 'http://localhost:8002';

// URL 파라미터에서 symbol 읽기
const params = new URLSearchParams(location.search);
const SYMBOL = params.get('symbol') || '005930';

let priceChartInst = null;
let miniDonutInst  = null;
let stockData      = null;

// ── 탭 전환 ──
function switchTab(name, btn) {
    document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
    btn.classList.add('active');
    document.getElementById('tab-' + name).classList.add('active');
}

// ── 감성 색상 ──
function scoreColor(s) { return s > 0.1 ? '#ef4444' : s < -0.1 ? '#3b82f6' : '#94a3b8'; }
function scoreLabel(s) { return s > 0.1 ? '긍정' : s < -0.1 ? '부정' : '중립'; }
function scoreBg(s)    { return s > 0.1 ? '#fef2f2' : s < -0.1 ? '#eff6ff' : '#f3f4f6'; }

// ── 주가 차트 그리기 ──
function drawPriceChart(history) {
    const labels = history.map(h => h.date);
    const prices = history.map(h => h.price);
    const lastPrice = prices[prices.length - 1] || 0;
    const firstPrice = prices[0] || 0;
    const isUp = lastPrice >= firstPrice;
    const lineColor = isUp ? '#ef4444' : '#3b82f6';

    if (priceChartInst) priceChartInst.destroy();
    priceChartInst = new Chart(document.getElementById('priceChart'), {
        type: 'line',
        data: {
            labels,
            datasets: [{
                data: prices,
                borderColor: lineColor,
                backgroundColor: isUp ? 'rgba(239,68,68,0.07)' : 'rgba(59,130,246,0.07)',
                fill: true, tension: 0.3,
                pointRadius: 0, pointHoverRadius: 5,
                borderWidth: 2.5
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: 'rgba(0,0,0,0.85)',
                    padding: 10,
                    callbacks: {
                        label: c => c.parsed.y.toLocaleString() + '원'
                    }
                }
            },
            scales: {
                x: { grid: { color: 'rgba(0,0,0,0.04)' }, ticks: { color: '#9ca3af', font: { size: 11 }, maxTicksLimit: 8 } },
                y: { grid: { color: 'rgba(0,0,0,0.04)' }, ticks: { color: '#9ca3af', font: { size: 11 }, callback: v => v.toLocaleString() + '원' } }
            }
        }
    });
}

// ── 기간 변경 ──
function setPeriod(period, btn) {
    document.querySelectorAll('.period-btn').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    if (!stockData) return;
    // 기간별로 history 슬라이싱 (실제 구현 시 Python 서버에 period 파라미터 추가 권장)
    const daysMap = { '1mo': 30, '3mo': 90, '6mo': 180, '1y': 365 };
    const days = daysMap[period] || 30;
    const sliced = stockData.history.slice(-days);
    drawPriceChart(sliced.length > 0 ? sliced : stockData.history);
}

// ── 대시보드 탭 채우기 ──
function fillDashboard(data) {
    const s = data.sentiment_score;
    const color = scoreColor(s);
    const label = scoreLabel(s);
    const bg    = scoreBg(s);

    // 게이지
    const pct = Math.round((s + 1) / 2 * 100);
    document.getElementById('gaugeFill').style.width = pct + '%';
    document.getElementById('gaugeFill').style.background = color;
    document.getElementById('scoreNum').textContent = (s > 0 ? '+' : '') + s.toFixed(3);
    const labelEl = document.getElementById('scoreLabel');
    labelEl.textContent = label;
    labelEl.style.background = bg;
    labelEl.style.color = color;
    labelEl.style.border = '1px solid ' + color + '33';

    // 지표
    document.getElementById('d-name').textContent    = data.stock_name;
    document.getElementById('d-symbol').textContent  = data.symbol;
    document.getElementById('d-market').textContent  = data.market;
    document.getElementById('d-price').textContent   = Number(data.current_price).toLocaleString() + '원';
    document.getElementById('d-articles').textContent = data.articles_analyzed + '건';
    document.getElementById('d-score').textContent   = (s > 0 ? '+' : '') + s.toFixed(4);

    // 미니 도넛
    if (miniDonutInst) miniDonutInst.destroy();
    const posVal = s > 0.1 ? s : 0;
    const negVal = s < -0.1 ? Math.abs(s) : 0;
    const neuVal = 1 - posVal - negVal;
    miniDonutInst = new Chart(document.getElementById('miniDonut'), {
        type: 'doughnut',
        data: {
            labels: ['긍정', '부정', '중립'],
            datasets: [{
                data: [posVal.toFixed(2), negVal.toFixed(2), neuVal.toFixed(2)],
                backgroundColor: ['#ef4444', '#3b82f6', '#94a3b8'],
                borderWidth: 0, hoverOffset: 4
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false, cutout: '65%',
            plugins: {
                legend: { position: 'bottom', labels: { font: { size: 11 }, padding: 12 } },
                tooltip: { callbacks: { label: c => c.label + ': ' + (c.parsed * 100).toFixed(0) + '%' } }
            }
        }
    });

    document.getElementById('dashLoading').style.display = 'none';
    document.getElementById('dashContent').style.display = 'block';
}

async function loadAiDashboard(stockName) {
    try {
        const res = await fetch(
            AI_SERVER + '/dashboard/' + encodeURIComponent(stockName) + '?display=5',
            { signal: AbortSignal.timeout(60000) }
        );

        if (!res.ok) {
            console.error('8002 대시보드 조회 실패:', res.status);
            return;
        }

        const aiData = await res.json();

        document.getElementById('d-articles').textContent = aiData.results.length + '건';
        document.getElementById('d-score').textContent =
            (aiData.avg_score > 0 ? '+' : '') + Number(aiData.avg_score).toFixed(4);

        const score = Number(aiData.avg_score);
        const color = scoreColor(score);
        const label = aiData.label === 'positive' ? '긍정' :
                      aiData.label === 'negative' ? '부정' : '중립';

        const pct = Math.round((score + 1) / 2 * 100);
        document.getElementById('gaugeFill').style.width = pct + '%';
        document.getElementById('gaugeFill').style.background = color;
        document.getElementById('scoreNum').textContent =
            (score > 0 ? '+' : '') + score.toFixed(3);

        const labelEl = document.getElementById('scoreLabel');
        labelEl.textContent = label + ' · 투자지수 ' + Number(aiData.investment_index).toFixed(1);
        labelEl.style.background = scoreBg(score);
        labelEl.style.color = color;
        labelEl.style.border = '1px solid ' + color + '33';

        if (miniDonutInst) miniDonutInst.destroy();
        miniDonutInst = new Chart(document.getElementById('miniDonut'), {
            type: 'doughnut',
            data: {
                labels: ['긍정', '부정', '중립'],
                datasets: [{
                    data: [
                        Number(aiData.positive_ratio || 0),
                        Number(aiData.negative_ratio || 0),
                        Math.max(0, 1 - Number(aiData.positive_ratio || 0) - Number(aiData.negative_ratio || 0))
                    ],
                    backgroundColor: ['#ef4444', '#3b82f6', '#94a3b8'],
                    borderWidth: 0,
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '65%',
                plugins: {
                    legend: { position: 'bottom', labels: { font: { size: 11 }, padding: 12 } },
                    tooltip: { callbacks: { label: c => c.label + ': ' + (c.parsed * 100).toFixed(0) + '%' } }
                }
            }
        });

        const list = document.getElementById('newsList');
        list.innerHTML = '';

        aiData.results.forEach(item => {
            const sentiment = item.analysis.sentiment;
            const badgeText = sentiment === 'positive' ? '긍정' :
                              sentiment === 'negative' ? '부정' : '중립';
            const badgeColor = sentiment === 'positive' ? '#ef4444' :
                               sentiment === 'negative' ? '#3b82f6' : '#94a3b8';

            const div = document.createElement('div');
            div.className = 'news-item';

            const newsUrl = item.url || '';

            const titleHtml = newsUrl
                ? '<a href="' + newsUrl + '" target="_blank" rel="noopener noreferrer" class="news-title" style="display:block;">' + item.title + '</a>'
                : '<div class="news-title">' + item.title + '</div>';

            div.innerHTML =
                titleHtml +
                '<div class="news-meta">' +
                    '<span class="sentiment-badge" style="color:' + badgeColor + '; background:' + badgeColor + '18; border:1px solid ' + badgeColor + '33;">' +
                        badgeText +
                    '</span>' +
                    '<span>score ' + Number(item.analysis.score).toFixed(2) + '</span>' +
                    '<span>risk ' + item.analysis.risk_level + '</span>' +
                '</div>';

            list.appendChild(div);
        });

        document.getElementById('newsLoading').style.display = 'none';
        list.style.display = 'block';

        console.log('8002 AI 대시보드 로드 완료:', aiData);

    } catch (e) {
        console.error('8002 대시보드 연결 실패:', e);
    }
}

// ── 뉴스 탭 채우기 ──
function fillNews(stockName, articles) {
    const list = document.getElementById('newsList');
    list.innerHTML = '';

    if (!articles || articles.length === 0) {
        list.innerHTML = '<p style="text-align:center;color:#9ca3af;padding:2rem 0;font-size:13px;">뉴스 데이터가 없습니다.</p>';
        document.getElementById('newsLoading').style.display = 'none';
        list.style.display = 'block';
        return;
    }

    // Python 서버는 articles_analyzed 숫자만 반환 → 뉴스 제목이 없으면 안내 표시
    // 실제 뉴스 제목을 받으려면 Python /analyze 엔드포인트에 articles 배열 추가 필요
    list.innerHTML = '<p style="text-align:center;color:#9ca3af;padding:1.5rem 0;font-size:13px;">' +
        '<span style="font-size:1.5rem;display:block;margin-bottom:8px;">📰</span>' +
        stockName + ' 관련 뉴스 <b style="color:var(--accent);">' + articles + '건</b> 분석 완료<br>' +
        '<span style="font-size:11px;margin-top:6px;display:block;">뉴스 목록 표시를 위해 Python 서버 /analyze 엔드포인트에<br>articles 배열 반환을 추가하면 여기에 표시됩니다.</span>' +
        '</p>';

    document.getElementById('newsLoading').style.display = 'none';
    list.style.display = 'block';
}

// ── 메인 로드 ──
async function loadStock() {
    try {
        const res = await fetch(PYTHON + '/analyze?symbol=' + encodeURIComponent(SYMBOL), {
            signal: AbortSignal.timeout(30000)
        });
        if (!res.ok) throw new Error(res.status);
        const data = await res.json();
        stockData = data;

        const s = data.sentiment_score;
        const color = scoreColor(s);
        const initial = data.stock_name.charAt(0);

        // 헤더 채우기
        document.getElementById('stockLogo').textContent = initial;
        document.getElementById('stockName').textContent = data.stock_name;
        document.getElementById('stockCode').textContent = data.symbol + ' · ' + data.market;
        document.getElementById('stockPrice').textContent = Number(data.current_price).toLocaleString() + '원';

        // 등락폭은 history에서 계산
        if (data.history && data.history.length >= 2) {
            const prev  = data.history[data.history.length - 2].price;
            const cur   = data.history[data.history.length - 1].price;
            const diff  = cur - prev;
            const rate  = ((diff / prev) * 100).toFixed(2);
            const sign  = diff >= 0 ? '+' : '';
            const chEl  = document.getElementById('stockChange');
            chEl.textContent = sign + diff.toLocaleString() + '원 (' + sign + rate + '%)';
            chEl.className   = 'stock-change ' + (diff >= 0 ? 'change-up' : 'change-down');
        }

        // 버튼
        document.getElementById('watchlistBtn').style.display = 'inline-block';
        const boardBtn = document.getElementById('boardBtn');
        boardBtn.href = CTX_PATH + '/board?action=list&symbol=' + data.symbol;
        boardBtn.style.display = 'inline-block';

        // 차트
        if (data.history && data.history.length > 0) {
            drawPriceChart(data.history);
        }

        // AI 요약
        if (data.summary) {
            document.getElementById('summaryText').textContent = data.summary;
            document.getElementById('summaryTime').textContent = '분석 시각: ' + new Date().toLocaleString('ko-KR');
            document.getElementById('summaryBox').style.display = 'block';
        }

        // 탭 - 기본 8001 분석 결과 먼저 표시
        fillDashboard(data);
        fillNews(data.stock_name, data.articles_analyzed);

        // 8002 AI 대시보드 결과로 뉴스/감성분포 보강
        loadAiDashboard(data.stock_name);

    } catch(e) {
        console.error('[loadStock]', e);
        document.getElementById('stockName').textContent = 'Python 서버 연결 실패';
        document.getElementById('stockCode').textContent = 'python main.py 를 먼저 실행해주세요.';
        document.getElementById('newsLoading').innerHTML =
            '<p style="text-align:center;color:#ef4444;padding:2rem 0;font-size:13px;">⚠️ 서버 연결 실패</p>';
        document.getElementById('dashLoading').innerHTML =
            '<p style="text-align:center;color:#ef4444;padding:2rem 0;font-size:13px;">⚠️ 서버 연결 실패</p>';
    }
}



function toggleWatchlist() {
    // 로그인 체크 후 관심 종목 추가/해제
    location.href = CTX_PATH + '/watchlist?action=add&symbol=' + SYMBOL;
}

async function refreshPrice() {
    try {
        const res = await fetch(PYTHON + '/price?symbol=' + encodeURIComponent(SYMBOL) + '&t=' + Date.now());
        if (!res.ok) return;

        const data = await res.json();
        const priceText = Number(data.current_price).toLocaleString() + '원';

        const stockPriceEl = document.getElementById('stockPrice');
        const dashPriceEl = document.getElementById('d-price');

        if (stockPriceEl) stockPriceEl.textContent = priceText;
        if (dashPriceEl) dashPriceEl.textContent = priceText;

        console.log('현재가 갱신:', priceText);

    } catch (e) {
        console.error('[refreshPrice]', e);
    }
}

window.addEventListener('DOMContentLoaded', () => {
    loadStock();
    setInterval(refreshPrice, 3000);
});

</script>

<jsp:include page="/common/footer.jsp" />
