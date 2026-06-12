<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<jsp:include page="layout_top.jsp" />

<div class="view-header">
    <div class="flex items-center gap-2 mb-3">
        <c:if test="${not empty post.symbol}">
            <span class="bg-accent text-white px-3 py-1 rounded-full text-xs font-bold">${post.symbol}</span>
        </c:if>
        <span class="text-gray-400 text-sm">자유 게시판</span>
    </div>
    <h1 class="title">${post.title}</h1>
    <div class="view-info">
        <div class="flex items-center gap-4">
            <span class="font-bold text-gray-700">👤 ${post.userName}</span>
            <span class="text-gray-300">|</span>
            <span>📅 <fmt:formatDate value="${post.regdate}" pattern="yyyy.MM.dd HH:mm"/></span>
        </div>
        <div class="flex items-center gap-4">
            <span>👁 조회 ${post.viewCount}</span>
            <span>댓글 ${fn:length(comments)}</span>
        </div>
    </div>
</div>

<div class="view-content">
    ${post.content}
</div>

<div class="comment-section" style="margin-top:30px; padding:24px; background:#fff; border:1px solid #e5e7eb; border-radius:16px;">
    <h3 style="font-size:18px; font-weight:800; margin-bottom:16px;">
        💬 댓글 <span style="color:#fd6f22;">${fn:length(comments)}</span>
    </h3>

    <c:choose>
        <c:when test="${not empty comments}">
            <c:forEach var="comment" items="${comments}">
                <div style="padding:14px 0; border-bottom:1px solid #f1f5f9;">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
                        <span style="font-weight:700; color:#111827;">${comment.userName}</span>
                        <div style="display:flex; align-items:center; gap:10px;">
                            <span style="font-size:12px; color:#9ca3af;">
                                <fmt:formatDate value="${comment.createdAt}" pattern="yyyy.MM.dd HH:mm"/>
                            </span>

                            <c:if test="${not empty sessionScope.user && sessionScope.user.id == comment.userId}">
                                <form action="${pageContext.request.contextPath}/comment" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="commentId" value="${comment.id}">
                                    <input type="hidden" name="postId" value="${post.postId}">
                                    <button type="submit"
                                            onclick="return confirm('댓글을 삭제하시겠습니까?')"
                                            style="font-size:11px; color:#ef4444; font-weight:700;">
                                        삭제
                                    </button>
                                </form>
                            </c:if>
                        </div>
                    </div>
                    <div style="font-size:14px; color:#374151; line-height:1.7;">
                        ${comment.content}
                    </div>
                </div>
            </c:forEach>
        </c:when>
        <c:otherwise>
            <p style="color:#9ca3af; font-size:14px; padding:12px 0;">아직 댓글이 없습니다.</p>
        </c:otherwise>
    </c:choose>

    <c:choose>
        <c:when test="${not empty sessionScope.user}">
            <form action="${pageContext.request.contextPath}/comment" method="post" style="margin-top:18px;">
                <input type="hidden" name="postId" value="${post.postId}">
                <textarea name="content"
                          required
                          placeholder="댓글을 입력하세요."
                          style="width:100%; min-height:90px; padding:12px; border:1px solid #e5e7eb; border-radius:12px; resize:vertical; font-size:14px;"></textarea>
                <div style="text-align:right; margin-top:10px;">
                    <button type="submit"
                            style="background:#fd6f22; color:white; padding:10px 18px; border-radius:10px; font-weight:700; font-size:14px;">
                        댓글 작성
                    </button>
                </div>
            </form>
        </c:when>
        <c:otherwise>
            <p style="margin-top:18px; color:#9ca3af; font-size:14px;">
                댓글을 작성하려면 로그인이 필요합니다.
            </p>
        </c:otherwise>
    </c:choose>
</div>

<div class="btn-group">
    <a href="${pageContext.request.contextPath}/board?action=list" class="btn-outline px-6 py-2 text-sm">목록으로</a>
    <c:if test="${not empty sessionScope.user && sessionScope.user.id == post.userId}">
        <div class="ml-auto flex gap-2">
            <a href="${pageContext.request.contextPath}/board?action=edit&postId=${post.postId}" class="bg-gray-100 text-gray-600 px-6 py-2 rounded-lg text-sm hover:bg-gray-200">수정</a>
            <a href="${pageContext.request.contextPath}/board?action=delete&postId=${post.postId}" 
               class="bg-red-50 text-red-500 px-6 py-2 rounded-lg text-sm hover:bg-red-100"
               onclick="return confirm('정말 삭제하시겠습니까?')">삭제</a>
        </div>
    </c:if>
</div>

<jsp:include page="layout_bottom.jsp" />
