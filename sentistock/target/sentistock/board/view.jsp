<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    if (request.getAttribute("trendingStocks") == null) {
        try { request.setAttribute("trendingStocks",
            new com.sentistock.model.dao.SearchLogDAO().getTopSymbols(5)); } catch(Exception e) {}
    }
%>
<jsp:include page="/common/header.jsp" />
<title>${post.title} — Sentistock</title>

<div class="main-content max-w-3xl mx-auto px-4 sm:px-6 py-10">
    <div class="mb-4">
        <a href="${pageContext.request.contextPath}/board/list"
           style="color:var(--text-secondary); font-size:0.9rem;">← 목록으로</a>
    </div>

    <div class="card p-8">
        <!-- 제목 및 메타 -->
        <div style="border-bottom:1px solid var(--border); padding-bottom:1.5rem; margin-bottom:1.5rem;">
            <c:if test="${not empty post.symbol}">
                <a href="${pageContext.request.contextPath}/search?symbol=${post.symbol}"
                   class="tag tag-accent inline-block mb-2">${post.symbol}</a>
            </c:if>
            <h1 class="text-2xl font-bold mb-3">${post.title}</h1>
            <div class="flex items-center justify-between flex-wrap gap-2">
                <span style="color:var(--text-secondary); font-size:0.85rem;">
                    ✍️ <strong style="color:var(--text-primary);">${post.userName}</strong> &nbsp;|&nbsp;
                    <fmt:formatDate value="${post.regdate}" pattern="yyyy년 MM월 dd일 HH:mm"/>
                </span>

                <!-- 본인 글이면 수정/삭제 버튼 -->
                <c:if test="${not empty sessionScope.user && sessionScope.user.id == post.userId}">
                <div class="flex gap-2">
                    <a href="${pageContext.request.contextPath}/board/edit?postId=${post.postId}"
                       class="btn-outline text-xs px-3 py-1.5">수정</a>
                    <a href="${pageContext.request.contextPath}/board/delete?postId=${post.postId}"
                       class="text-xs px-3 py-1.5 rounded-lg"
                       style="background:rgba(248,113,113,0.15); color:#F87171; border:1.5px solid #F87171;"
                       onclick="return confirm('정말 삭제하시겠습니까?')">삭제</a>
                </div>
                </c:if>
            </div>
        </div>

        <!-- 본문 -->
        <div class="text-sm leading-loose" style="color:var(--text-primary); white-space:pre-wrap;">${post.content}</div>
    </div>

    <!-- 같은 종목 다른 글 -->
    <c:if test="${not empty post.symbol}">
    <div class="mt-4 text-right">
        <a href="${pageContext.request.contextPath}/board/list?symbol=${post.symbol}"
           style="color:var(--accent); font-size:0.85rem;">
            ${post.symbol} 관련 게시글 더 보기 →
        </a>
    </div>
    </c:if>
</div>

<jsp:include page="/common/footer.jsp" />
