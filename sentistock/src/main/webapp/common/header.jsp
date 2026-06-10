<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty pageTitle ? pageTitle : 'Sentistock'}</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <%
        // 로그인 유지(Remember Me) 처리
        if (session.getAttribute("user") == null) {
            Cookie[] cookies = request.getCookies();
            if (cookies != null) {
                for (Cookie c : cookies) {
                    if ("rememberMe".equals(c.getName())) {
                        String username = c.getValue();
                        try {
                            com.sentistock.model.dao.UserDAO uDao = new com.sentistock.model.dao.UserDAO();
                            com.sentistock.model.dto.UserDTO autoUser = uDao.getUserByUsername(username);
                            if (autoUser != null) {
                                session.setAttribute("user", autoUser);
                            }
                        } catch (Exception e) {}
                    }
                }
            }
        }
    %>
    <style>
        :root {
            --bg-primary:   #F9FAFB; /* 아주 연한 회색 배경으로 카드 구분을 줌 */
            --bg-secondary: #FFFFFF;
            --bg-tertiary:  #F3F4F6;
            --text-primary: #000000;
            --text-secondary:#4B5563;
            --accent:       #fd6f22;
            --accent-hover: #e05e19;
            --border:       #E5E7EB;
            --card-shadow:  0 4px 12px rgba(0,0,0,0.05);
            --positive:     #ef4444; /* 한국식 상승 색상(빨강) */
            --negative:     #3b82f6; /* 한국식 하락 색상(파랑) */
            --neutral:      #94A3B8; /* 중립 색상 */
        }
        * { font-family: 'Inter', sans-serif; }
        body { background-color: var(--bg-primary); color: var(--text-primary); }

        /* 네비게이션 */
        .navbar {
            background-color: var(--bg-secondary);
            border-bottom: 1px solid var(--border);
            box-shadow: 0 2px 4px rgba(0,0,0,0.02);
            height: 70px;
        }
        
        /* 로고 영역 */
        .nav-logo {
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 800;
            font-size: 1.5rem;
            color: var(--text-primary);
        }
        .nav-logo img {
            height: 32px;
            width: auto;
        }
        .nav-logo span {
            color: var(--accent);
        }

        /* 시계 */
        .clock-display {
            font-size: 0.85rem;
            font-weight: 500;
            color: var(--text-secondary);
            background: var(--bg-tertiary);
            padding: 4px 10px;
            border-radius: 6px;
        }

        /* 검색창 (헤더용) */
        .header-search {
            flex: 1;
            max-width: 400px;
            position: relative;
            margin: 0 2rem;
        }
        .header-search input {
            width: 100%;
            background-color: var(--bg-primary);
            border: 2px solid var(--border);
            color: var(--text-primary);
            border-radius: 20px;
            padding: 8px 16px 8px 40px;
            font-size: 0.9rem;
            transition: all 0.2s;
        }
        .header-search input:focus {
            outline: none;
            border-color: var(--accent);
            background-color: var(--bg-secondary);
            box-shadow: 0 0 0 3px rgba(253, 111, 34, 0.15);
        }
        .header-search svg {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-secondary);
            width: 18px;
            height: 18px;
        }

        /* 드롭다운 메뉴 */
        .dropdown {
            position: relative;
            display: inline-block;
        }
        .dropdown-btn {
            background: none;
            border: none;
            font-weight: 600;
            color: var(--text-primary);
            cursor: pointer;
            padding: 8px 12px;
            border-radius: 8px;
            transition: background 0.2s;
            display: flex;
            align-items: center;
            gap: 4px;
        }
        .dropdown-btn:hover {
            background: var(--bg-tertiary);
        }
        .dropdown-content {
            display: none;
            position: absolute;
            top: 100%;
            left: 50%;
            transform: translateX(-50%);
            background-color: var(--bg-secondary);
            min-width: 160px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            border-radius: 8px;
            border: 1px solid var(--border);
            z-index: 100;
            overflow: hidden;
        }
        .dropdown:hover .dropdown-content {
            display: block;
        }
        .dropdown-content a {
            color: var(--text-primary);
            padding: 12px 16px;
            text-decoration: none;
            display: block;
            font-size: 0.9rem;
            font-weight: 500;
            transition: background 0.2s, color 0.2s;
        }
        .dropdown-content a:hover {
            background-color: var(--bg-tertiary);
            color: var(--accent);
        }

        /* 버튼 */
        .btn-community {
            background: var(--bg-tertiary);
            color: var(--text-primary);
            font-weight: 600;
            font-size: 0.9rem;
            padding: 8px 16px;
            border-radius: 8px;
            transition: all 0.2s;
        }
        .btn-community:hover {
            background: var(--border);
            color: var(--accent);
        }

        /* 프로필 및 챗봇 */
        .profile-btn {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: var(--border);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: var(--text-secondary);
            cursor: pointer;
            border: 2px solid transparent;
            transition: border-color 0.2s;
        }
        .profile-btn:hover {
            border-color: var(--accent);
        }
        .chatbot-btn {
            position: fixed;
            bottom: 30px;
            right: 30px;
            width: 56px;
            height: 56px;
            border-radius: 50%;
            background: var(--accent);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(253, 111, 34, 0.4);
            transition: transform 0.2s;
            z-index: 9999;
        }
        .chatbot-btn svg {
            width: 28px;
            height: 28px;
        }
        .chatbot-btn:hover {
            transform: scale(1.05);
        }

        /* 공통 카드 스타일 */
        .card {
            background-color: var(--bg-secondary);
            border: 1px solid var(--border);
            border-radius: 12px;
            box-shadow: var(--card-shadow);
        }
        .btn-primary {
            background: var(--accent);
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
        .positive { color: var(--positive); }
        .negative { color: var(--negative); }
        .neutral  { color: var(--neutral); }
    </style>
</head>
<body>

<!-- ====== 네비게이션 (investing.com 스타일) ====== -->
<nav class="navbar sticky top-0 z-50 flex items-center">
    <div class="w-full max-w-screen-2xl mx-auto px-4 sm:px-6 lg:px-8 flex items-center justify-between">
        
        <!-- 좌측: 로고 및 국내시각 -->
        <div class="flex items-center gap-6">
            <a href="${pageContext.request.contextPath}/" class="nav-logo">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="S Logo" onerror="this.style.display='none'">
                <div><span>Senti</span>stock</div>
            </a>
            <div class="clock-display hidden md:block" id="koreaTime">
                <!-- JS에서 채움 -->
            </div>
        </div>

        <!-- 중앙: 주식 검색창 -->
        <form action="${pageContext.request.contextPath}/search" method="get" class="header-search hidden sm:block" style="position:relative;">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="11" cy="11" r="8"></circle>
                <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
            </svg>
            <input type="text"
                id="stockSearchInput"
                name="symbol"
                placeholder="종목명 또는 코드 검색 (예: 삼성전자)"
                autocomplete="off"
                required>
            <div id="stockSuggestBox"
                style="display:none; position:absolute; top:38px; left:0; right:0; background:var(--bg-secondary); border:1px solid var(--border); border-radius:10px; box-shadow:var(--card-shadow); z-index:9999; overflow:hidden;">
            </div>
        </form>

        <!-- 우측: 메뉴, 커뮤니티, 프로필, 챗봇 -->
        <div class="flex items-center gap-4">
            
            <!-- 마이페이지 드롭다운 -->
            <div class="dropdown">
                <button class="dropdown-btn">
                    마이페이지
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 12 15 18 9"></polyline></svg>
                </button>
                <div class="dropdown-content">
                    <a href="${pageContext.request.contextPath}/watchlist?action=list">⭐ 내 관심목록</a>
                    <a href="${pageContext.request.contextPath}/">📊 감성 대시보드</a>
                    <a href="${pageContext.request.contextPath}/news">📰 뉴스</a>
                </div>
            </div>

            <!-- 커뮤니티 버튼 -->
            <a href="${pageContext.request.contextPath}/board?action=list" class="btn-community hidden md:block">
                커뮤니티
            </a>

            <a href="${pageContext.request.contextPath}/news" class="btn-community hidden md:block">
                뉴스
            </a>

            <!-- 구분선 -->
            <div class="h-6 w-px bg-gray-200 mx-1"></div>

            <!-- 프로필 및 인증 -->
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <div class="flex items-center gap-3 bg-[color:var(--bg-tertiary)] pl-1 pr-3 py-1 rounded-full border border-[color:var(--border)]">
                        <a href="${pageContext.request.contextPath}/user/profile" class="profile-btn" style="padding:0; overflow:hidden; width:30px; height:30px;" title="내 프로필 설정">
                            <c:choose>
                                <c:when test="${not empty sessionScope.user.profileImage}">
                                    <img src="${pageContext.request.contextPath}/profile-image?file=${sessionScope.user.profileImage}" alt="프로필" class="w-full h-full object-cover">
                                </c:when>
                                <c:otherwise>
                                    <img src="https://ui-avatars.com/api/?name=${sessionScope.user.name}&background=fd6f22&color=fff&font-size=0.4" alt="프로필" class="w-full h-full object-cover">
                                </c:otherwise>
                            </c:choose>
                        </a>
                        <button type="button"
                                id="notificationBtn"
                                class="profile-btn"
                                style="position:relative; width:30px; height:30px; padding:0; font-size:18px;"
                                title="알림">
                            🔔
                            <span id="notificationBadge"
                                style="display:none; position:absolute; top:-6px; right:-6px; min-width:16px; height:16px; padding:0 4px; border-radius:999px; background:#ef4444; color:white; font-size:10px; font-weight:800; line-height:16px; text-align:center;">
                            </span>
                        </button>
                        <div id="notificationDropdown"
                            style="display:none; position:absolute; top:46px; right:120px; width:320px; background:var(--bg-secondary); border:1px solid var(--border); border-radius:14px; box-shadow:0 16px 40px rgba(0,0,0,0.16); z-index:99999; overflow:hidden;">
                            <div style="padding:14px 16px; font-weight:800; border-bottom:1px solid var(--border); display:flex; justify-content:space-between; align-items:center;">
                                <span>알림</span>
                                <button type="button" id="notificationReadBtn"
                                        style="font-size:11px; color:var(--accent); font-weight:700;">
                                    모두 읽음
                                </button>
                            </div>
                            <div id="notificationList" style="max-height:320px; overflow-y:auto;">
                                <div style="padding:18px; text-align:center; color:#9ca3af; font-size:13px;">알림을 불러오는 중...</div>
                            </div>
                        </div>   
                        <span class="text-xs font-bold text-gray-700">${sessionScope.user.name}님</span>
                        <div class="h-3 w-px bg-gray-300 mx-1"></div>
                        <a href="${pageContext.request.contextPath}/user/logout" onclick="return confirm('로그아웃 하시겠습니까?');" class="text-xs font-bold text-gray-400 hover:text-red-500 transition-colors">로그아웃</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="flex items-center gap-2">
                        <a href="${pageContext.request.contextPath}/user/login"
                           class="text-sm font-semibold px-4 py-2 rounded-lg border-2 hover:bg-gray-50 transition-all"
                           style="border-color: var(--border); color: var(--text-primary);">로그인</a>
                        <a href="${pageContext.request.contextPath}/user/register"
                           class="text-sm font-semibold px-4 py-2 rounded-lg transition-all"
                           style="background: var(--accent); color: white;">회원가입</a>
                    </div>
                </c:otherwise>
            </c:choose>

        </div>
    </div>
</nav>

<!-- 우측 하단 고정 챗봇 버튼 -->
<div class="chatbot-btn" onclick="toggleChatbot()" title="AI 투자 비서">
    <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path></svg>
</div>

<!-- 챗봇 위젯 -->
<div id="chatbotWidget" class="chatbot-widget hidden">
    <div class="chat-header">
        <div class="flex items-center gap-2">
            <div class="w-2 h-2 bg-green-400 rounded-full animate-pulse"></div>
            <span class="font-bold text-sm">AI 투자 비서</span>
        </div>
        <button onclick="toggleChatbot()" class="hover:text-gray-200">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
        </button>
    </div>
    <div class="chat-messages" id="chatMessages">
        <div class="msg ai">안녕하세요! 무엇을 도와드릴까요? 종목 분석이나 투자 조언이 필요하시면 말씀해 주세요.</div>
    </div>
    <div class="chat-input-area">
        <input type="text" id="chatInput" placeholder="질문을 입력하세요..." onkeypress="if(event.keyCode==13) sendMessage()">
        <button onclick="sendMessage()">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="22" y1="2" x2="11" y2="13"></line><polygon points="22 2 15 22 11 13 2 9 22 2"></polygon></svg>
        </button>
    </div>
</div>

<style>
    .chatbot-widget {
        position: fixed;
        bottom: 100px;
        right: 30px;
        width: 360px;
        height: 500px;
        background: white;
        border-radius: 20px;
        box-shadow: 0 10px 40px rgba(0,0,0,0.15);
        display: flex;
        flex-direction: column;
        overflow: hidden;
        z-index: 10000;
        transform-origin: bottom right;
        transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
    }
    .chatbot-widget.hidden {
        opacity: 0;
        transform: scale(0.8) translateY(20px);
        pointer-events: none;
    }
    .chat-header {
        background: var(--accent);
        color: white;
        padding: 16px 20px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        cursor: move;
        user-select: none;
    }
    .chatbot-widget.dragging {
        transition: none;
    }
    .chat-messages {
        flex: 1;
        padding: 20px;
        overflow-y: auto;
        background: #F9FAFB;
        display: flex;
        flex-direction: column;
        gap: 12px;
    }
    .msg {
        max-width: 85%;
        padding: 10px 14px;
        border-radius: 15px;
        font-size: 0.9rem;
        line-height: 1.5;
    }
    .msg.ai {
        background: white;
        color: #111;
        align-self: flex-start;
        border-bottom-left-radius: 4px;
        box-shadow: 0 2px 5px rgba(0,0,0,0.05);
    }
    .msg.user {
        background: var(--accent);
        color: white;
        align-self: flex-end;
        border-bottom-right-radius: 4px;
    }
    .chat-input-area {
        padding: 16px;
        background: white;
        border-top: 1px solid var(--border);
        display: flex;
        gap: 10px;
    }
    .chat-input-area input {
        flex: 1;
        border: none;
        outline: none;
        font-size: 0.9rem;
    }
    .chat-input-area button {
        color: var(--accent);
        transition: transform 0.2s;
    }
    .chat-input-area button:hover {
        transform: scale(1.1);
    }
</style>

<!-- 실시간 시계 및 챗봇 스크립트 -->
<script>
    function updateClock() {
        const now = new Date();
        const options = { timeZone: 'Asia/Seoul', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false };
        const formatter = new Intl.DateTimeFormat('ko-KR', options);
        let timeString = formatter.format(now);
        timeString = timeString.replace(/\.\s/g, '/').replace(/\./g, '');
        const el = document.getElementById('koreaTime');
        if (el) el.textContent = "KST " + timeString;
    }
    setInterval(updateClock, 1000);
    updateClock();

    function toggleChatbot() {
        const widget = document.getElementById('chatbotWidget');
        widget.classList.toggle('hidden');
        // 열릴 때 위치 초기화 (옵션: 항상 우측 하단에 뜨게 하려면 아래 주석 해제)
        // widget.style.bottom = "100px";
        // widget.style.right = "30px";
        // widget.style.left = "auto";
        // widget.style.top = "auto";
    }

    // 드래그 기능 구현
    (function() {
        const widget = document.getElementById('chatbotWidget');
        const header = widget.querySelector('.chat-header');
        let isDragging = false;
        let offsetX, offsetY;

        header.addEventListener('mousedown', (e) => {
            if (e.target.closest('button')) return; // 버튼 클릭 시 드래그 방지
            
            isDragging = true;
            widget.classList.add('dragging');
            
            const rect = widget.getBoundingClientRect();
            offsetX = e.clientX - rect.left;
            offsetY = e.clientY - rect.top;
            
            document.addEventListener('mousemove', onMouseMove);
            document.addEventListener('mouseup', onMouseUp);
        });

        function onMouseMove(e) {
            if (!isDragging) return;
            
            let x = e.clientX - offsetX;
            let y = e.clientY - offsetY;
            
            // 화면 경계 처리
            const maxX = window.innerWidth - widget.offsetWidth;
            const maxY = window.innerHeight - widget.offsetHeight;
            x = Math.max(0, Math.min(x, maxX));
            y = Math.max(0, Math.min(y, maxY));
            
            widget.style.left = x + 'px';
            widget.style.top = y + 'px';
            widget.style.bottom = 'auto';
            widget.style.right = 'auto';
        }

        function onMouseUp() {
            isDragging = false;
            widget.classList.remove('dragging');
            document.removeEventListener('mousemove', onMouseMove);
            document.removeEventListener('mouseup', onMouseUp);
        }
    })();

    const CHAT_HISTORY_KEY = 'sentistock_chat_history';

function saveChatHistory() {
    const chatMessages = document.getElementById('chatMessages');
    if (!chatMessages) return;

    const messages = [];
    chatMessages.querySelectorAll('.msg').forEach(msg => {
        messages.push({
            role: msg.classList.contains('user') ? 'user' : 'ai',
            text: msg.textContent
        });
    });

    localStorage.setItem(CHAT_HISTORY_KEY, JSON.stringify(messages));
}

function restoreChatHistory() {
    const chatMessages = document.getElementById('chatMessages');
    if (!chatMessages) return;

    const saved = localStorage.getItem(CHAT_HISTORY_KEY);
    if (!saved) return;

    try {
        const messages = JSON.parse(saved);
        chatMessages.innerHTML = '';

        messages.forEach(m => {
            const div = document.createElement('div');
            div.className = 'msg ' + m.role;
            div.textContent = m.text;
            chatMessages.appendChild(div);
        });

        chatMessages.scrollTop = chatMessages.scrollHeight;
    } catch (e) {
        console.error('챗봇 기록 복원 실패:', e);
    }
}

function showChatToast(message) {
    let toast = document.getElementById('chatToast');

    if (!toast) {
        toast = document.createElement('div');
        toast.id = 'chatToast';
        toast.style.position = 'fixed';
        toast.style.right = '24px';
        toast.style.bottom = '96px';
        toast.style.background = 'var(--accent)';
        toast.style.color = '#fff';
        toast.style.padding = '12px 16px';
        toast.style.borderRadius = '12px';
        toast.style.fontSize = '13px';
        toast.style.fontWeight = '700';
        toast.style.boxShadow = '0 10px 25px rgba(0,0,0,0.2)';
        toast.style.zIndex = '99999';
        toast.style.cursor = 'pointer';
        document.body.appendChild(toast);

        toast.onclick = function () {
            const widget = document.getElementById('chatbotWidget');
            if (widget) widget.classList.remove('hidden');
            toast.style.display = 'none';
        };
    }

    toast.textContent = message;
    toast.style.display = 'block';

    setTimeout(() => {
        toast.style.display = 'none';
    }, 4000);
}

async function sendMessage() {
    const input = document.getElementById('chatInput');
    const text = input.value.trim();
    if (!text) return;

    const chatMessages = document.getElementById('chatMessages');

    const userMsg = document.createElement('div');
    userMsg.className = 'msg user';
    userMsg.textContent = text;
    chatMessages.appendChild(userMsg);

    input.value = '';
    chatMessages.scrollTop = chatMessages.scrollHeight;
    saveChatHistory();

    const aiMsg = document.createElement('div');
    aiMsg.className = 'msg ai';
    aiMsg.textContent = '답변 생성 중...';
    chatMessages.appendChild(aiMsg);
    chatMessages.scrollTop = chatMessages.scrollHeight;
    saveChatHistory();

    try {
        const response = await fetch('http://localhost:8002/chat', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                question: text,
                context: {
                    service: 'SentiStock',
                    page: window.location.pathname
                }
            })
        });

        if (!response.ok) {
            throw new Error('챗봇 서버 응답 오류');
        }

        const data = await response.json();
        aiMsg.textContent = data.answer || '답변을 가져오지 못했습니다.';
        saveChatHistory();

        const widget = document.getElementById('chatbotWidget');
        if (widget && widget.classList.contains('hidden')) {
            showChatToast('챗봇 답변이 도착했습니다.');
        }

    } catch (error) {
        console.error(error);
        aiMsg.textContent = '챗봇 서버에 연결할 수 없습니다. sentistock_chatbot 서버가 실행 중인지 확인해 주세요.';
        saveChatHistory();
    }

    chatMessages.scrollTop = chatMessages.scrollHeight;
}

    window.addEventListener('DOMContentLoaded', () => {
        restoreChatHistory();
    });

    const stockInput = document.getElementById('stockSearchInput');
    const suggestBox = document.getElementById('stockSuggestBox');
    let suggestTimer = null;

    if (stockInput && suggestBox) {
        stockInput.addEventListener('input', function () {
            const keyword = this.value.trim();

            clearTimeout(suggestTimer);

            if (keyword.length < 1) {
                suggestBox.style.display = 'none';
                suggestBox.innerHTML = '';
                return;
            }

            suggestTimer = setTimeout(async () => {
                try {
                    const res = await fetch('http://localhost:8001/suggest?keyword=' + encodeURIComponent(keyword));
                    if (!res.ok) return;

                    const data = await res.json();
                    const items = data.items || [];

                    if (items.length === 0) {
                        suggestBox.style.display = 'none';
                        suggestBox.innerHTML = '';
                        return;
                    }

                    suggestBox.innerHTML = items.map(item =>
                        '<div class="suggest-item" data-symbol="' + item.symbol + '" ' +
                        'style="padding:10px 12px; cursor:pointer; font-size:13px; color:var(--text-primary); border-bottom:1px solid var(--border);">' +
                        '<b>' + item.name + '</b> <span style="color:var(--text-secondary); font-size:12px;">' + item.symbol + '</span>' +
                        '</div>'
                    ).join('');

                    suggestBox.style.display = 'block';

                } catch (e) {
                    console.error('자동완성 조회 실패:', e);
                }
            }, 200);
        });

        suggestBox.addEventListener('click', function (e) {
            const item = e.target.closest('.suggest-item');
            if (!item) return;

            stockInput.value = item.dataset.symbol;
            suggestBox.style.display = 'none';
            stockInput.closest('form').submit();
        });

        document.addEventListener('click', function (e) {
            if (!stockInput.contains(e.target) && !suggestBox.contains(e.target)) {
                suggestBox.style.display = 'none';
            }
        });
    }
