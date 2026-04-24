<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    if (request.getAttribute("trendingStocks") == null) {
        try {
            request.setAttribute("trendingStocks",
                new com.sentistock.model.dao.SearchLogDAO().getTopSymbols(5));
        } catch(Exception e) {}
    }
%>
<jsp:include page="/common/header.jsp" />
<title>로그인 — Sentistock</title>

<div class="main-content max-w-md mx-auto px-4 py-16">
    <div class="card p-8">
        <div class="text-center mb-8">
            <div style="font-size:2.5rem; margin-bottom:0.5rem;">📈</div>
            <h1 class="text-2xl font-bold">로그인</h1>
            <p style="color:var(--text-secondary); font-size:0.9rem; margin-top:4px;">
                Sentistock에 오신 것을 환영합니다
            </p>
        </div>

        <c:if test="${param.registered == '1'}">
            <div class="mb-4 p-3 rounded-lg text-sm text-center" style="background:rgba(45,212,191,0.15); color:var(--accent);">
                ✅ 회원가입이 완료됐습니다! 로그인해주세요.
            </div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="mb-4 p-3 rounded-lg text-sm text-center" style="background:rgba(248,113,113,0.15); color:#F87171;">
                ⚠️ ${errorMsg}
            </div>
        </c:if>

        <form action="${pageContext.request.contextPath}/user?action=login" method="post" class="space-y-4">
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">이메일</label>
                <input type="email" name="email" id="loginEmail" required
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="example@email.com">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">비밀번호</label>
                <input type="password" name="password" id="loginPassword" required
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="비밀번호를 입력하세요">
            </div>
            <button type="submit" class="btn-primary w-full py-3 text-sm mt-2">로그인</button>
        </form>

        <p class="text-center mt-6 text-sm" style="color:var(--text-secondary);">
            아직 계정이 없으신가요?
            <a href="${pageContext.request.contextPath}/user?action=register"
               style="color:var(--accent); font-weight:600;">회원가입</a>
        </p>
    </div>
</div>

<jsp:include page="/common/footer.jsp" />
