<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/common/header.jsp" />

<div class="main-content max-w-screen-2xl mx-auto px-4 sm:px-6 lg:px-8 py-10">

    <%-- ===== 페이지 헤더 ===== --%>
    <div class="flex items-center justify-between mb-8">
        <div>
            <h1 class="text-2xl font-bold flex items-center gap-3">
                📊 시장 감성 분석 대시보드
                <span id="livebadge" style="font-size:0.7rem; background:#f3f4f6; color:#6b7280;
                      padding:3px 10px; border-radius:20px; border:1px solid #e5e7eb; font-weight:600;">
                    로딩 중...
                </span>
            </h1>
            <p style="color:var(--text-secondary); font-size:0.85rem; margin-top:4px;">
                주요 종목 뉴스를 AI가 실시간 분석한 감성 지표입니다.
            </p>
        </div>
        <button onclick="loadDashboard()"
                class="btn-outline px-4 py-2 text-sm flex items-center gap-2">
            <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24"
                 fill="none" stroke="currentColor" stroke-width="2.5"
                 stroke-linecap="round" stroke-linejoin="round">
                <path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"/>
                <path d="M21 3v5h-5"/>
                <path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"/>
                <path d="M8 16H3v5"/>
            </svg>
            새로고침
        </button>
    </div>

    <%-- ===== 상단 지표 카드 4개 ===== --%>
    <div style="display:grid; grid-template-columns:repeat(4,1fr); gap:12px; margin-bottom:1.5rem;">
        <div class="card p-5" style="border-top:3px solid var(--accent);">
            <p class="text-xs font-bold uppercase tracking-wide mb-1" style="color:var(--text-secondary);">분석 종목 수</p>
            <p class="text-3xl font-extrabold" id="d-total">—</p>
            <p class="text-xs mt-1" style="color:var(--accent);">실시간 분석</p>
        </div>
        <div class="card p-5" style="border-top:3px solid var(--positive);">
            <p class="text-xs font-bold uppercase tracking-wide mb-1" style="color:var(--text-secondary);">긍정 종목</p>
            <p class="text-3xl font-extrabold" style="color:var(--positive);" id="d-pos">—</p>
            <p class="text-xs mt-1 font-semibold" style="color:var(--positive);" id="d-pos-pct">—</p>
        </div>
        <div class="card p-5" style="border-top:3px solid var(--negative);">
            <p class="text-xs font-bold uppercase tracking-wide mb-1" style="color:var(--text-secondary);">부정 종목</p>
            <p class="text-3xl font-extrabold" style="color:var(--negative);" id="d-neg">—</p>
            <p class="text-xs mt-1 font-semibold" style="color:var(--negative);" id="d-neg-pct">—</p>
        </div>
        <div class="card p-5" style="border-top:3px solid var(--neutral);">
            <p class="text-xs font-bold uppercase tracking-wide mb-1" style="color:var(--text-secondary);">중립 종목</p>
            <p class="text-3xl font-extrabold" style="color:var(--neutral);" id="d-neu">—</p>
            <p class="text-xs mt-1 font-semibold" style="color:var(--neutral);" id="d-neu-pct">—</p>
        </div>
    </div>

    <%-- ===== 차트 영역 ===== --%>
    <div style="display:grid; grid-template-columns:2fr 1fr; gap:12px; margin-bottom:1.5rem;">

        <div class="card p-6">
            <p class="text-sm font-bold uppercase tracking-wide mb-5" style="color:var(--text-secondary);">
                📈 종목별 감성 점수
            </p>
            <div style="height:240px;"><canvas id="barChart"></canvas></div>
            <div class="flex gap-4 mt-4" style="font-size:12px; color:var(--text-secondary);">
                <span><span style="display:inline-block;width:10px;height:10px;border-radius:2px;
                    background:var(--positive);margin-right:4px;vertical-align:middle;"></span>긍정</span>
                <span><span style="display:inline-block;width:10px;height:10px;border-radius:2px;
                    background:var(--negative);margin-right:4px;vertical-align:middle;"></span>부정</span>
                <span><span style="display:inline-block;width:10px;height:10px;border-radius:2px;
                    background:var(--neutral);margin-right:4px;vertical-align:middle;"></span>중립</span>
            </div>
        </div>

        <div class="card p-6">
            <p class="text-sm font-bold uppercase tracking-wide mb-5" style="color:var(--text-secondary);">
                🥧 오늘 감성 분포
            </p>
            <div style="height:180px;"><canvas id="donutChart"></canvas></div>
            <div id="donutLegend" class="mt-4" style="font-size:12px; color:var(--text-secondary);"></div>
        </div>
    </div>

    <%-- ===== 종목별 상세 카드 ===== --%>
    <p class="text-sm font-bold uppercase tracking-wide mb-3" style="color:var(--text-secondary);">
        🔍 종목별 상세 분석
    </p>

    <%-- 로딩 스켈레톤 --%>
    <div id="skeleton" style="display:grid; grid-template-columns:repeat(3,1fr); gap:12px;">
        <c:forEach begin="1" end="6">
            <div class="card p-5" style="animation:pulse 1.5s ease-in-out infinite;">
                <div style="height:14px;background:#f3f4f6;border-radius:6px;width:60%;margin-bottom:10px;"></div>
                <div style="height:28px;background:#f3f4f6;border-radius:6px;width:45%;margin-bottom:14px;"></div>
                <div style="height:8px;background:#f3f4f6;border-radius:4px;width:100%;margin-bottom:8px;"></div>
                <div style="height:12px;background:#f3f4f6;border-radius:6px;width:80%;"></div>
            </div>
        </c:forEach>
    </div>

    <%-- 종목 카드 컨테이너 --%>
    <div id="stockCards" style="display:none; grid-template-columns:repeat(3,1fr); gap:12px;"></div>

    <%-- 연결 실패 --%>
    <div id="errorMsg" style="display:none;" class="card p-10 text-center">
        <p style="font-size:2.5rem; margin-bottom:12px;">⚠️</p>
        <p class="font-bold mb-2" style="color:var(--text-primary);">Python 서버에 연결할 수 없습니다.</p>
        <p class="text-sm mb-5" style="color:var(--text-secondary);">
            <code style="background:#f3f4f6;padding:2px 8px;border-radius:4px;font-size:0.8rem;">python main.py</code>
            명령으로 서버를 먼저 실행해주세요.
        </p>
        <button onclick="loadDashboard()" class="btn-primary px-6 py-2.5 text-sm">다시 시도</button>
    </div>

