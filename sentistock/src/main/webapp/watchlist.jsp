<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- 페이지 타이틀을 헤더보다 먼저 설정 --%>
<% request.setAttribute("pageTitle", "관심 종목 — Sentistock"); %>

<jsp:include page="/common/header.jsp" />
<title>관심 종목 — Sentistock</title>

<div class="main-content max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-10">
    <div class="flex items-center justify-between mb-8">
        <h1 class="text-2xl font-bold">⭐ 관심 종목</h1>
        <a href="${pageContext.request.contextPath}/"
           class="btn-primary text-sm px-4 py-2">+ 종목 추가</a>
    </div>

    <c:choose>
        <c:when test="${empty watchlist}">
            <div class="card p-16 text-center">
                <div style="font-size:3rem; margin-bottom:1rem;">📭</div>
                <p class="text-lg font-semibold mb-2">관심 종목이 없습니다</p>
                <p style="color:var(--text-secondary); font-size:0.9rem; margin-bottom:1.5rem;">
                    대시보드에서 종목을 검색하고 관심 종목에 추가해보세요!
                </p>
                <a href="${pageContext.request.contextPath}/" class="btn-primary inline-block px-6 py-2.5 text-sm">
                    종목 검색하러 가기
                </a>
            </div>
        </c:when>

        <c:otherwise>
            <div class="card overflow-hidden">
                <table class="w-full">
                    <thead>
                        <tr style="border-bottom:1px solid var(--border);">
                            <th class="px-6 py-4 text-left section-title">종목명</th>
                            <th class="px-6 py-4 text-right section-title">매입가</th>
                            <th class="px-6 py-4 text-right section-title">현재가</th>
                            <th class="px-6 py-4 text-right section-title">수익률</th>
                            <th class="px-6 py-4 text-right section-title">등록일</th>
                            <th class="px-6 py-4 text-center section-title">관리</th>
                        </tr>
                    </thead>

                    <tbody>
                        <c:forEach var="item" items="${watchlist}">
                            <tr style="border-bottom:1px solid var(--border);"
                                class="hover:bg-[color:var(--bg-tertiary)] transition-colors">
                                <td class="px-6 py-4">
                                    <a href="${pageContext.request.contextPath}/search?symbol=${item.symbol}"
                                       class="font-semibold hover:text-[color:var(--accent)] transition-colors">
                                        ${item.stockName}
                                        </a>
                                        <span style="color:#6b7280; margin-left:8px; font-size:13px;">
                                            ${item.symbol}
                                        </span>
                                </td>

                                <td class="px-6 py-4 text-right" style="color:var(--text-secondary);">
                                    <fmt:formatNumber value="${item.buyPrice}" pattern="#,##0"/>원
                                </td>

                                <td class="px-6 py-4 text-right font-semibold">
                                    <span class="watch-price" data-symbol="${item.symbol}">
                                        <fmt:formatNumber value="${item.currentPrice}" pattern="#,##0"/>
                                    </span>원
                                </td>

                                <td class="px-6 py-4 text-right font-bold">
                                    <span class="watch-profit ${item.profit ? 'profit' : 'loss'}"
                                          data-symbol="${item.symbol}"
                                          data-buy-price="${item.buyPrice}">
                                        ${item.profit ? '▲' : '▼'}
                                        <fmt:formatNumber value="${item.profitRate}" pattern="0.00"/>%
                                    </span>
                                </td>

                                <td class="px-6 py-4 text-right" style="color:var(--text-secondary); font-size:0.8rem;">
                                    <fmt:formatDate value="${item.addedAt}" pattern="MM/dd"/>
                                </td>

                                <td class="px-6 py-4 text-center">
                                    <a href="${pageContext.request.contextPath}/watchlist/remove?symbol=${item.symbol}"
                                       class="btn-outline text-xs px-3 py-1"
                                       onclick="return confirm('관심 종목에서 삭제하시겠습니까?')">삭제</a>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <!-- 요약 통계 -->
            <div class="grid grid-cols-3 gap-4 mt-6">
                <div class="card p-4 text-center">
                    <p class="section-title mb-1">보유 종목 수</p>
                    <p class="text-2xl font-bold" style="color:var(--accent);">${watchlist.size()}개</p>
                </div>

                <div class="card p-4 text-center">
                    <p class="section-title mb-1">수익 종목</p>
                    <p class="text-2xl font-bold positive">
                        <c:set var="profitCount" value="0"/>
                        <c:forEach var="i" items="${watchlist}">
                            <c:if test="${i.profit}">
                                <c:set var="profitCount" value="${profitCount + 1}"/>
                            </c:if>
                        </c:forEach>
                        ${profitCount}개
                    </p>
                </div>

                <div class="card p-4 text-center">
                    <p class="section-title mb-1">손실 종목</p>
                    <p class="text-2xl font-bold negative">${watchlist.size() - profitCount}개</p>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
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

            const profitEl = document.querySelector('.watch-profit[data-symbol="' + symbol + '"]');

            if (profitEl) {
                const buyPrice = Number(profitEl.dataset.buyPrice);

                if (buyPrice > 0) {
                    const profitRate = ((currentPrice - buyPrice) / buyPrice) * 100;
                    const sign = profitRate >= 0 ? '▲ ' : '▼ ';

                    profitEl.textContent = sign + profitRate.toFixed(2) + '%';

                    profitEl.classList.remove('positive', 'negative');

                    if (profitRate >= 0) {
                        profitEl.classList.add('positive');
                    } else {
                        profitEl.classList.add('negative');
                    }
                }
            }

            console.log('관심목록 현재가 갱신:', symbol, currentPrice);

        } catch (e) {
            console.error('관심목록 현재가 갱신 실패:', symbol, e);
        }
    }
}

window.addEventListener('DOMContentLoaded', () => {
    refreshWatchlistPrices();
    setInterval(refreshWatchlistPrices, 3000);
});
</script>

<jsp:include page="/common/footer.jsp" />