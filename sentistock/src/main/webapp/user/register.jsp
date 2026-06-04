<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>회원가입 — Sentistock</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }

        body {
            background: #F3F4F6;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 0;
        }

        .register-card {
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.10);
            padding: 52px 56px;
            width: 520px;
        }

        /* 로고 영역 */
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

        /* 제목 */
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

        /* 알림 박스 */
        .alert {
            padding: 12px 16px;
            border-radius: 10px;
            font-size: 0.875rem;
            margin-bottom: 20px;
            text-align: center;
        }
        .alert-error { background: #fef2f2; color: #dc2626; }

        /* 폼 */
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
        .form-input.has-icon { padding-right: 44px; }
        .form-input.input-ok { border-color: #10b981; }
        .form-input.input-err { border-color: #ef4444; }

        .toggle-pw {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #9CA3AF;
            font-size: 1.1rem;
            user-select: none;
        }

        /* 비밀번호 강도 바 */
        .pw-strength-bar {
            display: flex;
            gap: 4px;
            margin-top: 8px;
        }
        .pw-strength-bar div {
            flex: 1;
            height: 4px;
            border-radius: 2px;
            background: #E5E7EB;
            transition: background 0.3s;
        }
        .pw-strength-label {
            font-size: 0.78rem;
            margin-top: 5px;
            color: #9CA3AF;
        }

        /* 에러 문구 */
        .field-error {
            font-size: 0.8rem;
            color: #ef4444;
            margin-top: 6px;
            display: none;
        }
        .field-ok {
            font-size: 0.8rem;
            color: #10b981;
            margin-top: 6px;
            display: none;
        }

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

        /* 하단 링크 */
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
    <div class="register-card">

        <!-- 로고 -->
        <div class="logo-area">
            <a href="${pageContext.request.contextPath}/">
                <div class="logo-icon">S</div>
                <div class="logo-text"><span>Senti</span>stock</div>
            </a>
        </div>

        <h1 class="form-title">회원가입</h1>
        <p class="form-subtitle">무료로 가입하고 AI 주식 감성 분석을 시작하세요</p>

        <!-- 에러 메시지 -->
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-error">⚠️ ${errorMsg}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/user/register" method="post" onsubmit="return validateForm()">


            <div class="form-group">
                <label for="name">이름</label>
                <input type="text" name="name" id="name" class="form-input"
                       placeholder="이름을 입력하세요" required maxlength="20" autocomplete="name">
            </div>
            
            <div class="form-group">
                <label for="username">아이디</label>
                <input type="text" name="username" id="username" class="form-input" placeholder="아이디를 입력하세요" required maxlength="30" autocomplete="username">
            </div>

            <div class="form-group">
                <label for="email">이메일</label>
                <input type="email" name="email" id="email" class="form-input"
                       placeholder="example@email.com" required autocomplete="email">
            </div>

            <div class="form-group">
                <label for="password">비밀번호</label>
                <div class="input-wrap">
                    <input type="password" name="password" id="password" class="form-input has-icon"
                           placeholder="4자 이상 입력하세요" required minlength="4"
                           autocomplete="new-password" oninput="checkStrength(this.value)">
                    <span class="toggle-pw" onclick="togglePw('password', this)">👁</span>
                </div>
                <div class="pw-strength-bar">
                    <div id="bar1"></div>
                    <div id="bar2"></div>
                    <div id="bar3"></div>
                    <div id="bar4"></div>
                </div>
                <p class="pw-strength-label" id="strengthLabel"></p>
            </div>

            <div class="form-group">
                <label for="pwConfirm">비밀번호 확인</label>
                <div class="input-wrap">
                    <input type="password" id="pwConfirm" class="form-input has-icon"
                           placeholder="비밀번호를 다시 입력하세요" required
                           autocomplete="new-password" oninput="checkConfirm()">
                    <span class="toggle-pw" onclick="togglePw('pwConfirm', this)">👁</span>
                </div>
                <p class="field-error" id="pwError">비밀번호가 일치하지 않습니다.</p>
                <p class="field-ok"   id="pwOk">비밀번호가 일치합니다. ✓</p>
            </div>

            <button type="submit" class="btn-submit">가입하기</button>
        </form>

        <p class="switch-link">
            이미 계정이 있으신가요? <a href="${pageContext.request.contextPath}/user?action=login">로그인</a>
        </p>
    </div>

    <script>
    function togglePw(id, icon) {
        const input = document.getElementById(id);
        if (input.type === 'password') {
            input.type = 'text';
            icon.textContent = '🙈';
        } else {
            input.type = 'password';
            icon.textContent = '👁';
        }
    }

    function checkStrength(val) {
        const bars = [
            document.getElementById('bar1'),
            document.getElementById('bar2'),
            document.getElementById('bar3'),
            document.getElementById('bar4')
        ];
        const label = document.getElementById('strengthLabel');

        let score = 0;
        if (val.length >= 4) score++;
        if (val.length >= 8) score++;
        if (/[A-Za-z]/.test(val) && /[0-9]/.test(val)) score++;
        if (/[^A-Za-z0-9]/.test(val)) score++;

        const colors = ['#ef4444', '#f97316', '#eab308', '#10b981'];
        const labels = ['', '취약', '보통', '양호', '강력'];

        bars.forEach((b, i) => {
            b.style.background = i < score ? colors[score - 1] : '#E5E7EB';
        });

        label.textContent = val.length > 0 ? labels[score] : '';
        label.style.color = score > 0 ? colors[score - 1] : '#9CA3AF';
    }

    function checkConfirm() {
        const pw = document.getElementById('password').value;
        const cf = document.getElementById('pwConfirm').value;
        const err = document.getElementById('pwError');
        const ok = document.getElementById('pwOk');
        const input = document.getElementById('pwConfirm');

        if (!cf) {
            err.style.display = 'none';
            ok.style.display = 'none';
            input.className = 'form-input has-icon';
            return;
        }

        if (pw === cf) {
            err.style.display = 'none';
            ok.style.display = 'block';
            input.className = 'form-input has-icon input-ok';
        } else {
            ok.style.display = 'none';
            err.style.display = 'block';
            input.className = 'form-input has-icon input-err';
        }
    }

    function validateForm() {
        const pw = document.getElementById('password').value;
        const cf = document.getElementById('pwConfirm').value;

        if (pw !== cf) {
            document.getElementById('pwError').style.display = 'block';
            document.getElementById('pwOk').style.display = 'none';
            return false;
        }

        return true;
    }
    </script>
</body>
</html>