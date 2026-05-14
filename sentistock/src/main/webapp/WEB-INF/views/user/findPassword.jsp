<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ÎπÑÎ?Î≤àÌò∏ Ï∞æÍ∏∞ ??Sentistock</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }

        body {
            background: #F3F4F6;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .card {
            background: #ffffff;
            border-radius: 20px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.08);
            padding: 52px;
            width: 100%;
            max-width: 480px;
            text-align: center;
        }

        .logo-area { margin-bottom: 32px; }
        .logo-area a { text-decoration: none; display: inline-block; }
        .logo-area img { height: 48px; margin-bottom: 8px; }
        .logo-name { font-size: 1.4rem; font-weight: 800; color: #111; }
        .logo-name span { color: #fd6f22; }

        .title { font-size: 1.5rem; font-weight: 700; color: #111; margin-bottom: 8px; }
        .subtitle { font-size: 0.9rem; color: #6B7280; margin-bottom: 32px; line-height: 1.5; }

        /* ?åÎ¶º Î©îÏãúÏßÄ */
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

        .form-group { margin-bottom: 24px; text-align: left; }
        .form-group label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            color: #374151;
            margin-bottom: 8px;
        }
        .form-input {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid #E5E7EB;
            border-radius: 12px;
            font-size: 0.95rem;
            transition: all 0.2s;
            outline: none;
        }
        .form-input:focus {
            border-color: #fd6f22;
            box-shadow: 0 0 0 4px rgba(253,111,34,0.1);
        }

        .btn-submit {
            width: 100%;
            padding: 16px;
            background: #fd6f22;
            color: #fff;
            border: none;
            border-radius: 12px;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-submit:hover { background: #e05e19; transform: translateY(-1px); }

        .back-link {
            display: block;
            margin-top: 24px;
            font-size: 0.9rem;
            color: #6B7280;
            text-decoration: none;
            font-weight: 500;
        }
        .back-link:hover { color: #fd6f22; text-decoration: underline; }

        /* Í≤∞Í≥º ?îÎ©¥ */
        .success-icon {
            width: 64px;
            height: 64px;
            background: #ecfdf5;
            color: #10b981;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            margin: 0 auto 24px;
        }
    </style>
</head>
<body>

    <div class="card">
        <div class="logo-area">
            <a href="${pageContext.request.contextPath}/">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="Logo">
                <div class="logo-name"><span>Senti</span>stock</div>
            </a>
        </div>

        <c:choose>
            <c:when test="${param.success == '1'}">
                <div class="success-icon">??/div>
                <h1 class="title">Î©îÏùº Î∞úÏÜ° ?ÑÎ£å</h1>
                <p class="subtitle">
                    ?ÖÎ†•?òÏã† ?¥Î©î?ºÎ°ú ÎπÑÎ?Î≤àÌò∏ ?¨ÏÑ§??ÎßÅÌÅ¨Î•?Î≥¥ÎÉà?µÎãà??<br>
                    Î©îÏùº?®ÏùÑ ?ïÏù∏?¥Ï£º?∏Ïöî.
                </p>
                <a href="${pageContext.request.contextPath}/user?action=login" class="btn-submit" style="display:block; text-decoration:none;">Î°úÍ∑∏?∏ÏúºÎ°??åÏïÑÍ∞ÄÍ∏?/a>
            </c:when>
            <c:otherwise>
                <h1 class="title">ÎπÑÎ?Î≤àÌò∏ Ï∞æÍ∏∞</h1>
                <p class="subtitle">Í≥ÑÏ†ï???±Î°ù???¥Î©î??Ï£ºÏÜåÎ•??ÖÎ†•?òÏãúÎ©?br>ÎπÑÎ?Î≤àÌò∏ ?¨ÏÑ§??ÎßÅÌÅ¨Î•?Î≥¥ÎÇ¥?úÎ¶Ω?àÎã§.</p>

                <c:if test="${not empty errorMsg}">
                    <div class="alert alert-error">?†Ô∏è ${errorMsg}</div>
                </c:if>

                <form action="${pageContext.request.contextPath}/user/findPassword" method="post">
                    <div class="form-group">
                        <label for="email">?¥Î©î??Ï£ºÏÜå</label>
                        <input type="email" name="email" id="email" class="form-input" 
                               placeholder="example@email.com" required>
                    </div>
                    <button type="submit" class="btn-submit">?¨ÏÑ§??ÎßÅÌÅ¨ Î≥¥ÎÇ¥Í∏?/button>
                </form>

                <a href="${pageContext.request.contextPath}/user?action=login" class="back-link">??Î°úÍ∑∏?∏ÏúºÎ°??åÏïÑÍ∞ÄÍ∏?/a>
            </c:otherwise>
        </c:choose>
    </div>

</body>
</html>
