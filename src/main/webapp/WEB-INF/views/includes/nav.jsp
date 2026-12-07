<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://www.springframework.org/security/tags" prefix="sec" %>
<%-- 주 메뉴 공통 조각. 사용: <jsp:include page="/WEB-INF/views/includes/nav.jsp"><jsp:param name="active" value="jobs"/></jsp:include> (jobs/board/alerts/admin) --%>
<div class="nav-item">
  <a href="<c:url value='/job/list'/>"${param.active == 'jobs' ? ' class="active" aria-current="page"' : ''}>채용정보</a>
  <button type="button" class="sub-toggle" aria-expanded="false" aria-label="채용정보 하위 메뉴 펼치기"><span aria-hidden="true"></span></button>
  <div class="sub">
    <div class="sub-col">
      <p class="sub-title">기업 구분</p>
      <ul>
        <li><a href="<c:url value='/job/list'/>">전체 공고</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='companyType' value='공공기관'/></c:url>">공공기관</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='companyType' value='공기업'/></c:url>">공기업</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='companyType' value='대기업'/></c:url>">대기업</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='companyType' value='중견기업'/></c:url>">중견기업</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='companyType' value='중소기업'/></c:url>">중소기업</a></li>
      </ul>
    </div>
    <div class="sub-col">
      <p class="sub-title">경력</p>
      <ul>
        <li><a href="<c:url value='/job/list'><c:param name='career' value='신입'/></c:url>">신입</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='career' value='경력'/></c:url>">경력</a></li>
        <li><a href="<c:url value='/job/list'><c:param name='status' value='ongoing'/></c:url>">모집중 공고만</a></li>
      </ul>
    </div>
  </div>
</div>
<div class="nav-item">
  <a href="<c:url value='/resources/front/board.html'/>"${param.active == 'board' ? ' class="active" aria-current="page"' : ''}>정보공유 게시판</a>
  <button type="button" class="sub-toggle" aria-expanded="false" aria-label="정보공유 게시판 하위 메뉴 펼치기"><span aria-hidden="true"></span></button>
  <div class="sub">
    <div class="sub-col">
      <ul>
        <li><a href="<c:url value='/resources/front/board.html'/>">전체 글</a></li>
        <li><a href="<c:url value='/resources/front/board.html'><c:param name='cat' value='재학생'/></c:url>">재학생 게시판</a></li>
        <li><a href="<c:url value='/resources/front/board.html'><c:param name='cat' value='졸업생'/></c:url>">졸업생 게시판</a></li>
        <li><a href="<c:url value='/resources/front/board.html'><c:param name='cat' value='일반'/></c:url>">일반 게시판</a></li>
      </ul>
    </div>
  </div>
</div>
<a href="<c:url value='/alerts'/>"${param.active == 'alerts' ? ' class="active" aria-current="page"' : ''}>맞춤 알림</a>
<sec:authorize access="hasRole('ROLE_ADMIN')"><a href="<c:url value='/admin/main'/>"${param.active == 'admin' ? ' class="active" aria-current="page"' : ''}>관리자</a></sec:authorize>
<script>
(function () {
  var items = document.querySelectorAll('#nav .nav-item');
  Array.prototype.forEach.call(items, function (item) {
    var t = item.querySelector('.sub-toggle'), name = item.querySelector('a').textContent;
    t.addEventListener('click', function () {
      item.classList.remove('closed');
      var o = item.classList.toggle('open');
      t.setAttribute('aria-expanded', o);
      t.setAttribute('aria-label', name + ' 하위 메뉴 ' + (o ? '접기' : '펼치기'));
    });
    item.addEventListener('keydown', function (e) {
      var nav = document.getElementById('nav');
      if (e.key !== 'Escape' || nav.classList.contains('open')) return;
      item.classList.add('closed'); item.querySelector('a').focus(); e.stopPropagation();
    });
    item.addEventListener('mouseenter', function () { item.classList.remove('closed'); });
    item.addEventListener('mouseleave', function () { item.classList.remove('closed'); });
    item.addEventListener('focusout', function (e) { if (!item.contains(e.relatedTarget)) item.classList.remove('closed'); });
  });
})();
</script>
