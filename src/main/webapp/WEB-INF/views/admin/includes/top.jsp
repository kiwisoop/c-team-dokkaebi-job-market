<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://www.springframework.org/security/tags" prefix="sec" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><c:out value="${param.title}"/> - 관리자 - 목깨비의 취업시장</title>
<link rel="stylesheet" href="<c:url value='/resources/front/css/style.css'/>">
<link rel="icon" type="image/png" href="<c:url value='/resources/front/img/favicon.png'/>">
<style>
  .admin-tabs { display: flex; flex-wrap: wrap; gap: 8px; margin: 0 0 24px; padding: 0; list-style: none; }
  .admin-tabs a { display: block; padding: 10px 18px; border: 1px solid var(--line, #d9dee5); border-radius: 999px; color: var(--text, #222); text-decoration: none; font-weight: 600; background: #fff; }
  .admin-tabs a.on { background: var(--primary, #1d4ed8); border-color: var(--primary, #1d4ed8); color: #fff; }
  .admin-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 16px; margin-bottom: 24px; }
  .admin-stats .card b { display: block; font-size: 2rem; margin-top: 6px; }
  .admin-table th, .admin-table td { padding: 10px 12px; border-bottom: 1px solid var(--line, #e3e7ec); text-align: left; }
  .admin-table th { background: #f4f6f9; }
  .admin-table td.c, .admin-table th.c { text-align: center; white-space: nowrap; }
  .admin-msg { margin-bottom: 20px; padding: 14px 18px; border-radius: 8px; border: 1px solid #bfe0c8; background: #e8f5ec; }
  .admin-msg.err { border-color: #f0c0c0; background: #fdeeee; }
  .admin-form .field { margin-bottom: 14px; }
  .admin-row { display: grid; gap: 0 16px; }
  .admin-row.two { grid-template-columns: 1fr 1fr; }
  .admin-row.three { grid-template-columns: repeat(3, 1fr); }
  .admin-row.four { grid-template-columns: repeat(4, 1fr); }
  @media (max-width: 860px) { .admin-row.two, .admin-row.three, .admin-row.four { grid-template-columns: 1fr; } }
  .admin-form .field label { display: block; margin-bottom: 6px; font-weight: 600; }
  .admin-form input[type=number], .admin-form input[type=date] { width: 100%; box-sizing: border-box; padding: 10px 12px; border: 1px solid var(--line-input, #b9c1ca); border-radius: var(--radius, 6px); font-size: 1rem; font-family: inherit; background: #fff; color: var(--text, #222); min-height: 44px; }
  .admin-form textarea, .admin-form select { width: 100%; box-sizing: border-box; padding: 10px 12px; border: 1px solid var(--line-input, #b9c1ca); border-radius: var(--radius, 6px); font-size: 1rem; font-family: inherit; background: #fff; color: var(--text, #222); }
  .admin-form textarea { resize: vertical; line-height: 1.6; }
  .admin-form select { min-height: 44px; }
  .admin-form input:focus { outline: 2px solid var(--primary, #1d4ed8); outline-offset: -1px; }
  .admin-stats .card, .admin-stats .card + .card { margin-top: 0; }
</style>
</head>
<body>
<header class="site-header">
  <a class="skip-link" href="#main">본문 바로가기</a>
  <div class="util-bar">
    <div class="container">
      <p class="util-desc">목포대 재학생·졸업생을 위한 통합 취업정보 서비스</p>
      <div class="util-menu">
        <div class="acct">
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
        <a href="<c:url value='/alerts'/>">맞춤 알림</a>
        <a href="<c:url value='/resources/front/about.html'/>">서비스 소개</a>
        <a href="<c:url value='/admin/main'/>" class="active" aria-current="page">관리자</a>
      </nav>
    </div>
  </div>
</header>

<div class="page-head">
  <div class="container">
    <nav class="breadcrumb" aria-label="현재 위치"><ol><li><a href="<c:url value='/'/>">홈</a></li><li><a href="<c:url value='/admin/main'/>">관리자</a></li><li aria-current="page"><c:out value="${param.title}"/></li></ol></nav>
    <h1><c:out value="${param.title}"/></h1>
    <p><span class="tag orange">관리자 전용</span></p>
  </div>
</div>

<main class="container page" id="main" tabindex="-1">
  <ul class="admin-tabs" aria-label="관리자 메뉴">
    <li><a href="<c:url value='/admin/main'/>" class="${param.active == 'main' ? 'on' : ''}">대시보드</a></li>
    <li><a href="<c:url value='/admin/notice'/>" class="${param.active == 'notice' ? 'on' : ''}">메시지 발송</a></li>
    <li><a href="<c:url value='/admin/job/register'/>" class="${param.active == 'job' ? 'on' : ''}">공고 등록</a></li>
    <li><a href="<c:url value='/admin/members'/>" class="${param.active == 'members' ? 'on' : ''}">회원 목록</a></li>
  </ul>

  <c:if test="${not empty message}"><div class="admin-msg" role="status"><c:out value="${message}"/></div></c:if>
  <c:if test="${not empty error}"><div class="admin-msg err" role="alert"><c:out value="${error}"/></div></c:if>
