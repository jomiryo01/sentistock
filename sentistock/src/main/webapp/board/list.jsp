<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/common/header.jsp" />
<title>?†Î°† Í≤åÏãú????Sentistock</title>

<div class="main-content max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-10">
    <div class="flex items-center justify-between mb-6">
        <div>
            <h1 class="text-2xl font-bold">?í¨ Ï¢ÖÎ™© ?†Î°† Í≤åÏãú??/h1>
            <c:if test="${not empty filterSymbol}">
                <span class="tag tag-accent mt-1 inline-block">${filterSymbol} Í≤åÏãúÎ¨ºÎßå Î≥¥Í∏∞</span>
                <a href="${pageContext.request.contextPath}/board/list"
                   style="color:var(--text-secondary); font-size:0.8rem; margin-left:8px;">?ÑÏ≤¥ Î≥¥Í∏∞</a>
            </c:if>
        </div>
        <c:if test="${not empty sessionScope.user}">
            <a href="${pageContext.request.contextPath}/board/write"
               class="btn-primary text-sm px-4 py-2">?çÔ∏è Í∏Ä?∞Í∏∞</a>
        </c:if>
    </div>

    <div class="card overflow-hidden mb-6">
        <c:choose>
            <c:when test="${empty posts}">
                <div class="p-16 text-center" style="color:var(--text-secondary);">
                    <div style="font-size:2.5rem; margin-bottom:1rem;">?ìù</div>
                    <p>?ÑÏßÅ Í≤åÏãúÍ∏Ä???ÜÏäµ?àÎã§. Ï≤?Î≤àÏß∏Î°?Í∏Ä???ëÏÑ±?¥Î≥¥?∏Ïöî!</p>
                </div>
            </c:when>
            <c:otherwise>
                <table class="w-full">
                    <thead>
                        <tr style="border-bottom:1px solid var(--border);">
                            <th class="px-6 py-3 text-left section-title w-12">#</th>
                            <th class="px-6 py-3 text-left section-title">?úÎ™©</th>
                            <th class="px-6 py-3 text-center section-title w-24">Ï¢ÖÎ™©</th>
                            <th class="px-6 py-3 text-center section-title w-24">?ëÏÑ±??/th>
                            <th class="px-6 py-3 text-right section-title w-28">?†Ïßú</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="post" items="${posts}">
                        <tr style="border-bottom:1px solid var(--border);"
                            class="hover:bg-[color:var(--bg-tertiary)] transition-colors cursor-pointer"
                            onclick="location.href='${pageContext.request.contextPath}/board/view?postId=${post.postId}'">
                            <td class="px-6 py-4 text-sm" style="color:var(--text-secondary);">
                                ${post.postId}
                            </td>
                            <td class="px-6 py-4">
                                <span class="font-medium hover:text-[color:var(--accent)]">${post.title}</span>
                            </td>
                            <td class="px-6 py-4 text-center">
                                <c:if test="${not empty post.symbol}">
                                    <span class="tag tag-accent">${post.symbol}</span>
                                </c:if>
                            </td>
                            <td class="px-6 py-4 text-center text-sm" style="color:var(--text-secondary);">
                                ${post.userName}
                            </td>
                            <td class="px-6 py-4 text-right text-sm" style="color:var(--text-secondary);">
                                <fmt:formatDate value="${post.regdate}" pattern="MM/dd HH:mm"/>
                            </td>
                        </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- ?òÏù¥Ïß?-->
    <c:if test="${totalPages > 1}">
    <div class="flex justify-center gap-2">
        <c:forEach begin="1" end="${totalPages}" var="i">
            <a href="?page=${i}<c:if test="${not empty filterSymbol}">&symbol=${filterSymbol}</c:if>"
               class="${i == currentPage ? 'btn-primary' : 'btn-outline'} px-3 py-1.5 text-sm">
                ${i}
            </a>
        </c:forEach>
    </div>
    </c:if>
</div>

<jsp:include page="/common/footer.jsp" />
