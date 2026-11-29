<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<jsp:include page="/WEB-INF/views/admin/includes/top.jsp">
  <jsp:param name="title" value="회원 목록"/>
  <jsp:param name="active" value="members"/>
</jsp:include>

  <section class="card">
    <div class="card-head"><h2>전체 회원 (<c:out value="${members.size()}"/>명)</h2></div>
    <table class="admin-table">
      <thead><tr><th>아이디</th><th>이름</th><th>이메일</th><th class="c">권한</th><th class="c">상태</th><th class="c">가입일</th></tr></thead>
      <tbody>
        <c:forEach var="m" items="${members}">
          <tr>
            <td><c:out value="${m.userid}"/></td>
            <td><c:out value="${m.username}"/></td>
            <td><c:out value="${m.email}"/></td>
            <td class="c"><c:choose><c:when test="${m.admin}"><span class="tag orange">관리자</span></c:when><c:otherwise>회원</c:otherwise></c:choose></td>
            <td class="c"><c:out value="${m.enabled == '1' ? '활성' : '비활성'}"/></td>
            <td class="c"><fmt:formatDate value="${m.regdate}" pattern="yyyy-MM-dd"/></td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </section>

<jsp:include page="/WEB-INF/views/admin/includes/bottom.jsp"/>
