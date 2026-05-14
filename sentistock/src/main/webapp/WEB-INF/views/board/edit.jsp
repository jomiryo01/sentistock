<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="layout_top.jsp" />

<div class="mb-8">
    <h1 class="text-2xl font-extrabold">?�️ 게시글 ?�정</h1>
    <p class="text-gray-400 text-sm mt-1">?�용???�정?�고 ?�록??주세??</p>
</div>

<form action="${pageContext.request.contextPath}/board/edit" method="post" class="flex flex-col gap-5">
    <input type="hidden" name="postId" value="${post.postId}">
    
    <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div class="md:col-span-1">
            <label class="block text-sm font-bold text-gray-700 mb-2">종목 코드 (?�택)</label>
            <input type="text" name="symbol" value="${post.symbol}" placeholder="?? 005930" 
                   class="w-full p-3 border border-gray-200 rounded-xl focus:border-accent outline-none transition-all">
        </div>
        <div class="md:col-span-3">
            <label class="block text-sm font-bold text-gray-700 mb-2">?�목</label>
            <input type="text" name="title" value="${post.title}" required placeholder="?�목???�력?�세?? 
                   class="w-full p-3 border border-gray-200 rounded-xl focus:border-accent outline-none transition-all">
        </div>
    </div>

    <div>
        <label class="block text-sm font-bold text-gray-700 mb-2">?�용</label>
        <textarea name="content" required placeholder="?�용???�력?�세??.." 
                  style="min-height: 400px;"
                  class="w-full p-5 border border-gray-200 rounded-xl focus:border-accent outline-none transition-all resize-none">${post.content}</textarea>
    </div>

    <div class="flex justify-end gap-3 mt-4">
        <a href="${pageContext.request.contextPath}/board/view?postId=${post.postId}" class="px-8 py-3 rounded-xl border border-gray-200 text-gray-500 hover:bg-gray-50 font-bold transition-all">취소</a>
        <button type="submit" class="px-10 py-3 rounded-xl bg-accent text-white font-bold shadow-lg hover:bg-[#e65a12] transform hover:-translate-y-1 transition-all">?�정 ?�료</button>
    </div>
</form>

<jsp:include page="layout_bottom.jsp" />
