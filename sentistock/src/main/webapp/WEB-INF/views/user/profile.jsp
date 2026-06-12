<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>프로필 수정 — Sentistock</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --accent: #fd6f22;
            --accent-hover: #e05e19;
            --bg-primary: #F3F4F6;
            --text-main: #111827;
            --text-sub: #6B7280;
            --border: #E5E7EB;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }

        body {
            background: var(--bg-primary);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 20px;
        }

        .profile-container {
            background: #ffffff;
            border-radius: 24px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.06);
            padding: 48px;
            width: 100%;
            max-width: 540px;
            text-align: center;
            position: relative;
        }

        /* 뒤로가기 버튼 */
        .back-btn {
            position: absolute;
            left: 32px;
            top: 32px;
            color: var(--text-sub);
            text-decoration: none;
            font-size: 0.9rem;
            display: flex;
            align-items: center;
            gap: 6px;
            transition: color 0.2s;
        }
        .back-btn:hover { color: var(--accent); }

        /* 아바타 영역 */
        .avatar-section {
            margin-bottom: 32px;
            position: relative;
            display: inline-block;
            cursor: pointer;
        }
        .avatar-circle {
            width: 140px;
            height: 140px;
            border-radius: 50%;
            border: 4px solid #fff;
            box-shadow: 0 8px 24px rgba(0,0,0,0.12);
            overflow: hidden;
            background: var(--bg-primary);
            position: relative;
            transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        .avatar-section:hover .avatar-circle {
            transform: scale(1.05);
        }
        .avatar-circle img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        /* 사진 변경 오버레이 */
        .avatar-overlay {
            position: absolute;
            inset: 0;
            background: rgba(0,0,0,0.4);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            color: #fff;
            opacity: 0;
            transition: opacity 0.2s;
            font-size: 0.8rem;
            font-weight: 600;
            gap: 4px;
        }
        .avatar-section:hover .avatar-overlay {
            opacity: 1;
        }
        .avatar-overlay i { font-size: 1.5rem; }

        .page-title { font-size: 1.75rem; font-weight: 800; color: var(--text-main); margin-bottom: 8px; }
        .page-subtitle { font-size: 0.95rem; color: var(--text-sub); margin-bottom: 40px; }

        /* 알림 */
        .alert {
            padding: 14px;
            border-radius: 12px;
            font-size: 0.9rem;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        .alert-success { background: #ecfdf5; color: #059669; border: 1px solid #d1fae5; }
        .alert-error { background: #fef2f2; color: #dc2626; border: 1px solid #fee2e2; }

        /* 폼 */
        form { text-align: left; }
        .form-group { margin-bottom: 24px; }
        .form-group label {
            display: block;
            font-size: 0.85rem;
            font-weight: 700;
            color: var(--text-main);
            margin-bottom: 10px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .form-input {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid var(--border);
            border-radius: 12px;
            font-size: 1rem;
            color: var(--text-main);
            transition: all 0.2s;
            outline: none;
        }
        .form-input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 4px rgba(253, 111, 34, 0.1);
        }
        .form-input:disabled {
            background: #F9FAFB;
            color: #9CA3AF;
            cursor: not-allowed;
            border-style: dashed;
        }

        .input-icon {
            position: absolute;
            right: 16px;
            color: #9CA3AF;
            font-size: 1.1rem;
        }

        /* 버튼 */
        .btn-group {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
            margin-top: 32px;
        }
        .btn {
            padding: 16px;
            border-radius: 12px;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
            border: none;
            text-align: center;
            text-decoration: none;
        }
        .btn-save { background: var(--accent); color: #fff; }
        .btn-save:hover { background: var(--accent-hover); transform: translateY(-2px); }
        .btn-cancel { background: #F3F4F6; color: var(--text-sub); }
        .btn-cancel:hover { background: #E5E7EB; color: var(--text-main); }

        .footer-note {
            margin-top: 32px;
            font-size: 0.85rem;
            color: var(--text-sub);
        }

    </style>
</head>
<body>

    <div class="profile-container">
        <a href="${pageContext.request.contextPath}/" class="back-btn">
            ← 홈으로
        </a>

        <h1 class="page-title">프로필 설정</h1>
        <p class="page-subtitle">회원님의 정보를 안전하게 관리하세요</p>

        <!-- 알림 메시지 -->
        <c:if test="${param.updated == '1'}">
            <div class="alert alert-success">✨ 프로필이 성공적으로 업데이트되었습니다!</div>
        </c:if>
        <c:if test="${param.imgUpdated == '1'}">
            <div class="alert alert-success">📸 프로필 사진이 변경되었습니다!</div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-error">⚠️ ${errorMsg}</div>
        </c:if>

        <!-- 이미지 업로드 폼 (숨김) -->
        <form id="imageForm" action="${pageContext.request.contextPath}/user/updateImage" method="post" enctype="multipart/form-data" style="display:none;">
            <input type="file" name="profileImage" id="fileInput" accept="image/*" onchange="submitImage()">
        </form>

        <c:if test="${param.buyUpdated == '1'}">
    <div class="alert alert-success">💰 매입가가 수정되었습니다!</div>
</c:if>

<div style="margin-top:32px; text-align:left;">
    <h2 style="font-size:1.2rem; font-weight:800; margin-bottom:16px;">관심종목 매입가 수정</h2>

    <c:choose>
        <c:when test="${empty watchlist}">
            <p style="color:#6B7280;">관심종목이 없습니다.</p>
        </c:when>
        <c:otherwise>
            <c:forEach var="item" items="${watchlist}">
                <form action="${pageContext.request.contextPath}/user/updateBuyPrice" method="post"
                      style="display:grid; grid-template-columns:1fr 1fr auto; gap:8px; align-items:center; margin-bottom:10px;">
                    <input type="hidden" name="symbol" value="${item.symbol}">
                    <div style="font-weight:700;">${item.stockName} (${item.symbol})</div>
                    <input type="number" name="buyPrice" class="form-input"
                           value="${item.buyPrice}" min="0" step="1">
                    <button type="submit" class="btn btn-save" style="padding:12px 16px;">수정</button>
                </form>
            </c:forEach>
        </c:otherwise>
    </c:choose>
</div>

        <div class="avatar-section" onclick="document.getElementById('fileInput').click()">
            <div class="avatar-circle">
                <c:choose>
                    <c:when test="${not empty sessionScope.user.profileImage}">
                       <img src="${pageContext.request.contextPath}/profile-image?file=${sessionScope.user.profileImage}">
                    </c:when>
                    <c:otherwise>
                        <img src="https://ui-avatars.com/api/?name=${sessionScope.user.name}&background=fd6f22&color=fff&size=140" id="preview" alt="Avatar">
                    </c:otherwise>
                </c:choose>
                <div class="avatar-overlay">
                    <span>📷</span>
                    <span>변경하기</span>
                </div>
            </div>
        </div>

        <form action="${pageContext.request.contextPath}/user/updateProfile" method="post">
            <div class="form-group">
                <label>아이디</label>
                <div class="input-wrap">
                    <input type="text" class="form-input" value="${sessionScope.user.username}" disabled>
                    <span class="input-icon">🔒</span>
                </div>
            </div>

            <div class="form-group">
                <label>이메일</label>
                <div class="input-wrap">
                    <input type="text" class="form-input" value="${sessionScope.user.email}" disabled>
                    <span class="input-icon">🔒</span>
                </div>
            </div>

            <div class="form-group">
                <label for="name">닉네임</label>
                <div class="input-wrap">
                    <input type="text" name="name" id="name" class="form-input" 
                           value="${sessionScope.user.name}" placeholder="변경할 닉네임을 입력하세요" required>
                </div>
            </div>

            <div class="btn-group">
                <a href="${pageContext.request.contextPath}/" class="btn btn-cancel">취소</a>
                <button type="submit" class="btn btn-save">변경사항 저장</button>
            </div>
        </form>

        <p class="footer-note">보안을 위해 아이디와 이메일은 변경할 수 없습니다.</p>
    </div>

    <script>
        function submitImage() {
            const input = document.getElementById('fileInput');
            if (input.files && input.files[0]) {
                // 미리보기 즉시 적용
                const reader = new FileReader();
                reader.onload = function(e) {
                    document.getElementById('preview').src = e.target.result;
                }
                reader.readAsDataURL(input.files[0]);
                
                // 폼 자동 제출
                document.getElementById('imageForm').submit();
            }
        }
    </script>
</body>
</html>