async function loadNotifications() {
    const badge = document.getElementById('notificationBadge');
    const list = document.getElementById('notificationList');

    try {
        const res = await fetch('${pageContext.request.contextPath}/notifications?t=' + Date.now());
        if (!res.ok) return;

        const data = await res.json();
        const count = Number(data.count || 0);
        const items = data.items || [];

        if (badge) {
            if (count <= 0) {
                badge.style.display = 'none';
                badge.textContent = '';
            } else {
                badge.style.display = 'inline-block';
                badge.textContent = count > 9 ? '9+' : String(count);
            }
        }

        if (list) {
            if (items.length === 0) {
                list.innerHTML = '<div style="padding:22px; text-align:center; color:#9ca3af; font-size:13px;">새 알림이 없습니다.</div>';
            } else {
                list.innerHTML = items.map(item => {
                    const bg = item.read ? 'transparent' : 'rgba(253,111,34,0.08)';
                    const dot = item.read ? '' : '<span style="width:7px; height:7px; border-radius:50%; background:var(--accent); display:inline-block; margin-right:6px;"></span>';
                    const link = item.link || '${pageContext.request.contextPath}/';

                    return '<div class="notification-item" data-link="' + link + '" ' +
                           'style="padding:13px 16px; cursor:pointer; border-bottom:1px solid var(--border); background:' + bg + ';">' +
                           '<div style="font-size:13px; font-weight:700; color:var(--text-primary); line-height:1.5;">' +
                           dot + item.message +
                           '</div>' +
                           '<div style="font-size:11px; color:#9ca3af; margin-top:4px;">' + item.createdAt + '</div>' +
                           '</div>';
                }).join('');
            }
        }

    } catch (e) {
        console.error('알림 조회 실패:', e);
    }
}

