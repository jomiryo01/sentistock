<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- ?òÏù¥ÏßÄ ?Ä?¥Ì????§ÎçîÎ≥¥Îã§ Î®ºÏ? ?§Ï†ï --%>
<% request.setAttribute("pageTitle", "Í¥Ä??Ï¢ÖÎ™© ??Sentistock"); %>
<jsp:include page="/common/header.jsp" />

<div class="main-content max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-10">
    <div class="flex items-center justify-between mb-8">
        <h1 class="text-2xl font-bold">‚≠?Í¥Ä??Ï¢ÖÎ™©</h1>
        <a href="${pageContext.request.contextPath}/"
           class="btn-primary text-sm px-4 py-2">+ Ï¢ÖÎ™© Ï∂îÍ?</a>
    </div>

    <c:choose>
        <c:when test="${empty watchlist}">
            <div class="card p-16 text-center">
                <div style="font-size:3rem; margin-bottom:1rem;">?ì≠</div>
                <p class="text-lg font-semibold mb-2">Í¥Ä??Ï¢ÖÎ™©???ÜÏäµ?àÎã§</p>
                <p style="color:var(--text-secondary); font-size:0.9rem; margin-bottom:1.5rem;">
                    ?Ä?úÎ≥¥?úÏóê??Ï¢ÖÎ™©??Í≤Ä?âÌïòÍ≥?Í¥Ä??Ï¢ÖÎ™©??Ï∂îÍ??¥Î≥¥?∏Ïöî!
                </p>
                <a href="${pageContext.request.contextPath}/" class="btn-primary inline-block px-6 py-2.5 text-sm">
                    Ï¢ÖÎ™© Í≤Ä?âÌïò??Í∞ÄÍ∏?
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card overflow-hidden">
                <table class="w-full">
                    <thead>
                        <tr style="border-bottom:1px solid var(--border);">
                            <th class="px-6 py-4 text-left section-title">Ï¢ÖÎ™©Î™?/th>
                            <th class="px-6 py-4 text-right section-title">Îß§ÏûÖÍ∞Ä</th>
                            <th class="px-6 py-4 text-right section-title">?ÑÏû¨Í∞Ä</th>
                            <th class="px-6 py-4 text-right section-title">?òÏùµÎ•?/th>
                            <th class="px-6 py-4 text-right section-title">?±Î°ù??/th>
                            <th class="px-6 py-4 text-center section-title">Í¥ÄÎ¶?/th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="item" items="${watchlist}">
                        <tr style="border-bottom:1px solid var(--border);" class="hover:bg-[color:var(--bg-tertiary)] transition-colors">
                            <td class="px-6 py-4">
                                <a href="${pageContext.request.contextPath}/search?symbol=${item.symbol}"
                                   class="font-semibold hover:text-[color:var(--accent)] transition-colors">
                                    ${item.stockName}
                                </a>
                                <span class="tag ml-2">${item.symbol}</span>
                            </td>
                            <td class="px-6 py-4 text-right" style="color:var(--text-secondary);">
                                <fmt:formatNumber value="${item.buyPrice}" pattern="#,##0"/>??
                            </td>
                            <td class="px-6 py-4 text-right font-semibold">
                                <fmt:formatNumber value="${item.currentPrice}" pattern="#,##0"/>??
                            </td>
                            <td class="px-6 py-4 text-right font-bold">
                                <span class="${item.profit ? 'positive' : 'negative'}">
                                    ${item.profit ? '?? : '??}
                                    <fmt:formatNumber value="${item.profitRate}" pattern="0.00"/>%
                                </span>
                            </td>
                            <td class="px-6 py-4 text-right" style="color:var(--text-secondary); font-size:0.8rem;">
                                <fmt:formatDate value="${item.addedAt}" pattern="MM/dd"/>
                            </td>
                            <td class="px-6 py-4 text-center">
                                <a href="${pageContext.request.contextPath}/watchlist/remove?symbol=${item.symbol}"
                                   class="btn-outline text-xs px-3 py-1"
                                   onclick="return confirm('Í¥Ä??Ï¢ÖÎ™©?êÏÑú ??†ú?òÏãúÍ≤†Ïäµ?àÍπå?')">??†ú</a>
                            </td>
                        </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <!-- ?îÏïΩ ?µÍ≥Ñ -->
            <div class="grid grid-cols-3 gap-4 mt-6">
                <div class="card p-4 text-center">
                    <p class="section-title mb-1">Î≥¥Ïú† Ï¢ÖÎ™© ??/p>
                    <p class="text-2xl font-bold" style="color:var(--accent);">${watchlist.size()}Í∞?/p>
                </div>
                <div class="card p-4 text-center">
                    <p class="section-title mb-1">?òÏùµ Ï¢ÖÎ™©</p>
                    <p class="text-2xl font-bold positive">
                        <c:set var="profitCount" value="0"/>
                        <c:forEach var="i" items="${watchlist}">
                            <c:if test="${i.profit}"><c:set var="profitCount" value="${profitCount+1}"/></c:if>
                        </c:forEach>
                        ${profitCount}Í∞?
                    </p>
                </div>
                <div class="card p-4 text-center">
                    <p class="section-title mb-1">?êÏã§ Ï¢ÖÎ™©</p>
                    <p class="text-2xl font-bold negative">${watchlist.size() - profitCount}Í∞?/p>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/common/footer.jsp" />
