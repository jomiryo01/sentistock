<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/common/header.jsp" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/community.css">

<div class="community-container">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        
        <!-- Ïª§Î??àÌã∞ ?ÑÏö© Î∞∞ÎÑà ?§Îçî -->
        <div class="community-header">
            <div class="logo-box">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="Logo">
                <div class="title">Sentistock Community</div>
            </div>
        </div>

        <div class="community-grid">
            <!-- ?¨Ïù¥?úÎ∞î -->
            <aside class="community-sidebar">
                
                <!-- Ïπ¥Ìéò ?ïÎ≥¥ (?ÑÎ°ú?? -->
                <div class="sidebar-card profile-section">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <div class="avatar">?ë§</div>
                            <div class="name">${sessionScope.user.name}</div>
                            <div class="rank">Í≥®Îìú Î©§Î≤Ñ</div>
                            <a href="${pageContext.request.contextPath}/board/write" class="btn-write">Ïπ¥Ìéò Í∏Ä?∞Í∏∞</a>
                        </c:when>
                        <c:otherwise>
                            <div class="avatar">?</div>
                            <div class="name">?êÎãò</div>
                            <div class="rank">Î°úÍ∑∏?∏Ïù¥ ?ÑÏöî?©Îãà??/div>
                            <a href="${pageContext.request.contextPath}/user?action=login" class="btn-write">Î°úÍ∑∏???òÍ∏∞</a>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Í≤åÏãúÍ∏Ä Í≤Ä??-->
                <div class="sidebar-card">
                    <div class="section-title text-sm font-bold mb-3" style="color:#555;">Í≤åÏãúÍ∏Ä Í≤Ä??/div>
                    <form action="${pageContext.request.contextPath}/board/list" method="get" class="sidebar-search">
                        <input type="text" name="keyword" placeholder="Í≤Ä?âÏñ¥Î•??ÖÎ†•?òÏÑ∏?? value="${searchKeyword}">
                        <button type="submit" style="background:none; border:none; padding:0;">
                            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                        </button>
                    </form>
                </div>

                <!-- Î©îÎâ¥/Ïπ¥ÌÖåÍ≥†Î¶¨ -->
                <div class="sidebar-card">
                    <div class="section-title text-sm font-bold mb-2" style="color:#555;">Í≤åÏãú??Î©îÎâ¥</div>
                    <ul class="sidebar-menu">
                        <li><a href="${pageContext.request.contextPath}/board/list" class="${empty filterSymbol ? 'active' : ''}">?ìã ?ÑÏ≤¥Í∏Ä Î≥¥Í∏∞</a></li>
                        <li><a href="${pageContext.request.contextPath}/board/list?keyword=Í≥µÏ?">?ì¢ Ïπ¥Ìéò Í≥µÏ??¨Ìï≠</a></li>
                        <hr class="my-3 border-gray-100">
                        <div class="text-xs text-gray-400 font-bold mb-2">?§ÏãúÍ∞??∏Í∏∞ Ï¢ÖÎ™©</div>
                        <c:forEach var="trend" items="${trendingStocks}">
                            <li><a href="${pageContext.request.contextPath}/board/list?symbol=${trend.symbol}">?ìà ${trend.stockName}</a></li>
                        </c:forEach>
                    </ul>
                </div>

            </aside>

            <!-- Î©îÏù∏ Ïª®ÌÖêÏ∏??ÅÏó≠ ?úÏûë -->
            <main class="community-main-wrapper">
                
                <!-- ?ÅÎã® ?†Ìã∏Î¶¨Ìã∞ (?åÎ¶º ?? -->
                <div class="community-top-bar">
                    <div class="util-item" title="?åÎ¶º">
                        <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path><path d="M13.73 21a2 2 0 0 1-3.46 0"></path></svg>
                        <span class="badge">3</span>
                    </div>
                    <div class="util-item" title="Ï±ÑÌåÖ">
                        <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m3 21 1.9-5.7a8.5 8.5 0 1 1 3.8 3.8z"></path></svg>
                    </div>
                </div>

                <div class="community-main">