</div>

<style>
    @keyframes pulse {
        0%, 100% { opacity: 1; }
        50%       { opacity: 0.45; }
    }
</style>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2/dist/chart.umd.min.js"></script>
<script>
const PYTHON   = 'http://localhost:8001';
const SYMBOLS  = ['005930','000660','005380','068270','086520','035720'];
const CTX_PATH = '${pageContext.request.contextPath}';

let barInst = null, donutInst = null;

function C_POS() { return '#ef4444'; }
function C_NEG() { return '#3b82f6'; }
function C_NEU() { return '#94a3b8'; }

function scoreColor(s) { return s > 0.1 ? C_POS() : s < -0.1 ? C_NEG() : C_NEU(); }
function scoreLabel(s) { return s > 0.1 ? '긍정' : s < -0.1 ? '부정' : '중립'; }
function scoreBg(s)    { return s > 0.1 ? '#fef2f2' : s < -0.1 ? '#eff6ff' : '#f3f4f6'; }
function pct(n, t)     { return t === 0 ? 0 : Math.round(n / t * 100); }
function colorDot(c)   {
    return '<span style="display:inline-block;width:10px;height:10px;border-radius:2px;' +
           'background:' + c + ';margin-right:4px;vertical-align:middle;"></span>';
}
function setBadge(text, bg, color, border) {
    var el = document.getElementById('livebadge');
    if (!el) return;
    el.textContent      = text;
    el.style.background = bg;
    el.style.color      = color;
    el.style.border     = '1px solid ' + border;
}

