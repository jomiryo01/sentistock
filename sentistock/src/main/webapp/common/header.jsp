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
        // Î°úÍ∑∏???†Ï?(Remember Me) Ï≤òÎ¶¨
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
            --bg-primary:   #F9FAFB; /* ?ÑÏ£º ?∞Ìïú ?åÏÉâ Î∞∞Í≤Ω?ºÎ°ú Ïπ¥Îìú Íµ¨Î∂Ñ??Ï§?*/
            --bg-secondary: #FFFFFF;
            --bg-tertiary:  #F3F4F6;
            --text-primary: #000000;
            --text-secondary:#4B5563;
            --accent:       #fd6f22;
            --accent-hover: #e05e19;
            --border:       #E5E7EB;
            --card-shadow:  0 4px 12px rgba(0,0,0,0.05);
            --positive:     #ef4444; /* ?úÍµ≠???ÅÏäπ ?âÏÉÅ(Îπ®Í∞ï) */
            --negative:     #3b82f6; /* ?úÍµ≠???òÎùΩ ?âÏÉÅ(?åÎûë) */
            --neutral:      #94A3B8; /* Ï§ëÎ¶Ω ?âÏÉÅ */
        }
        * { font-family: 'Inter', sans-serif; }
        body { background-color: var(--bg-primary); color: var(--text-primary); }

        /* ?§ÎπÑÍ≤åÏù¥??*/
        .navbar {
            background-color: var(--bg-secondary);
            border-bottom: 1px solid var(--border);
            box-shadow: 0 2px 4px rgba(0,0,0,0.02);
            height: 70px;
        }
        
        /* Î°úÍ≥† ?ÅÏó≠ */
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

        /* ?úÍ≥Ñ */
        .clock-display {
            font-size: 0.85rem;
            font-weight: 500;
            color: var(--text-secondary);
            background: var(--bg-tertiary);
            padding: 4px 10px;
            border-radius: 6px;
        }

        /* Í≤Ä?âÏ∞Ω (?§Îçî?? */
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

        /* ?úÎ°≠?§Ïö¥ Î©îÎâ¥ */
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

        /* Î≤ÑÌäº */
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

        /* ?ÑÎ°ú??Î∞?Ï±óÎ¥á */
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

        /* Í≥µÌÜµ Ïπ¥Îìú ?§Ì???*/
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

