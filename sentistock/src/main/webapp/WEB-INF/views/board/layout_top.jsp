<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/common/header.jsp" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/community.css">

<div class="community-container">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        
        <!-- 커뮤니티 전용 배너 헤더 -->
        <div class="community-header">
            <div class="logo-box">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="Logo">
                <div class="title">Sentistock Community</div>
            </div>
        </div>

        <div class="community-grid">
            <!-- 사이드바 -->
            <aside class="community-sidebar">
                
                <!-- 카페 정보 (프로필) -->
                <div class="sidebar-card profile-section">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <div class="avatar">👤</div>
                            <div class="name">${sessionScope.user.name}</div>
                            <div class="rank">골드 멤버</div>
                            <a href="${pageContext.request.contextPath}/board?action=write" class="btn-write">카페 글쓰기</a>
                        </c:when>
                        <c:otherwise>
                            <div class="avatar">?</div>
                            <div class="name">손님</div>
                            <div class="rank">로그인이 필요합니다</div>
                            <a href="${pageContext.request.contextPath}/user?action=login" class="btn-write">로그인 하기</a>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- 게시글 검색 -->
                <div class="sidebar-card">
                    <div class="section-title text-sm font-bold mb-3" style="color:#555;">게시글 검색</div>
                    <form action="${pageContext.request.contextPath}/board?action=list" method="get" class="sidebar-search">
                        <input type="text" name="keyword" placeholder="검색어를 입력하세요" value="${searchKeyword}">
                        <button type="submit" style="background:none; border:none; padding:0;">
                            <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                        </button>
                    </form>
                </div>

                <!-- 메뉴/카테고리 -->
                <div class="sidebar-card">
                    <div class="section-title text-sm font-bold mb-2" style="color:#555;">게시판 메뉴</div>
                    <ul class="sidebar-menu">
                        <li><a href="${pageContext.request.contextPath}/board?action=list" class="${empty filterSymbol ? 'active' : ''}">📋 전체글 보기</a></li>
                        <li><a href="${pageContext.request.contextPath}/board?action=list&keyword=공지">📢 카페 공지사항</a></li>
                        <hr class="my-3 border-gray-100">
                        <div class="text-xs text-gray-400 font-bold mb-2">실시간 인기 종목</div>
                        <c:forEach var="trend" items="${trendingStocks}">
                            <li><a href="${pageContext.request.contextPath}/board?action=list&symbol=${trend.symbol}">📈 ${trend.stockName}</a></li>
                        </c:forEach>
                    </ul>
                </div>

            </aside>

            <!-- 메인 컨텐츠 영역 시작 -->
            <main class="community-main-wrapper">
                
                <!-- 상단 유틸리티 (알림 등) -->
                <div class="community-top-bar">
                    <div class="util-item" title="알림">
                        <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path><path d="M13.73 21a2 2 0 0 1-3.46 0"></path></svg>
                        <span class="badge">3</span>
                    </div>
                    <div class="util-item" title="채팅">
                        <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m3 21 1.9-5.7a8.5 8.5 0 1 1 3.8 3.8z"></path></svg>
                    </div>
                </div>

                <div class="community-main">