async function loadDashboard() {
    document.getElementById('skeleton').style.display   = 'grid';
    document.getElementById('stockCards').style.display = 'none';
    document.getElementById('errorMsg').style.display   = 'none';
    setBadge('분석 중...', '#fff7ed', '#c2410c', '#fed7aa');

    var results = [];
    await Promise.allSettled(
        SYMBOLS.map(function(sym) {
            return fetch(PYTHON + '/analyze?symbol=' + sym, { signal: AbortSignal.timeout(30000) })
                .then(function(r) { if (!r.ok) throw new Error(r.status); return r.json(); })
                .then(function(d) { results.push(d); })
                .catch(function(e) { console.warn('[' + sym + ']', e); });
        })
    );

    document.getElementById('skeleton').style.display = 'none';

    if (results.length === 0) {
        document.getElementById('errorMsg').style.display = 'block';
        setBadge('연결 실패', '#fef2f2', '#991b1b', '#fecaca');
        return;
    }

    var pos = results.filter(function(r) { return r.sentiment_score >  0.1; }).length;
    var neg = results.filter(function(r) { return r.sentiment_score < -0.1; }).length;
    var neu = results.length - pos - neg;
    var tot = results.length;

    document.getElementById('d-total').textContent   = tot;
    document.getElementById('d-pos').textContent     = pos;
    document.getElementById('d-pos-pct').textContent = '▲ ' + pct(pos, tot) + '%';
    document.getElementById('d-neg').textContent     = neg;
    document.getElementById('d-neg-pct').textContent = '▼ ' + pct(neg, tot) + '%';
    document.getElementById('d-neu').textContent     = neu;
    document.getElementById('d-neu-pct').textContent = '— ' + pct(neu, tot) + '%';
    setBadge('LIVE', '#f0fdf4', '#166534', '#bbf7d0');

    /* 바 차트 */
    var sorted = results.slice().sort(function(a, b) { return b.sentiment_score - a.sentiment_score; });
    if (barInst) barInst.destroy();
    barInst = new Chart(document.getElementById('barChart'), {
        type: 'bar',
        data: {
            labels: sorted.map(function(r) {
                return r.stock_name.length > 6 ? r.stock_name.slice(0,6) + '…' : r.stock_name;
            }),
            datasets: [{
                data: sorted.map(function(r) { return +r.sentiment_score.toFixed(3); }),
                backgroundColor: sorted.map(function(r) { return scoreColor(r.sentiment_score); }),
                borderRadius: 4,
                borderSkipped: false
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: { callbacks: { label: function(c) { return '감성 점수: ' + c.parsed.y; } } }
            },
            scales: {
                x: { grid: { display: false }, ticks: { color: '#9ca3af', font: { size: 11 } } },
                y: { min: -1, max: 1,
                     grid: { color: 'rgba(0,0,0,0.05)' },
                     ticks: { color: '#9ca3af', font: { size: 11 } } }
            }
        }
    });

    /* 도넛 */
    if (donutInst) donutInst.destroy();
    donutInst = new Chart(document.getElementById('donutChart'), {
        type: 'doughnut',
        data: {
            labels: ['긍정','부정','중립'],
            datasets: [{
                data: [pos, neg, neu],
                backgroundColor: [C_POS(), C_NEG(), C_NEU()],
                borderWidth: 0, hoverOffset: 4
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false, cutout: '68%',
            plugins: {
                legend: { display: false },
                tooltip: { callbacks: { label: function(c) { return c.label + ': ' + pct(c.parsed, tot) + '%'; } } }
            }
        }
    });
    document.getElementById('donutLegend').innerHTML =
        colorDot(C_POS()) + '긍정 ' + pct(pos,tot) + '%&nbsp;&nbsp;' +
        colorDot(C_NEG()) + '부정 ' + pct(neg,tot) + '%&nbsp;&nbsp;' +
        colorDot(C_NEU()) + '중립 ' + pct(neu,tot) + '%';

    /* 종목 카드 */
    var container = document.getElementById('stockCards');
    container.innerHTML = '';
    results.forEach(function(r) {
        var s     = r.sentiment_score;
        var color = scoreColor(s);
        var label = scoreLabel(s);
        var bg    = scoreBg(s);
        var sign  = s > 0 ? '+' : '';
        var barW  = Math.round((s + 1) / 2 * 100);

        var card = document.createElement('div');
        card.className = 'card p-5';
        card.style.cssText = 'cursor:pointer;transition:box-shadow 0.2s,transform 0.15s;';
        card.onmouseenter = function() { card.style.boxShadow = '0 8px 24px rgba(0,0,0,0.1)'; card.style.transform = 'translateY(-2px)'; };
        card.onmouseleave = function() { card.style.boxShadow = ''; card.style.transform = ''; };
        card.onclick = function() { location.href = CTX_PATH + '/search?symbol=' + r.symbol; };
        card.innerHTML =
            '<div style="display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:10px;">' +
                '<div>' +
                    '<p style="font-weight:700;font-size:15px;color:var(--text-primary);">' + r.stock_name + '</p>' +
                    '<p style="font-size:11px;color:#9ca3af;margin-top:2px;">' + r.symbol + ' · ' + r.market + '</p>' +
                '</div>' +
                '<span style="font-size:11px;font-weight:700;padding:3px 10px;border-radius:20px;' +
                      'background:' + bg + ';color:' + color + ';border:1px solid ' + color + '33;white-space:nowrap;">' +
                    label +
                '</span>' +
            '</div>' +
            '<p style="font-size:26px;font-weight:800;color:var(--accent);letter-spacing:-0.5px;">' +
                Number(r.current_price).toLocaleString() +
                '<span style="font-size:14px;font-weight:500;color:var(--text-secondary);margin-left:2px;">원</span>' +
            '</p>' +
            '<div style="display:flex;align-items:center;gap:10px;margin-top:12px;">' +
                '<div style="flex:1;height:6px;background:#f3f4f6;border-radius:3px;overflow:hidden;">' +
                    '<div style="height:100%;width:' + barW + '%;background:' + color + ';border-radius:3px;transition:width 0.8s ease;"></div>' +
                '</div>' +
                '<span style="font-size:13px;font-weight:700;color:' + color + ';min-width:42px;text-align:right;">' +
                    sign + s.toFixed(2) +
                '</span>' +
            '</div>' +
            '<p style="font-size:11px;color:#9ca3af;margin-top:10px;line-height:1.6;' +
                'overflow:hidden;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;">' +
                r.summary +
            '</p>';
        container.appendChild(card);
    });
    container.style.display = 'grid';
}

window.addEventListener('DOMContentLoaded', loadDashboard);
</script>

<jsp:include page="/common/footer.jsp" />
