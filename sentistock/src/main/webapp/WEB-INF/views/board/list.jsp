<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="layout_top.jsp" />

<div class="list-header mb-6">
    <h2 class="text-2xl font-extrabold flex items-center gap-3">
        <c:choose>
            <c:when test="${not empty searchKeyword}">
                🔍 '${searchKeyword}' 검색 결과
            </c:when>
            <c:when test="${not empty filterSymbol}">
                📈 ${filterSymbol} 토론방
            </c:when>
            <c:otherwise>
                📋 전체글 보기
            </c:otherwise>
        </c:choose>
    </h2>
    <p class="text-gray-400 text-sm mt-1">총 ${totalPages * 10}개의 게시글이 있습니다.</p>
</div>

<c:choose>
    <c:when test="${empty posts}">
        <div class="py-24 text-center">
            <div class="text-5xl mb-4">📭</div>
            <p class="text-gray-500 font-medium">검색 결과가 없거나 게시글이 존재하지 않습니다.</p>
            <a href="${pageContext.request.contextPath}/board?action=list" class="text-accent hover:underline mt-2 inline-block text-sm">전체글로 돌아가기</a>
        </div>
    </c:when>
    <c:otherwise>
        <table class="post-table">
            <thead>
                <tr>
                    <th style="width: 80px; text-align: center;">번호</th>
                    <th>제목</th>
                    <th style="width: 120px; text-align: center;">작성자</th>
                    <th style="width: 100px; text-align: right;">날짜</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="post" items="${posts}" varStatus="st">
                    <tr>
                        <td style="text-align: center; color: #bbb; font-size: 0.85rem;">${st.index + 1}</td>
                        <td>
                            <c:if test="${not empty post.symbol}">
                                <span class="post-symbol">${post.symbol}</span>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/board?action=view&postId=${post.postId}" class="post-title">${post.title}</a>

                            <c:if test="${post.commentCount > 0}">
                                <span style="margin-left:8px; color:#fd6f22; font-size:12px; font-weight:800;">
                                    💬 ${post.commentCount}
                                </span>
                            </c:if>
                        </td>
                        <td style="text-align: center; font-size: 0.9rem; color: #666;">
                            ${post.userName}
                        </td>
                        <td style="text-align: right; font-size: 0.85rem; color: #999;">
                            <fmt:formatDate value="${post.regdate}" pattern="yyyy.MM.dd"/>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>

        <!-- 페이징 -->
        <c:if test="${totalPages > 1}">
            <div class="flex justify-center items-center gap-1 mt-10">
                <c:forEach begin="1" end="${totalPages}" var="i">
                    <a href="?page=${i}<c:if test="${not empty filterSymbol}">&symbol=${filterSymbol}</c:if><c:if test="${not empty searchKeyword}">&keyword=${searchKeyword}</c:if>"
                       class="w-10 h-10 flex items-center justify-center rounded-lg text-sm transition-all
                       ${i == currentPage ? 'bg-accent text-white font-bold shadow-md' : 'bg-gray-50 text-gray-500 hover:bg-gray-100'}">
                        ${i}
                    </a>
                </c:forEach>
            </div>
        </c:if>
    </c:otherwise>
</c:choose>

<jsp:include page="layout_bottom.jsp" />
