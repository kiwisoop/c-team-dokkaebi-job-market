<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<jsp:include page="/WEB-INF/views/admin/includes/top.jsp">
  <jsp:param name="title" value="메시지 발송"/>
  <jsp:param name="active" value="notice"/>
</jsp:include>

  <div class="grid two">
    <section class="card" aria-labelledby="h-msg">
      <div class="card-head"><h2 id="h-msg">사용자에게 메시지 보내기</h2></div>
      <form class="admin-form" action="<c:url value='/admin/notice'/>" method="post">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <div class="field">
          <label for="to">받는 사람</label>
          <select id="to" name="to">
            <option value="*">전체 사용자</option>
            <c:forEach var="m" items="${members}">
              <c:if test="${not m.admin}">
                <option value="<c:out value='${m.userid}'/>"><c:out value="${m.username}"/> (<c:out value="${m.userid}"/>)</option>
              </c:if>
            </c:forEach>
          </select>
        </div>
        <div class="field">
          <label for="title">제목</label>
          <input type="text" id="title" name="title" maxlength="100" required>
        </div>
        <div class="field">
          <label for="link">확인 경로 (선택)</label>
          <input type="text" id="link" name="link" maxlength="500" placeholder="예: /board/list 또는 https://...">
        </div>
        <button class="btn" type="submit">보내기</button>
      </form>
    </section>

    <section class="card" aria-labelledby="h-hist">
      <div class="card-head"><h2 id="h-hist">최근 발송 내역</h2></div>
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
