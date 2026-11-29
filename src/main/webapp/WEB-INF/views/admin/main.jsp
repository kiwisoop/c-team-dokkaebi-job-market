<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<jsp:include page="/WEB-INF/views/admin/includes/top.jsp">
  <jsp:param name="title" value="관리자 대시보드"/>
  <jsp:param name="active" value="main"/>
</jsp:include>

  <div class="admin-stats">
    <div class="card"><span class="muted">전체 회원</span><b><c:out value="${stats.members}"/></b></div>
    <div class="card"><span class="muted">등록된 채용공고</span><b><c:out value="${stats.jobs}"/></b></div>
    <div class="card"><span class="muted">발송된 알림</span><b><c:out value="${stats.notifications}"/></b></div>
  </div>

  <div class="grid two">
    <section class="card" aria-labelledby="h-refresh">
      <div class="card-head"><h2 id="h-refresh">채용정보 수집</h2></div>
      <p class="muted" style="margin-top:0">잡알리오 등 외부 API에서 채용공고를 다시 받아옵니다. 시간이 걸릴 수 있습니다.</p>
      <form action="<c:url value='/admin/job/refresh'/>" method="post"
            onsubmit="this.querySelector('button').disabled=true; this.querySelector('button').textContent='수집 중...';">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <button class="btn accent" type="submit">지금 갱신하기</button>
      </form>
      <p class="muted" style="margin-bottom:0">자동 갱신: 매일 09시, 18시</p>
    </section>

    <section class="card" aria-labelledby="h-recent">
      <div class="card-head"><h2 id="h-recent">최근 발송 알림</h2><a class="btn small secondary" href="<c:url value='/admin/notice'/>">메시지 발송</a></div>
      <c:choose>
        <c:when test="${empty recent}"><p class="muted">발송된 알림이 없습니다.</p></c:when>
        <c:otherwise>
          <table class="admin-table">
            <thead><tr><th>유형</th><th>받는 사람</th><th>제목</th><th class="c">시각</th></tr></thead>
            <tbody>
              <c:forEach var="n" items="${recent}">
                <tr>
                  <td><c:out value="${n.typeText}"/></td>
                  <td><c:out value="${n.userid}"/></td>
                  <td><c:out value="${n.title}"/></td>
                  <td class="c"><fmt:formatDate value="${n.createdAt}" pattern="MM-dd HH:mm"/></td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </c:otherwise>
      </c:choose>
    </section>
  </div>

<jsp:include page="/WEB-INF/views/admin/includes/bottom.jsp"/>
