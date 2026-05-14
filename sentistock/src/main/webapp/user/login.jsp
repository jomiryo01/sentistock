<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>로그????Sentistock</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }

        body {
            background: #F3F4F6;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .login-card {
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.10);
            padding: 52px 56px;
            width: 520px;
        }

        /* 로고 ?�역 */
        .logo-area {
            text-align: center;
            margin-bottom: 36px;
        }
        .logo-area a {
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 10px;
        }
        .logo-icon {
            width: 44px;
            height: 44px;
            background: #fd6f22;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.4rem;
            font-weight: 800;
        }
        .logo-text {
            font-size: 1.6rem;
            font-weight: 800;
            color: #111;
        }
        .logo-text span { color: #fd6f22; }

        /* ?�목 */
        .form-title {
            font-size: 1.5rem;
            font-weight: 700;
            color: #111;
            margin-bottom: 6px;
        }
        .form-subtitle {
            font-size: 0.9rem;
            color: #6B7280;
            margin-bottom: 32px;
        }

        /* ?�림 박스 */
        .alert {
            padding: 12px 16px;
            border-radius: 10px;
            font-size: 0.875rem;
            margin-bottom: 20px;
            text-align: center;
        }
        .alert-success { background: #ecfdf5; color: #059669; }
        .alert-error { background: #fef2f2; color: #dc2626; }

        /* ??*/
        .form-group { margin-bottom: 20px; }
        .form-group label {
            display: block;
            font-size: 0.875rem;
            font-weight: 600;
            color: #374151;
            margin-bottom: 8px;
        }
        .input-wrap { position: relative; }
        .form-input {
            width: 100%;
            padding: 13px 16px;
            border: 2px solid #E5E7EB;
            border-radius: 10px;
            font-size: 0.95rem;
            color: #111;
            background: #fff;
            transition: border-color 0.2s, box-shadow 0.2s;
            outline: none;
        }
        .form-input:focus {
            border-color: #fd6f22;
            box-shadow: 0 0 0 3px rgba(253,111,34,0.12);
        }
        .input-wrap .toggle-pw {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #9CA3AF;
            font-size: 1.1rem;
            user-select: none;
        }
        .form-input.has-icon { padding-right: 44px; }

        /* 비�?번호 찾기 */
        .pw-row {
            display: flex;
            justify-content: flex-end;
            margin-top: -12px;
            margin-bottom: 20px;
        }
        .pw-row a {
            font-size: 0.82rem;
            color: #9CA3AF;
            text-decoration: none;
            transition: color 0.2s;
        }
        .pw-row a:hover { color: #fd6f22; }

        /* 버튼 */
        .btn-submit {
            width: 100%;
            padding: 14px;
            background: #fd6f22;
            color: #fff;
            font-size: 1rem;
            font-weight: 700;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            transition: background 0.2s, transform 0.1s;
            margin-top: 4px;
        }
        .btn-submit:hover { background: #e05e19; }
        .btn-submit:active { transform: scale(0.98); }

        /* ?�단 링크 */
        .switch-link {
            text-align: center;
            margin-top: 24px;
            font-size: 0.9rem;
            color: #6B7280;
        }
        .switch-link a {
            color: #fd6f22;
            font-weight: 700;
            text-decoration: none;
        }
        .switch-link a:hover { text-decoration: underline; }
    </style>
</head>
<body>
    <div class="login-card">

        <!-- 로고 -->
        <div class="logo-area">
            <a href="${pageContext.request.contextPath}/">
                <div class="logo-icon">S</div>
                <div class="logo-text"><span>Senti</span>stock</div>
            </a>
        </div>

        <h1 class="form-title">로그??/h1>
        <p class="form-subtitle">Sentistock???�신 것을 ?�영?�니??/p>

        <!-- ?�림 메시지 -->
        <c:if test="${param.registered == '1'}">
            <div class="alert alert-success">???�원가?�이 ?�료?�습?�다! 로그?�해주세??</div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-error">?�️ ${errorMsg}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/user/login" method="post">
            <div class="form-group">
                <label for="email">?�메??/label>
                <input type="email" name="email" id="email" class="form-input"
                       placeholder="example@email.com" required autocomplete="email">
            </div>

            <div class="form-group">
                <label for="password">비�?번호</label>
                <div class="input-wrap">
                    <input type="password" name="password" id="password" class="form-input has-icon"
                           placeholder="비�?번호�??�력?�세?? required autocomplete="current-password">
                    <span class="toggle-pw" onclick="togglePw('password', this)">?��</span>
                </div>
            </div>

            <div class="pw-row">
                <a href="#" onclick="alert('비�?번호 찾기 기능?� 준�?중입?�다.\n관리자?�게 문의?�주?�요.'); return false;">비�?번호 찾기</a>
            </div>

            <button type="submit" class="btn-submit">로그??/button>
        </form>

        <p class="switch-link">
            ?�직 계정???�으?��??? <a href="${pageContext.request.contextPath}/user?action=register">?�원가??/a>
        </p>
    </div>

    <script>
    function togglePw(id, icon) {
        const input = document.getElementById(id);
        if (input.type === 'password') {
            input.type = 'text';
            icon.textContent = '?��';
        } else {
            input.type = 'password';
            icon.textContent = '?��';
        }
    }
    </script>
</body>
</html>
