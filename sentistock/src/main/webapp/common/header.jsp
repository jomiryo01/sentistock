<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    // 테마 기본값: dark
    String theme = "dark";
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie c : cookies) {
            if ("sentiTheme".equals(c.getName())) {
                theme = c.getValue();
                break;
            }
        }
    }
    pageContext.setAttribute("currentTheme", theme);
%>
<!DOCTYPE html>
<html lang="ko" data-theme="${currentTheme}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sentistock</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root[data-theme="dark"] {
            --bg-primary:   #0F172A;
            --bg-secondary: #1E293B;
            --bg-tertiary:  #334155;
            --text-primary: #F1F5F9;
            --text-secondary:#94A3B8;
            --accent:       #2DD4BF;
            --accent-hover: #14B8A6;
            --border:       #334155;
            --card-shadow:  0 4px 24px rgba(0,0,0,0.4);
            --positive:     #4ADE80;
            --negative:     #F87171;
        }
        :root[data-theme="light"] {
            --bg-primary:   #F8FAFC;
            --bg-secondary: #FFFFFF;
            --bg-tertiary:  #E2E8F0;
            --text-primary: #1E293B;
            --text-secondary:#64748B;
            --accent:       #0D9488;
            --accent-hover: #0F766E;
            --border:       #E2E8F0;
            --card-shadow:  0 4px 24px rgba(0,0,0,0.08);
            --positive:     #16A34A;
            --negative:     #DC2626;
        }
        * { font-family: 'Inter', sans-serif; }
        body { background-color: var(--bg-primary); color: var(--text-primary); transition: background 0.3s, color 0.3s; }

        /* 네비게이션 */
        .navbar {
            background-color: var(--bg-secondary);
            border-bottom: 1px solid var(--border);
            box-shadow: var(--card-shadow);
        }
        .nav-logo { color: var(--accent); font-weight: 800; font-size: 1.4rem; letter-spacing: -0.5px; }
        .nav-link {
            color: var(--text-secondary);
            transition: color 0.2s;
            font-weight: 500;
        }
        .nav-link:hover { color: var(--accent); }

        /* 트렌딩 바 */
        .trending-bar {
            background-color: var(--bg-tertiary);
            border-bottom: 1px solid var(--border);
            overflow: hidden;
        }
        .trending-scroll {
            display: flex;
            gap: 2rem;
            animation: scrollLeft 20s linear infinite;
            white-space: nowrap;
        }
        @keyframes scrollLeft {
            0%   { transform: translateX(0); }
            100% { transform: translateX(-50%); }
        }
        .trending-badge { color: var(--accent); font-weight: 700; font-size: 0.75rem; }
        .trending-item { color: var(--text-secondary); font-size: 0.8rem; cursor: pointer; }
        .trending-item:hover { color: var(--accent); }

        /* 카드 */
        .card {
            background-color: var(--bg-secondary);
            border: 1px solid var(--border);
            border-radius: 16px;
            box-shadow: var(--card-shadow);
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .card:hover { transform: translateY(-2px); box-shadow: 0 8px 32px rgba(45,212,191,0.1); }

        /* 버튼 */
        .btn-primary {
            background: linear-gradient(135deg, var(--accent), var(--accent-hover));
            color: white;
            font-weight: 600;
            border-radius: 10px;
            transition: opacity 0.2s, transform 0.1s;
        }
        .btn-primary:hover { opacity: 0.9; transform: translateY(-1px); }
        .btn-outline {
            border: 1.5px solid var(--border);
            color: var(--text-secondary);
            border-radius: 10px;
            background: transparent;
            transition: all 0.2s;
        }
        .btn-outline:hover { border-color: var(--accent); color: var(--accent); }

        /* 검색 입력 */
        .search-input {
            background-color: var(--bg-secondary);
            border: 2px solid var(--border);
            color: var(--text-primary);
            border-radius: 12px;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        .search-input:focus {
            outline: none;
            border-color: var(--accent);
            box-shadow: 0 0 0 4px rgba(45,212,191,0.15);
        }
        .search-input::placeholder { color: var(--text-secondary); }

        /* 감성 점수 색상 */
        .positive { color: var(--positive); }
        .negative { color: var(--negative); }
        .neutral  { color: var(--text-secondary); }

        /* 테마 토글 */
        .theme-toggle {
            width: 44px; height: 24px;
            background: var(--bg-tertiary);
            border-radius: 12px;
            border: 1.5px solid var(--border);
            cursor: pointer;
            display: flex; align-items: center;
            padding: 2px;
            transition: background 0.3s;
        }
        .theme-toggle-thumb {
            width: 18px; height: 18px;
            border-radius: 50%;
            background: var(--accent);
            transition: transform 0.3s;
        }
        [data-theme="light"] .theme-toggle-thumb { transform: translateX(20px); }

        /* 섹션 타이틀 */
        .section-title {
            font-size: 1rem;
            font-weight: 600;
            color: var(--text-secondary);
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        /* 태그 */
        .tag {
            background-color: var(--bg-tertiary);
            color: var(--text-secondary);
            border-radius: 6px;
            padding: 2px 8px;
            font-size: 0.75rem;
            font-weight: 500;
        }
        .tag-accent {
            background-color: rgba(45,212,191,0.15);
            color: var(--accent);
        }
    </style>
</head>
<body>

<!-- ====== 네비게이션 ====== -->
<nav class="navbar sticky top-0 z-50">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex items-center justify-between h-16">
            <!-- 로고 -->
            <a href="${pageContext.request.contextPath}/" class="nav-logo flex items-center gap-2">
                <span style="color:var(--accent);">📈</span> Sentistock
            </a>

            <!-- 네비 링크 -->
            <div class="flex items-center gap-6">
                <a href="${pageContext.request.contextPath}/" class="nav-link text-sm">대시보드</a>
                <a href="${pageContext.request.contextPath}/board?action=list" class="nav-link text-sm">토론 게시판</a>
                <a href="${pageContext.request.contextPath}/watchlist?action=list" class="nav-link text-sm">관심 종목</a>
            </div>

            <!-- 우측: 테마 + 로그인 -->
            <div class="flex items-center gap-4">
                <!-- 테마 토글 -->
                <div class="flex items-center gap-2">
                    <span style="font-size:0.85rem; color:var(--text-secondary);">
                        <span id="themeIcon">${currentTheme == 'dark' ? '🌙' : '☀️'}</span>
                    </span>
                    <button id="themeToggle" class="theme-toggle" onclick="toggleTheme()" aria-label="테마 전환">
                        <div class="theme-toggle-thumb"></div>
                    </button>
                </div>

                <!-- 로그인/로그아웃 -->
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <span style="color:var(--text-secondary); font-size:0.85rem;">
                            <span style="color:var(--accent); font-weight:600;">${sessionScope.user.name}</span>님
                        </span>
                        <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-outline text-xs px-3 py-1.5">로그아웃</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/user?action=login" class="btn-outline text-xs px-3 py-1.5">로그인</a>
                        <a href="${pageContext.request.contextPath}/user?action=register" class="btn-primary text-xs px-3 py-1.5">회원가입</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</nav>

<!-- ====== 인기 검색어 스크롤 바 ====== -->
<c:if test="${not empty trendingStocks}">
<div class="trending-bar py-2 px-4">
    <div class="flex items-center gap-3 max-w-7xl mx-auto">
        <span class="trending-badge flex-shrink-0">🔥 실시간</span>
        <div style="overflow:hidden; flex:1;">
            <div class="trending-scroll" id="trendingScroll">
                <c:forEach var="item" items="${trendingStocks}" varStatus="st">
                    <a href="${pageContext.request.contextPath}/search?symbol=${item.symbol}" class="trending-item flex-shrink-0">
                        <span style="color:var(--accent);">${st.index + 1}.</span>
                        ${item.stockName} <span class="tag tag-accent ml-1">${item.symbol}</span>
                    </a>
                </c:forEach>
                <%-- 무한 스크롤용 복제본 --%>
                <c:forEach var="item" items="${trendingStocks}">
                    <span class="trending-item flex-shrink-0">
                        <span style="color:var(--accent);">·</span>
                        ${item.stockName} <span class="tag tag-accent ml-1">${item.symbol}</span>
                    </span>
                </c:forEach>
            </div>
        </div>
    </div>
</div>
</c:if>

<script>
function toggleTheme() {
    const html = document.documentElement;
    const current = html.getAttribute('data-theme');
    const next = current === 'dark' ? 'light' : 'dark';
    html.setAttribute('data-theme', next);
    document.getElementById('themeIcon').textContent = next === 'dark' ? '🌙' : '☀️';
    // 쿠키에 저장 (1년)
    document.cookie = `sentiTheme=${next}; path=/; max-age=${365*24*3600}`;
}
// 페이지 로드 시 쿠키에서 테마 읽기
(function() {
    const match = document.cookie.match(/sentiTheme=([^;]+)/);
    if (match) {
        document.documentElement.setAttribute('data-theme', match[1]);
    }
})();
</script>
