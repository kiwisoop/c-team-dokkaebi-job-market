<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://www.springframework.org/security/tags" prefix="sec" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>채용정보 - 목깨비의 취업시장</title>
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
        <a href="<c:url value='/job/list'/>" class="active" aria-current="page">채용정보</a>
        <a href="<c:url value='/board/list'/>">정보공유 게시판</a>
        <a href="<c:url value='/alerts'/>">맞춤 알림</a>
        <a href="<c:url value='/resources/front/about.html'/>">서비스 소개</a>
        <sec:authorize access="hasRole('ROLE_ADMIN')"><a href="<c:url value='/admin/main'/>">관리자</a></sec:authorize>
      </nav>
    </div>
  </div>
</header>

<div class="page-head">
  <div class="container">
    <nav class="breadcrumb" aria-label="현재 위치"><ol><li><a href="<c:url value='/'/>">홈</a></li><li aria-current="page">채용정보</li></ol></nav>
    <h1>채용정보</h1>
    <p>여러 사이트의 공고를 한곳에서 검색하고 비교하세요.</p>
  </div>
</div>

<main class="container page" id="main" tabindex="-1">
  <c:if test="${not empty message}">
    <div class="card" style="margin-bottom:20px; background:#e8f5ec; border-color:#bfe0c8;">
      <c:out value="${message}"/>
    </div>
  </c:if>

  <c:set var="jobQuery" value="${pageMaker.cri.toQueryString()}"/>

  <form id="searchForm" action="<c:url value='/job/list'/>" method="get">
    <input type="hidden" name="pageNum" value="1">
    <input type="hidden" name="amount" value="${pageMaker.cri.amount}">

    <section class="search-box" aria-label="채용공고 검색 조건">
      <div class="search-bar" role="search">
        <label class="sr-only" for="q">검색어</label>
        <input type="search" id="q" name="keyword" placeholder="직무, 회사명, 키워드" value="<c:out value='${pageMaker.cri.keyword}'/>">
        <button class="btn accent" id="search-btn" type="submit">검색</button>
      </div>
      <div class="filters">
        <div>
          <label for="f-source">출처</label>
          <select id="f-source" name="source">
            <option value="">전체</option>
            <option value="ALIO" ${pageMaker.cri.source == 'ALIO' ? 'selected' : ''}>잡알리오</option>
            <option value="WORK24" ${pageMaker.cri.source == 'WORK24' ? 'selected' : ''}>고용24</option>
          </select>
        </div>
        <div>
          <label for="f-ctype">기업 구분</label>
          <select id="f-ctype" name="companyType">
            <option value="">전체</option>
            <c:forEach var="ct" items="${companyTypes}">
              <option value="<c:out value='${ct}'/>" ${pageMaker.cri.companyType == ct ? 'selected' : ''}><c:out value="${ct}"/></option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label for="f-field">분야</label>
          <select id="f-field" name="jobType">
            <option value="">전체</option>
            <c:forEach var="jt" items="${jobTypes}">
              <option value="<c:out value='${jt}'/>" ${pageMaker.cri.jobType == jt ? 'selected' : ''}><c:out value="${jt}"/></option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label for="f-region">지역</label>
          <select id="f-region" name="region">
            <option value="">전체</option>
            <optgroup label="권역">
              <c:forEach var="area" items="${areas}">
                <c:set var="areaValue" value="area:${area.key}"/>
                <option value="<c:out value='${areaValue}'/>" ${pageMaker.cri.region == areaValue ? 'selected' : ''}>
                  <c:out value="${area.key}"/> (<c:forEach var="sido" items="${area.value}" varStatus="st"><c:out value="${sido}"/><c:if test="${!st.last}">, </c:if></c:forEach>)
                </option>
              </c:forEach>
            </optgroup>
            <optgroup label="시·도">
              <c:forEach var="r" items="${regions}">
                <option value="<c:out value='${r}'/>" ${pageMaker.cri.region == r ? 'selected' : ''}><c:out value="${r}"/></option>
              </c:forEach>
            </optgroup>
          </select>
        </div>
        <div>
          <label for="f-career">경력</label>
          <select id="f-career" name="career">
            <option value="">전체</option>
            <c:forEach var="crr" items="${careers}">
              <option value="<c:out value='${crr}'/>" ${pageMaker.cri.career == crr ? 'selected' : ''}><c:out value="${crr}"/></option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label for="f-emp">고용 형태</label>
          <select id="f-emp" name="employmentType">
            <option value="">전체</option>
            <c:forEach var="et" items="${employmentTypes}">
              <option value="<c:out value='${et}'/>" ${pageMaker.cri.employmentType == et ? 'selected' : ''}><c:out value="${et}"/></option>
            </c:forEach>
          </select>
        </div>
        <div>
          <label for="f-status">상태</label>
          <select id="f-status" name="status">
            <option value="" ${empty pageMaker.cri.status ? 'selected' : ''}>전체</option>
            <option value="ongoing" ${pageMaker.cri.status == 'ongoing' ? 'selected' : ''}>모집중</option>
            <option value="closed" ${pageMaker.cri.status == 'closed' ? 'selected' : ''}>마감</option>
            <option value="unavailable" ${pageMaker.cri.status == 'unavailable' ? 'selected' : ''}>원문 확인 불가</option>
          </select>
        </div>
        <div class="btn-cell"><button class="btn secondary" id="reset" type="button">조건 초기화</button></div>
      </div>
    </section>
  </form>

  <div class="result-info">
    <div class="total" aria-live="polite">총 <b id="count"><c:out value="${pageMaker.total}"/></b>건 <span class="muted" id="saved-info"></span>
      <sec:authorize access="hasRole('ROLE_ADMIN')">
        <form action="<c:url value='/job/admin/refresh'/>" method="get" style="display:inline; margin-left:12px;">
          <button class="btn small secondary" type="submit">데이터 갱신</button>
        </form>
      </sec:authorize>
    </div>
    <div class="btn-row">
      <label class="check-label"><input type="checkbox" id="only-saved"> 관심 공고만 보기</label>
      <select id="sort" name="sort" form="searchForm" aria-label="정렬 기준">
        <option value="new" ${pageMaker.cri.sort != 'end' ? 'selected' : ''}>최신 수집순</option>
        <option value="end" ${pageMaker.cri.sort == 'end' ? 'selected' : ''}>마감 임박순</option>
      </select>
    </div>
  </div>

  <div class="job-list" id="list">
    <c:forEach var="job" items="${list}">
      <c:set var="detailHref" value="/job/get?jobId=${job.jobId}"/>
      <article class="job ${job.closed ? 'closed' : ''}" data-id="<c:out value='${job.jobId}'/>"
        data-title="<c:out value='${job.title}'/>"
        data-company="<c:out value='${job.orgName}'/>"
        data-company-type="<c:out value='${job.companyTypeText}'/>"
        data-field="<c:out value='${job.displayField}'/>"
        data-region="<c:out value='${job.displayRegion}'/>"
        data-career="<c:out value='${job.displayCareer}'/>"
        data-emp="<c:out value='${job.displayEmpType}'/>"
        data-start="<fmt:formatDate value='${job.startDate}' pattern='yyyy-MM-dd'/>"
        data-end="<fmt:formatDate value='${job.endDate}' pattern='yyyy-MM-dd'/>"
        data-source="<c:out value='${job.displaySource}'/>"
        data-status="<c:out value='${job.recruitStatus}'/>"
        data-url="<c:out value='${job.url}'/>">
        <div class="job-main">
          <div class="job-top">
            <c:choose>
              <c:when test="${job.closed}">
                <span class="tag red">마감</span>
              </c:when>
              <c:otherwise>
                <span class="tag green">모집중</span>
                <c:if test="${job.dday >= 0 && job.dday <= 7}">
                  <span class="tag dday"><c:choose><c:when test="${job.dday == 0}">오늘 마감</c:when><c:otherwise>D-<c:out value="${job.dday}"/></c:otherwise></c:choose></span>
                </c:if>
              </c:otherwise>
            </c:choose>
            <span class="tag navy"><c:out value="${job.displaySource}"/></span>
            <c:if test="${not empty job.displayField}">
              <span class="tag"><c:out value="${job.displayField}"/></span>
            </c:if>
          </div>
          <h3><a href="<c:url value='/job/get'/>?jobId=<c:out value='${job.jobId}'/>&amp;<c:out value='${jobQuery.substring(1)}'/>"><c:out value="${job.title}"/></a></h3>
          <p class="company"><c:out value="${job.orgName}"/><span class="ctype"><c:out value="${job.companyTypeText}"/></span></p>
          <ul class="job-cond">
            <c:if test="${not empty job.displayRegion}"><li><c:out value="${job.displayRegion}"/></li></c:if>
            <c:if test="${not empty job.displayCareer}"><li><c:out value="${job.displayCareer}"/></li></c:if>
            <c:if test="${not empty job.displayEmpType}"><li><c:out value="${job.displayEmpType}"/></li></c:if>
          </ul>
        </div>
        <div class="job-side">
          <dl class="job-dates">
            <div>
              <dt>모집기간</dt>
              <dd><fmt:formatDate value="${job.startDate}" pattern="yyyy-MM-dd"/> ~ <fmt:formatDate value="${job.endDate}" pattern="yyyy-MM-dd"/></dd>
            </div>
            <div>
              <dt>출처</dt>
              <dd><c:out value="${job.displaySource}"/></dd>
            </div>
          </dl>
          <div class="actions">
            <a class="btn small secondary" href="<c:url value='/job/get'/>?jobId=<c:out value='${job.jobId}'/>&amp;<c:out value='${jobQuery.substring(1)}'/>">상세보기</a>
            <button type="button" class="btn small secondary" data-save="<c:out value='${job.jobId}'/>">☆ 저장</button>
            <label class="check-label"><input type="checkbox" data-cmp="<c:out value='${job.jobId}'/>"> 비교</label>
          </div>
        </div>
      </article>
    </c:forEach>

    <c:if test="${empty list}">
      <div class="empty">조건에 맞는 공고가 없습니다.<br>검색어나 필터를 바꿔 보세요.</div>
    </c:if>
  </div>

  <div class="pagination" id="pager">
    <c:if test="${pageMaker.prev}">
      <button type="button" data-p="${pageMaker.startPage - 1}" aria-label="이전 페이지">&lt;</button>
    </c:if>
    <c:forEach var="num" begin="${pageMaker.startPage}" end="${pageMaker.endPage}">
      <button type="button" class="${pageMaker.cri.pageNum == num ? 'on' : ''}" data-p="${num}" ${pageMaker.cri.pageNum == num ? 'aria-current="page"' : ''} aria-label="${num}페이지">${num}</button>
    </c:forEach>
    <c:if test="${pageMaker.next}">
      <button type="button" data-p="${pageMaker.endPage + 1}" aria-label="다음 페이지">&gt;</button>
    </c:if>
  </div>

  <p class="muted" style="text-align:center; margin-top:24px;">출처: 잡알리오(공공데이터포털), 고용24(한국고용정보원)</p>
