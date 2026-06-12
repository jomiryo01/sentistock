<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/common/header.jsp" />

<div style="max-width:1300px; margin:40px auto; padding:0 20px;">
    <h1 style="font-size:32px; font-weight:900; margin-bottom:8px;">관리자 대시보드</h1>
    <p style="color:#6b7280; margin-bottom:28px;">회원, 게시글, 댓글을 관리합니다.</p>

    <div style="display:grid; grid-template-columns:repeat(3, 1fr); gap:18px; margin-bottom:28px;">
        <div style="background:white; border:1px solid #e5e7eb; border-radius:18px; padding:24px;">
            <div style="font-size:14px; color:#6b7280;">전체 회원</div>
            <div style="font-size:34px; font-weight:900; color:#fd6f22;">${userCount}</div>
        </div>
        <div style="background:white; border:1px solid #e5e7eb; border-radius:18px; padding:24px;">
            <div style="font-size:14px; color:#6b7280;">게시글 수</div>
            <div style="font-size:34px; font-weight:900;">${postCount}</div>
        </div>
        <div style="background:white; border:1px solid #e5e7eb; border-radius:18px; padding:24px;">
            <div style="font-size:14px; color:#6b7280;">댓글 수</div>
            <div style="font-size:34px; font-weight:900;">${commentCount}</div>
        </div>
    </div>

    <section style="background:white; border:1px solid #e5e7eb; border-radius:18px; padding:24px; margin-bottom:28px;">
        <h2 style="font-size:20px; font-weight:900; margin-bottom:16px;">게시글 관리</h2>
        <table style="width:100%; border-collapse:collapse; font-size:13px;">
            <thead>
                <tr style="border-bottom:1px solid #e5e7eb; color:#6b7280;">
                    <th style="padding:10px;">ID</th>
                    <th style="padding:10px;">종목</th>
                    <th style="padding:10px; text-align:left;">제목</th>
                    <th style="padding:10px;">작성자</th>
                    <th style="padding:10px;">상태</th>
                    <th style="padding:10px;">관리</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="post" items="${posts}">
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:10px; text-align:center;">${post.postId}</td>
                        <td style="padding:10px; text-align:center;">${post.symbol}</td>
                        <td style="padding:10px;">
                            <a href="${pageContext.request.contextPath}/board?action=view&postId=${post.postId}"
                               style="font-weight:700; color:#111827;">
                                ${post.title}
                            </a>
                        </td>
                        <td style="padding:10px; text-align:center;">${post.userName}</td>
                        <td style="padding:10px; text-align:center;">
                            <c:choose>
                                <c:when test="${post.hidden}">
                                    <span style="color:#ef4444; font-weight:800;">숨김</span>
                                </c:when>
                                <c:otherwise>
                                    <span style="color:#16a34a; font-weight:800;">공개</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td style="padding:10px; text-align:center;">
                            <c:choose>
                                <c:when test="${post.hidden}">
                                    <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="showPost">
                                        <input type="hidden" name="postId" value="${post.postId}">
                                        <button type="submit" style="font-size:12px; color:#2563eb; font-weight:800;">해제</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="hidePost">
                                        <input type="hidden" name="postId" value="${post.postId}">
                                        <button type="submit" style="font-size:12px; color:#f97316; font-weight:800;">숨김</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                            |
                            <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                <input type="hidden" name="action" value="deletePost">
                                <input type="hidden" name="postId" value="${post.postId}">
                                <button type="submit" onclick="return confirm('게시글을 삭제하시겠습니까?')"
                                        style="font-size:12px; color:#ef4444; font-weight:800;">삭제</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </section>

    <section style="background:white; border:1px solid #e5e7eb; border-radius:18px; padding:24px; margin-bottom:28px;">
        <h2 style="font-size:20px; font-weight:900; margin-bottom:16px;">댓글 관리</h2>
        <table style="width:100%; border-collapse:collapse; font-size:13px;">
            <thead>
                <tr style="border-bottom:1px solid #e5e7eb; color:#6b7280;">
                    <th style="padding:10px;">ID</th>
                    <th style="padding:10px; text-align:left;">댓글</th>
                    <th style="padding:10px;">작성자</th>
                    <th style="padding:10px;">상태</th>
                    <th style="padding:10px;">관리</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="comment" items="${comments}">
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:10px; text-align:center;">${comment.commentId}</td>
                        <td style="padding:10px;">
                            <div style="font-weight:700;">${comment.content}</div>
                            <div style="font-size:11px; color:#9ca3af;">원글: ${comment.postTitle}</div>
                        </td>
                        <td style="padding:10px; text-align:center;">${comment.userName}</td>
                        <td style="padding:10px; text-align:center;">
                            <c:choose>
                                <c:when test="${comment.hidden}">
                                    <span style="color:#ef4444; font-weight:800;">숨김</span>
                                </c:when>
                                <c:otherwise>
                                    <span style="color:#16a34a; font-weight:800;">공개</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td style="padding:10px; text-align:center;">
                            <c:choose>
                                <c:when test="${comment.hidden}">
                                    <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="showComment">
                                        <input type="hidden" name="commentId" value="${comment.commentId}">
                                        <button type="submit" style="font-size:12px; color:#2563eb; font-weight:800;">해제</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="hideComment">
                                        <input type="hidden" name="commentId" value="${comment.commentId}">
                                        <button type="submit" style="font-size:12px; color:#f97316; font-weight:800;">숨김</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                            |
                            <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                <input type="hidden" name="action" value="deleteComment">
                                <input type="hidden" name="commentId" value="${comment.commentId}">
                                <button type="submit" onclick="return confirm('댓글을 삭제하시겠습니까?')"
                                        style="font-size:12px; color:#ef4444; font-weight:800;">삭제</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </section>

    <section style="background:white; border:1px solid #e5e7eb; border-radius:18px; padding:24px;">
        <h2 style="font-size:20px; font-weight:900; margin-bottom:16px;">회원 관리</h2>
        <table style="width:100%; border-collapse:collapse; font-size:13px;">
            <thead>
                <tr style="border-bottom:1px solid #e5e7eb; color:#6b7280;">
                    <th style="padding:10px;">ID</th>
                    <th style="padding:10px;">아이디</th>
                    <th style="padding:10px;">이름</th>
                    <th style="padding:10px;">이메일</th>
                    <th style="padding:10px;">관리</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="u" items="${users}" varStatus="st">
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:10px; text-align:center;">${st.count}</td>
                        <td style="padding:10px; text-align:center;">${u.username}</td>
                        <td style="padding:10px; text-align:center;">${u.name}</td>
                        <td style="padding:10px; text-align:center;">${u.email}</td>
                        <td style="padding:10px; text-align:center;">
                            <c:if test="${u.username != 'admin'}">
                                <form action="${pageContext.request.contextPath}/admin" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="deleteUser">
                                    <input type="hidden" name="userId" value="${u.id}">
                                    <button type="submit" onclick="return confirm('회원을 탈퇴 처리하시겠습니까?')"
                                            style="font-size:12px; color:#ef4444; font-weight:800;">탈퇴</button>
                                </form>
                            </c:if>
                            <c:if test="${u.username == 'admin'}">
                                <span style="font-size:12px; color:#9ca3af; font-weight:800;">관리자</span>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </section>
</div>

<jsp:include page="/common/footer.jsp" />