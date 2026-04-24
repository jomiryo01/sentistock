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
<title>회원가입 — Sentistock</title>

<div class="main-content max-w-md mx-auto px-4 py-16">
    <div class="card p-8">
        <div class="text-center mb-8">
            <div style="font-size:2.5rem; margin-bottom:0.5rem;">🚀</div>
            <h1 class="text-2xl font-bold">회원가입</h1>
            <p style="color:var(--text-secondary); font-size:0.9rem; margin-top:4px;">
                무료로 가입하고 관심 종목을 관리하세요
            </p>
        </div>

        <c:if test="${not empty errorMsg}">
            <div class="mb-4 p-3 rounded-lg text-sm text-center" style="background:rgba(248,113,113,0.15); color:#F87171;">
                ⚠️ ${errorMsg}
            </div>
        </c:if>

        <form action="${pageContext.request.contextPath}/user?action=register" method="post" class="space-y-4"
              onsubmit="return validateForm()">
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">이름</label>
                <input type="text" name="name" id="regName" required maxlength="20"
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="이름을 입력하세요">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">이메일</label>
                <input type="email" name="email" id="regEmail" required
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="example@email.com">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">비밀번호</label>
                <input type="password" name="password" id="regPw" required minlength="4"
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="4자 이상 입력하세요">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1.5" style="color:var(--text-secondary);">비밀번호 확인</label>
                <input type="password" id="regPwConfirm" required
                       class="search-input w-full px-4 py-3 text-sm"
                       placeholder="비밀번호를 다시 입력하세요">
                <p id="pwError" class="text-xs mt-1" style="color:#F87171; display:none;">비밀번호가 일치하지 않습니다.</p>
            </div>
            <button type="submit" class="btn-primary w-full py-3 text-sm mt-2">가입하기</button>
        </form>

        <p class="text-center mt-6 text-sm" style="color:var(--text-secondary);">
            이미 계정이 있으신가요?
            <a href="${pageContext.request.contextPath}/user?action=login"
               style="color:var(--accent); font-weight:600;">로그인</a>
        </p>
    </div>
</div>

<script>
function validateForm() {
    const pw = document.getElementById('regPw').value;
    const confirm = document.getElementById('regPwConfirm').value;
    if (pw !== confirm) {
        document.getElementById('pwError').style.display = 'block';
        return false;
    }
    return true;
}
document.getElementById('regPwConfirm').addEventListener('input', function() {
    const pw = document.getElementById('regPw').value;
    const err = document.getElementById('pwError');
    err.style.display = (this.value && this.value !== pw) ? 'block' : 'none';
});
</script>

<jsp:include page="/common/footer.jsp" />