</main>

<div class="compare-bar hidden" id="cmp-bar">
  <div><b id="cmp-n">0</b>개 선택됨 <span class="muted">(최대 3개)</span></div>
  <div class="btn-row"><button class="btn secondary small" id="cmp-clear" type="button">선택 해제</button><button class="btn small" id="cmp-go" type="button">비교하기</button></div>
</div>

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

<div class="toast-wrap" id="toast-wrap" hidden></div>

<script>
document.addEventListener('DOMContentLoaded', function() {
  var searchForm = document.getElementById('searchForm');
  var pager = document.getElementById('pager');
  var cmp = [];

  function toast(msg, type) {
    var wrap = document.getElementById('toast-wrap');
    wrap.hidden = false;
    var el = document.createElement('div');
    el.className = 'toast' + (type ? ' ' + type : '');
    el.textContent = msg;
    wrap.appendChild(el);
    setTimeout(function() {
      el.remove();
      if (!wrap.children.length) wrap.hidden = true;
    }, 2200);
  }

  function esc(s) {
    return String(s == null ? '' : s)
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  function updateBar() {
    document.getElementById('cmp-bar').classList.toggle('hidden', cmp.length === 0);
    document.getElementById('cmp-n').textContent = cmp.length;
  }

  function jobById(id) {
    var el = document.querySelector('article.job[data-id="' + id + '"]');
    if (!el) return null;
    return el.dataset;
  }

  function closeModal() {
    var back = document.querySelector('.modal-back');
    if (back) back.remove();
    document.documentElement.classList.remove('modal-open');
  }

  function openModal(html, wide) {
    closeModal();
    var back = document.createElement('div');
    back.className = 'modal-back';
    back.innerHTML = '<div class="modal' + (wide ? ' wide' : '') + '" role="dialog" aria-modal="true">' + html + '</div>';
    back.addEventListener('click', function(e) {
      if (e.target === back || e.target.closest('[data-close]')) closeModal();
    });
    document.body.appendChild(back);
    document.documentElement.classList.add('modal-open');
  }

  pager.addEventListener('click', function(e) {
    var btn = e.target.closest('button');
    if (btn && btn.dataset.p) {
      searchForm.querySelector('[name=pageNum]').value = btn.dataset.p;
      searchForm.submit();
    }
  });

  document.getElementById('reset').addEventListener('click', function() {
    document.getElementById('q').value = '';
    ['f-source', 'f-ctype', 'f-field', 'f-region', 'f-career', 'f-emp'].forEach(function(id) {
      document.getElementById(id).value = '';
    });
    document.getElementById('f-status').value = 'ongoing';
    document.getElementById('sort').value = 'new';
    document.getElementById('only-saved').checked = false;
    searchForm.querySelector('[name=pageNum]').value = 1;
    searchForm.submit();
  });

  ['f-source', 'f-ctype', 'f-field', 'f-region', 'f-career', 'f-emp', 'f-status', 'sort'].forEach(function(id) {
    document.getElementById(id).addEventListener('change', function() {
      searchForm.querySelector('[name=pageNum]').value = 1;
      searchForm.submit();
    });
  });

  document.getElementById('only-saved').addEventListener('change', function() {
    this.checked = false;
    toast('관심 공고 저장 기능은 아직 준비 중입니다.', 'err');
  });

  document.getElementById('list').addEventListener('click', function(e) {
    var saveBtn = e.target.closest('[data-save]');
    if (saveBtn) {
      e.preventDefault();
      toast('관심 공고 저장 기능은 아직 준비 중입니다.', 'err');
    }
  });

  document.getElementById('list').addEventListener('change', function(e) {
    var cb = e.target.closest('[data-cmp]');
    if (!cb) return;
    var id = cb.dataset.cmp;
    var i = cmp.indexOf(id);
    if (cb.checked) {
      if (cmp.length >= 3) {
        cb.checked = false;
        toast('비교는 최대 3개까지 가능합니다.', 'err');
        return;
      }
      cmp.push(id);
    } else if (i > -1) {
      cmp.splice(i, 1);
    }
    updateBar();
  });

  document.getElementById('cmp-clear').addEventListener('click', function() {
    cmp = [];
    document.querySelectorAll('[data-cmp]').forEach(function(cb) { cb.checked = false; });
    updateBar();
  });

  document.getElementById('cmp-go').addEventListener('click', function() {
    if (cmp.length < 2) {
      toast('비교할 공고를 2개 이상 선택해 주세요.', 'err');
      return;
    }
    var jobs = cmp.map(jobById).filter(Boolean);
    var rows = [
      ['회사', 'company'], ['기업 구분', 'companyType'], ['분야', 'field'],
      ['지역', 'region'], ['경력', 'career'], ['고용 형태', 'emp'],
      ['모집 시작', 'start'], ['모집 마감', 'end'], ['출처', 'source'], ['상태', 'status']
    ];
    var h = '<div class="modal-head"><h2 style="margin:0">공고 비교</h2><button class="x" type="button" data-close aria-label="닫기">×</button></div><div class="table-scroll"><table><thead><tr><th>항목</th>' +
      jobs.map(function(j) { return '<th>' + esc(j.title) + '</th>'; }).join('') + '</tr></thead><tbody>' +
      rows.map(function(r) {
        return '<tr><th>' + r[0] + '</th>' + jobs.map(function(j) { return '<td>' + esc(j[r[1]]) + '</td>'; }).join('') + '</tr>';
      }).join('') +
      '<tr><th>지원 경로</th>' + jobs.map(function(j) {
        return '<td>' + (j.status === '모집중' && j.url ? '<a href="' + esc(j.url) + '" target="_blank" rel="noopener noreferrer">지원 링크 ↗<span class="sr-only">(새 창)</span></a>' : '-') + '</td>';
      }).join('') + '</tr></tbody></table></div>';
    openModal(h, true);
  });

  var menuBtn = document.getElementById('menu-btn');
  if (menuBtn) {
    menuBtn.addEventListener('click', function() {
      var nav = document.getElementById('nav');
      var open = nav.classList.toggle('open');
      menuBtn.setAttribute('aria-expanded', open);
      menuBtn.setAttribute('aria-label', open ? '주 메뉴 닫기' : '주 메뉴 열기');
    });
  }
});
</script>
</body>
</html>