<!-- ====== ?§ÎπÑÍ≤åÏù¥??(investing.com ?§Ì??? ====== -->
<nav class="navbar sticky top-0 z-50 flex items-center">
    <div class="w-full max-w-screen-2xl mx-auto px-4 sm:px-6 lg:px-8 flex items-center justify-between">
        
        <!-- Ï¢åÏ∏°: Î°úÍ≥† Î∞?Íµ?Ç¥?úÍ∞Å -->
        <div class="flex items-center gap-6">
            <a href="${pageContext.request.contextPath}/" class="nav-logo">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="S Logo" onerror="this.style.display='none'">
                <div><span>Senti</span>stock</div>
            </a>
            <div class="clock-display hidden md:block" id="koreaTime">
                <!-- JS?êÏÑú Ï±ÑÏ? -->
            </div>
        </div>

        <!-- Ï§ëÏïô: Ï£ºÏãù Í≤Ä?âÏ∞Ω -->
        <form action="${pageContext.request.contextPath}/search" method="get" class="header-search hidden sm:block">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="11" cy="11" r="8"></circle>
                <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
            </svg>
            <input type="text" name="symbol" placeholder="Ï¢ÖÎ™©Î™??êÎäî ÏΩîÎìú Í≤Ä??(?? 005930)" autocomplete="off" required>
        </form>

        <!-- ?∞Ï∏°: Î©îÎâ¥, Ïª§Î??àÌã∞, ?ÑÎ°ú?? Ï±óÎ¥á -->
        <div class="flex items-center gap-4">
            
            <!-- ÎßàÏù¥?òÏù¥ÏßÄ ?úÎ°≠?§Ïö¥ -->
            <div class="dropdown">
                <button class="dropdown-btn">
                    ÎßàÏù¥?òÏù¥ÏßÄ
                    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 12 15 18 9"></polyline></svg>
                </button>
                <div class="dropdown-content">
                    <a href="${pageContext.request.contextPath}/watchlist?action=list">‚≠???Í¥Ä?¨Î™©Î°?/a>
                    <a href="${pageContext.request.contextPath}/">?ìä Í∞êÏÑ± ?Ä?úÎ≥¥??/a>
                    <a href="#" onclick="alert('?¥Ïä§ ?òÏù¥ÏßÄ??Ï§ÄÎπ?Ï§ëÏûÖ?àÎã§.'); return false;">?ì∞ ?¥Ïä§</a>
                </div>
            </div>

            <!-- Ïª§Î??àÌã∞ Î≤ÑÌäº -->
            <a href="${pageContext.request.contextPath}/board/list" class="btn-community hidden md:block">
                Ïª§Î??àÌã∞
            </a>

            <!-- Íµ¨Î∂Ñ??-->
            <div class="h-6 w-px bg-gray-200 mx-1"></div>

            <!-- ?ÑÎ°ú??Î∞??∏Ï¶ù -->
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <div class="flex items-center gap-3 bg-[color:var(--bg-tertiary)] pl-1 pr-3 py-1 rounded-full border border-[color:var(--border)]">
                        <a href="${pageContext.request.contextPath}/user/profile" class="profile-btn" style="padding:0; overflow:hidden; width:30px; height:30px;" title="???ÑÎ°ú???§Ï†ï">
                            <c:choose>
                                <c:when test="${not empty sessionScope.user.profileImage}">
                                    <img src="${pageContext.request.contextPath}/uploads/profiles/${sessionScope.user.profileImage}" alt="?ÑÎ°ú?? class="w-full h-full object-cover">
                                </c:when>
                                <c:otherwise>
                                    <img src="https://ui-avatars.com/api/?name=${sessionScope.user.name}&background=fd6f22&color=fff&font-size=0.4" alt="?ÑÎ°ú?? class="w-full h-full object-cover">
                                </c:otherwise>
                            </c:choose>
                        </a>
                        <span class="text-xs font-bold text-gray-700">${sessionScope.user.name}??/span>
                        <div class="h-3 w-px bg-gray-300 mx-1"></div>
                        <a href="${pageContext.request.contextPath}/user/logout" onclick="return confirm('Î°úÍ∑∏?ÑÏõÉ ?òÏãúÍ≤†Ïäµ?àÍπå?');" class="text-xs font-bold text-gray-400 hover:text-red-500 transition-colors">Î°úÍ∑∏?ÑÏõÉ</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="flex items-center gap-2">
                        <a href="${pageContext.request.contextPath}/user/login"
                           class="text-sm font-semibold px-4 py-2 rounded-lg border-2 hover:bg-gray-50 transition-all"
                           style="border-color: var(--border); color: var(--text-primary);">Î°úÍ∑∏??/a>
                        <a href="${pageContext.request.contextPath}/user/register"
                           class="text-sm font-semibold px-4 py-2 rounded-lg transition-all"
                           style="background: var(--accent); color: white;">?åÏõêÍ∞Ä??/a>
                    </div>
                </c:otherwise>
            </c:choose>

        </div>
    </div>
</nav>

<!-- ?∞Ï∏° ?òÎã® Í≥†Ï†ï Ï±óÎ¥á Î≤ÑÌäº -->
<div class="chatbot-btn" onclick="toggleChatbot()" title="AI ?¨Ïûê ÎπÑÏÑú">
    <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path></svg>
</div>

<!-- Ï±óÎ¥á ?ÑÏ†Ø -->
<div id="chatbotWidget" class="chatbot-widget hidden">
    <div class="chat-header">
        <div class="flex items-center gap-2">
            <div class="w-2 h-2 bg-green-400 rounded-full animate-pulse"></div>
            <span class="font-bold text-sm">AI ?¨Ïûê ÎπÑÏÑú</span>
        </div>
        <button onclick="toggleChatbot()" class="hover:text-gray-200">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
        </button>
    </div>
    <div class="chat-messages" id="chatMessages">
        <div class="msg ai">?àÎÖï?òÏÑ∏?? Î¨¥Ïóá???ÑÏ??úÎ¶¥ÍπåÏöî? Ï¢ÖÎ™© Î∂ÑÏÑù?¥ÎÇò ?¨Ïûê Ï°∞Ïñ∏???ÑÏöî?òÏãúÎ©?ÎßêÏ???Ï£ºÏÑ∏??</div>
    </div>
    <div class="chat-input-area">
        <input type="text" id="chatInput" placeholder="ÏßàÎ¨∏???ÖÎ†•?òÏÑ∏??.." onkeypress="if(event.keyCode==13) sendMessage()">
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

<!-- ?§ÏãúÍ∞??úÍ≥Ñ Î∞?Ï±óÎ¥á ?§ÌÅ¨Î¶ΩÌä∏ -->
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
        // ?¥Î¶¥ ???ÑÏπò Ï¥àÍ∏∞??(?µÏÖò: ??ÉÅ ?∞Ï∏° ?òÎã®???®Í≤å ?òÎ†§Î©??ÑÎûò Ï£ºÏÑù ?¥Ï†ú)
        // widget.style.bottom = "100px";
        // widget.style.right = "30px";
        // widget.style.left = "auto";
        // widget.style.top = "auto";
    }

    // ?úÎûòÍ∑?Í∏∞Îä• Íµ¨ÌòÑ
    (function() {
        const widget = document.getElementById('chatbotWidget');
        const header = widget.querySelector('.chat-header');
        let isDragging = false;
        let offsetX, offsetY;

        header.addEventListener('mousedown', (e) => {
            if (e.target.closest('button')) return; // Î≤ÑÌäº ?¥Î¶≠ ???úÎûòÍ∑?Î∞©Ï?
            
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
            
            // ?îÎ©¥ Í≤ΩÍ≥Ñ Ï≤òÎ¶¨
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

    function sendMessage() {
        const input = document.getElementById('chatInput');
        const text = input.value.trim();
        if (!text) return;

        const chatMessages = document.getElementById('chatMessages');
        
        // ?¨Ïö©??Î©îÏãúÏßÄ Ï∂îÍ?
        const userMsg = document.createElement('div');
        userMsg.className = 'msg user';
        userMsg.textContent = text;
        chatMessages.appendChild(userMsg);
        
        input.value = '';
        chatMessages.scrollTop = chatMessages.scrollHeight;

        // Í∞ÄÏß?AI ?ëÎãµ (Ï∂îÌõÑ API ?∞Îèô Í∞Ä??
        setTimeout(() => {
            const aiMsg = document.createElement('div');
            aiMsg.className = 'msg ai';
            aiMsg.textContent = "Î∂ÑÏÑù Í≤∞Í≥ºÎ•??ùÏÑ± Ï§ëÏûÖ?àÎã§... ?†ÏãúÎß?Í∏∞Îã§?§Ï£º?∏Ïöî. (?ÑÏû¨??UI ?åÏä§??Î™®Îìú?ÖÎãà??";
            chatMessages.appendChild(aiMsg);
            chatMessages.scrollTop = chatMessages.scrollHeight;
        }, 800);
    }
</script>