async function markNotificationsRead() {
    try {
        await fetch('${pageContext.request.contextPath}/notifications', {
            method: 'POST'
        });
        await loadNotifications();
    } catch (e) {
        console.error('알림 읽음 처리 실패:', e);
    }
}

const notificationBtn = document.getElementById('notificationBtn');
const notificationDropdown = document.getElementById('notificationDropdown');
const notificationReadBtn = document.getElementById('notificationReadBtn');

if (notificationBtn && notificationDropdown) {
    notificationBtn.addEventListener('click', async function (e) {
        e.stopPropagation();

        const isOpen = notificationDropdown.style.display === 'block';
        notificationDropdown.style.display = isOpen ? 'none' : 'block';

        if (!isOpen) {
            await loadNotifications();
        }
    });
}

if (notificationReadBtn) {
    notificationReadBtn.addEventListener('click', async function (e) {
        e.stopPropagation();
        await markNotificationsRead();
    });
}

document.addEventListener('click', function (e) {
    if (notificationDropdown &&
        notificationBtn &&
        !notificationDropdown.contains(e.target) &&
        !notificationBtn.contains(e.target)) {
        notificationDropdown.style.display = 'none';
    }
});

document.addEventListener('click', function (e) {
    const item = e.target.closest('.notification-item');
    if (!item) return;

    const link = item.dataset.link;
    if (link) {
        markNotificationsRead().then(() => {
            location.href = link;
        });
    }
});

window.addEventListener('DOMContentLoaded', () => {
    loadNotifications();
    setInterval(loadNotifications, 10000);
});
</script>