<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    if (request.getAttribute("trendingStocks") == null) {
        try { request.setAttribute("trendingStocks",
            new com.sentistock.model.dao.SearchLogDAO().getTopSymbols(5)); } catch(Exception e) {}
    }
%>
<jsp:include page="/common/header.jsp" />
<title>글 ?�정 ??Sentistock</title>

<div class="main-content max-w-3xl mx-auto px-4 sm:px-6 py-10">
    <div class="mb-4">
        <a href="${pageContext.request.contextPath}/board/view?postId=${post.postId}"
           style="color:var(--text-secondary); font-size:0.9rem;">??게시글�?/a>
    </div>

    <div class="card p-8">
        <h1 class="text-xl font-bold mb-6">?�️ 게시글 ?�정</h1>

        <form action="${pageContext.request.contextPath}/board/edit" method="post" class="space-y-5">
            <input type="hidden" name="postId" value="${post.postId}">
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">관??종목 코드</label>
                <input type="text" name="symbol"
                       class="search-input w-full px-4 py-3 text-sm"
                       value="${post.symbol}" maxlength="10"
                       placeholder="?? 005930">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">?�목 *</label>
                <input type="text" name="title" required maxlength="200"
                       class="search-input w-full px-4 py-3 text-sm"
                       value="${post.title}">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">?�용 *</label>
                <textarea name="content" required rows="10"
                          class="search-input w-full px-4 py-3 text-sm resize-y"
                          style="min-height:200px;">${post.content}</textarea>
            </div>
            <div class="flex gap-3">
                <button type="submit" class="btn-primary px-6 py-2.5 text-sm">?�정 ?�료</button>
                <a href="${pageContext.request.contextPath}/board/view?postId=${post.postId}"
                   class="btn-outline px-6 py-2.5 text-sm">취소</a>
            </div>
        </form>
    </div>
</div>

<jsp:include page="/common/footer.jsp" />
