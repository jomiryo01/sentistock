<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="layout_top.jsp" />

<div class="view-header">
    <div class="flex items-center gap-2 mb-3">
        <c:if test="${not empty post.symbol}">
            <span class="bg-accent text-white px-3 py-1 rounded-full text-xs font-bold">${post.symbol}</span>
        </c:if>
        <span class="text-gray-400 text-sm">?êÏú† Í≤åÏãú??/span>
    </div>
    <h1 class="title">${post.title}</h1>
    <div class="view-info">
        <div class="flex items-center gap-4">
            <span class="font-bold text-gray-700">?ë§ ${post.userName}</span>
            <span class="text-gray-300">|</span>
            <span>?ìÖ <fmt:formatDate value="${post.regdate}" pattern="yyyy.MM.dd HH:mm"/></span>
        </div>
        <div class="flex items-center gap-4">
            <span>Ï°∞Ìöå 123</span>
            <span>?ìÍ? 0</span>
        </div>
    </div>
</div>

<div class="view-content">
    ${post.content}
</div>

<div class="btn-group">
    <a href="${pageContext.request.contextPath}/board/list" class="btn-outline px-6 py-2 text-sm">Î™©Î°ù?ºÎ°ú</a>
    <c:if test="${not empty sessionScope.user && sessionScope.user.id == post.userId}">
        <div class="ml-auto flex gap-2">
            <a href="${pageContext.request.contextPath}/board/edit?postId=${post.postId}" class="bg-gray-100 text-gray-600 px-6 py-2 rounded-lg text-sm hover:bg-gray-200">?òÏ†ï</a>
            <a href="${pageContext.request.contextPath}/board/delete?postId=${post.postId}" 
               class="bg-red-50 text-red-500 px-6 py-2 rounded-lg text-sm hover:bg-red-100"
               onclick="return confirm('?ïÎßê ??†ú?òÏãúÍ≤†Ïäµ?àÍπå?')">??†ú</a>
        </div>
    </c:if>
</div>

<jsp:include page="layout_bottom.jsp" />
