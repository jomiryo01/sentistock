<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    if (request.getAttribute("trendingStocks") == null) {
        try { request.setAttribute("trendingStocks",
            new com.sentistock.model.dao.SearchLogDAO().getTopSymbols(5)); } catch(Exception e) {}
    }
%>
<jsp:include page="/common/header.jsp" />
<title>글쓰기 — Sentistock</title>

<div class="main-content max-w-3xl mx-auto px-4 sm:px-6 py-10">
    <div class="mb-4">
        <a href="${pageContext.request.contextPath}/board?action=list"
           style="color:var(--text-secondary); font-size:0.9rem;">← 목록으로</a>
    </div>

    <div class="card p-8">
        <h1 class="text-xl font-bold mb-6">✍️ 새 글 작성</h1>

        <c:if test="${not empty errorMsg}">
            <div class="mb-4 p-3 rounded-lg text-sm" style="background:rgba(248,113,113,0.15); color:#F87171;">
                ⚠️ ${errorMsg}
            </div>
        </c:if>

        <form action="${pageContext.request.contextPath}/board?action=write" method="post" class="space-y-5">
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">
                    관련 종목 코드 <span style="color:var(--text-secondary); font-weight:400;">(선택)</span>
                </label>
                <input type="text" name="symbol" id="writeSymbol"
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="예: 005930 (없으면 비워두세요)"
                       value="${param.symbol}"
                       maxlength="10">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">제목 *</label>
                <input type="text" name="title" id="writeTitle" required maxlength="200"
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="제목을 입력하세요">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">내용 *</label>
                <textarea name="content" id="writeContent" required rows="10"
                          class="search-input w-full px-4 py-3 text-sm resize-y"
                          placeholder="내용을 입력하세요" style="min-height:200px;"></textarea>
            </div>
            <div class="flex gap-3">
                <button type="submit" class="btn-primary px-6 py-2.5 text-sm">게시하기</button>
                <a href="${pageContext.request.contextPath}/board?action=list"
                   class="btn-outline px-6 py-2.5 text-sm">취소</a>
            </div>
        </form>
    </div>
</div>

<jsp:include page="/common/footer.jsp" />
