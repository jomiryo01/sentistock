<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Î°úÍ∑∏????Sentistock</title>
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

        /* Î°úÍ≥† ?ÅÏó≠ */
        .logo-area { text-align: center; margin-bottom: 36px; }
        .logo-area a { text-decoration: none; display: inline-flex; flex-direction: column; align-items: center; gap: 10px; }
        .logo-area img { height: 52px; }
        .logo-name { font-size: 1.5rem; font-weight: 800; color: #111; letter-spacing: -0.5px; }
        .logo-name span { color: #fd6f22; }

        /* ?úÎ™© */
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

        /* ?åÎ¶º Î∞ïÏä§ */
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

        /* ÎπÑÎ?Î≤àÌò∏ Ï∞æÍ∏∞ */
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

        /* Ï≤¥ÌÅ¨Î∞ïÏä§ ?§Ì???*/
        .options-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: -10px;
            margin-bottom: 24px;
        }
        .remember-me {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 0.875rem;
            color: #6B7280;
            cursor: pointer;
        }
        .remember-me input {
            width: 16px;
            height: 16px;
            accent-color: #fd6f22;
            cursor: pointer;
        }

        /* Î≤ÑÌäº */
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

        /* ?òÎã® ÎßÅÌÅ¨ */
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

        <!-- Î°úÍ≥† -->
        <div class="logo-area">
            <a href="${pageContext.request.contextPath}/">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="Sentistock">
                <div class="logo-name"><span>Senti</span>stock</div>
            </a>
        </div>

        <h1 class="form-title">Î°úÍ∑∏??/h1>
        <p class="form-subtitle">Sentistock???§Ïã† Í≤ÉÏùÑ ?òÏòÅ?©Îãà??/p>

        <!-- ?åÎ¶º Î©îÏãúÏßÄ -->
        <c:if test="${param.registered == '1'}">
            <div class="alert alert-success">???åÏõêÍ∞Ä?ÖÏù¥ ?ÑÎ£å?êÏäµ?àÎã§! Î°úÍ∑∏?∏Ìï¥Ï£ºÏÑ∏??</div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-error">?†Ô∏è ${errorMsg}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/user/login" method="post">
            <div class="form-group">
                <label for="username">?ÑÏù¥??/label>
                <input type="text" name="username" id="username" class="form-input"
                       placeholder="?ÑÏù¥?îÎ? ?ÖÎ†•?òÏÑ∏?? required autocomplete="username">
            </div>

            <div class="form-group">
                <label for="password">ÎπÑÎ?Î≤àÌò∏</label>
                <div class="input-wrap">
                    <input type="password" name="password" id="password" class="form-input has-icon"
                           placeholder="ÎπÑÎ?Î≤àÌò∏Î•??ÖÎ†•?òÏÑ∏?? required autocomplete="current-password">
                    <span class="toggle-pw" onclick="togglePw('password', this)">?ëÅ</span>
                </div>
            </div>

            <div class="options-row">
                <label class="remember-me">
                    <input type="checkbox" name="rememberMe" value="on">
                    <span>Î°úÍ∑∏???†Ï??òÍ∏∞</span>
                </label>
                <div class="pw-row" style="margin:0;">
                    <a href="${pageContext.request.contextPath}/user?action=findPassword" style="color: #fd6f22; text-decoration: none; font-size: 0.85rem; font-weight: 600;">ÎπÑÎ?Î≤àÌò∏Î•??äÏúº?®ÎÇò??</a>
                </div>
            </div>

            <button type="submit" class="btn-submit">Î°úÍ∑∏??/button>
        </form>

        <p class="switch-link">
            ?ÑÏßÅ Í≥ÑÏ†ï???ÜÏúº?†Í??? <a href="${pageContext.request.contextPath}/user?action=register">?åÏõêÍ∞Ä??/a>
        </p>
    </div>

    <script>
    function togglePw(id, icon) {
        const input = document.getElementById(id);
        if (input.type === 'password') {
            input.type = 'text';
            icon.textContent = '?ôà';
        } else {
            input.type = 'password';
            icon.textContent = '?ëÅ';
        }
    }
    </script>
</body>
</html>
