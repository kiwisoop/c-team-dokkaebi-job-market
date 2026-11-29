<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://www.springframework.org/security/tags" prefix="sec" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>맞춤 알림 - 목깨비의 취업시장</title>
<link rel="stylesheet" href="<c:url value='/resources/front/css/style.css'/>">
<link rel="icon" type="image/png" href="<c:url value='/resources/front/img/favicon.png'/>">
</head>
<body>
<header class="site-header">
  <a class="skip-link" href="#main">본문 바로가기</a>
  <div class="util-bar">
    <div class="container">
      <p class="util-desc">목포대 재학생·졸업생을 위한 통합 취업정보 서비스</p>
      <div class="util-menu">
        <div class="acct">
          <sec:authorize access="isAnonymous()">
            <a href="<c:url value='/member/login'/>">로그인</a>
            <a href="<c:url value='/member/signup'/>">회원가입</a>
          </sec:authorize>
          <sec:authorize access="isAuthenticated()">
            <span class="user-name"><sec:authentication property="principal.member.username"/>님</span>
            <form action="<c:url value='/logout'/>" method="post" style="display:inline;">
              <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
              <a href="#" onclick="this.closest('form').submit();return false;">로그아웃</a>
            </form>
          </sec:authorize>
        </div>
      </div>
    </div>
  </div>
  <div class="gnb-wrap">
    <div class="container">
      <a class="logo" href="<c:url value='/'/>">
        <img class="emblem" src="<c:url value='/resources/front/img/mascot.png'/>" alt="" width="143" height="160">
        <span>목깨비의 취업시장</span>
      </a>
      <button class="menu-btn" id="menu-btn" type="button" aria-label="주 메뉴 열기" aria-expanded="false" aria-controls="nav"><span></span><span></span><span></span></button>
      <nav class="nav" id="nav" aria-label="주 메뉴">
        <a href="<c:url value='/job/list'/>">채용정보</a>
        <a href="<c:url value='/board/list'/>">정보공유 게시판</a>
        <a href="<c:url value='/alerts'/>" class="active" aria-current="page">맞춤 알림</a>
        <a href="<c:url value='/resources/front/about.html'/>">서비스 소개</a>
        <sec:authorize access="hasRole('ROLE_ADMIN')"><a href="<c:url value='/admin/main'/>">관리자</a></sec:authorize>
      </nav>
    </div>
  </div>
</header>

<div class="page-head">
  <div class="container">
    <nav class="breadcrumb" aria-label="현재 위치"><ol><li><a href="<c:url value='/'/>">홈</a></li><li aria-current="page">맞춤 알림</li></ol></nav>
    <h1>맞춤 알림</h1>
    <p>관심 분야를 선택해 두면 새 공고가 등록될 때 알려 드립니다.</p>
  </div>
</div>
<main class="container page" id="main" tabindex="-1">
  <c:if test="${not empty message}">
    <div class="card" style="margin-bottom:20px; background:#e8f5ec; border-color:#bfe0c8;"><c:out value="${message}"/></div>
  </c:if>
  <div class="grid two">
    <section class="card" aria-labelledby="h-int">
      <div class="card-head"><h2 id="h-int">관심 분야 설정</h2></div>
      <p class="muted" style="margin-top:0">알림을 받을 분야를 모두 선택한 뒤 저장해 주세요.</p>
      <form action="<c:url value='/alerts/interests'/>" method="post">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <div class="chips" role="group" aria-labelledby="h-int">
          <c:forEach var="f" items="${fields}">
            <label class="chip"><input type="checkbox" name="field" value="<c:out value='${f}'/>" <c:if test="${interests.contains(f)}">checked</c:if>><span><c:out value="${f}"/></span></label>
          </c:forEach>
        </div>
        <div class="btn-row" style="margin-top:18px"><button type="submit" class="btn">관심 분야 저장</button></div>
      </form>
    </section>
    <section class="card" aria-labelledby="h-my">
      <div class="card-head">
        <h2 id="h-my">내 알림<c:if test="${unread > 0}"> (읽지 않음 ${unread})</c:if></h2>
        <form action="<c:url value='/alerts/readAll'/>" method="post" style="display:inline">
          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
          <button type="submit" class="btn small secondary">모두 읽음</button>
        </form>
      </div>
      <ul class="noti-list">
        <c:forEach var="n" items="${notis}">
          <li class="${n.isRead == 'N' ? 'unread' : ''}"><div>
            <span class="tag ${n.notiType == 'ADMIN' ? 'orange' : ''}"><c:choose><c:when test="${n.notiType == 'ADMIN'}">관리자</c:when><c:otherwise><c:out value="${n.field}"/></c:otherwise></c:choose></span>
            <div class="t"><a href="<c:url value='/alerts/go'><c:param name='id' value='${n.notiId}'/></c:url>"><c:out value="${n.title}"/></a></div>
            <div class="muted"><c:choose><c:when test="${n.notiType == 'ADMIN'}">관리자 메시지</c:when><c:otherwise>신규 공고 · <c:out value="${n.field}"/></c:otherwise></c:choose></div>
          </div><div class="when"><fmt:formatDate value="${n.createdAt}" pattern="yyyy-MM-dd HH:mm"/></div></li>
        </c:forEach>
        <c:if test="${empty notis}"><li class="empty" style="display:block">받은 알림이 없습니다.<br>관심 분야를 선택하면 새 공고 알림을 받을 수 있어요.</li></c:if>
      </ul>
    </section>
  </div>
</main>

<footer class="site-footer">
  <div class="container">
    <ul class="footer-links">
      <li><a href="<c:url value='/job/list'/>">채용정보</a></li>
      <li><a href="<c:url value='/board/list'/>">정보공유 게시판</a></li>
      <li><a href="<c:url value='/alerts'/>">맞춤 알림</a></li>
      <li><a href="<c:url value='/resources/front/about.html'/>">서비스 소개</a></li>
    </ul>
    <div class="footer-brand">
      <img class="emblem" src="<c:url value='/resources/front/img/mascot.png'/>" alt="" width="143" height="160">
      <span>목깨비의 취업시장</span>
    </div>
    <div class="footer-info">
      <p>국립목포대학교 컴퓨터공학과 C팀 프로젝트</p>
      <p>화면 시연용 서비스입니다.</p>
    </div>
    <p class="copyright">© 2026 목깨비의 취업시장</p>
  </div>
</footer>
<script>
(function(){var b=document.getElementById('menu-btn'),n=document.getElementById('nav');if(!b||!n)return;
b.addEventListener('click',function(){var o=n.classList.toggle('open');b.setAttribute('aria-expanded',o);});})();
</script>
</body>
</html>
