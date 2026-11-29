<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<jsp:include page="/WEB-INF/views/admin/includes/top.jsp">
  <jsp:param name="title" value="공고 직접 등록"/>
  <jsp:param name="active" value="job"/>
</jsp:include>

  <section class="card" aria-labelledby="h-job">
    <div class="card-head"><h2 id="h-job">신규 공고 등록 + 알림 발송</h2></div>
    <p class="muted" style="margin-top:0">등록하면 채용정보 목록에 바로 표시되고, 입력한 분야를 관심 분야로 설정한 회원에게 알림이 갑니다.</p>
    <form class="admin-form" action="<c:url value='/admin/job/register'/>" method="post">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      <div class="grid two">
        <div>
          <div class="field"><label for="title">공고 제목 *</label><input type="text" id="title" name="title" maxlength="200" required></div>
          <div class="field"><label for="orgName">기관/기업명 *</label><input type="text" id="orgName" name="orgName" maxlength="100" required></div>
          <div class="field">
            <label for="jobType">분야 *</label>
            <select id="jobType" name="jobType" required>
              <option value="">선택</option>
              <c:forEach var="f" items="${fields}"><option value="<c:out value='${f}'/>"><c:out value="${f}"/></option></c:forEach>
            </select>
          </div>
          <div class="field">
            <label for="companyType">기업 구분</label>
            <input type="text" id="companyType" name="companyType" maxlength="50" list="dl-ctypes">
            <datalist id="dl-ctypes"><c:forEach var="v" items="${companyTypes}"><option value="<c:out value='${v}'/>"></c:forEach></datalist>
          </div>
          <div class="field">
            <label for="region">근무 지역</label>
            <input type="text" id="region" name="region" maxlength="100" list="dl-regions">
            <datalist id="dl-regions"><c:forEach var="v" items="${regions}"><option value="<c:out value='${v}'/>"></c:forEach></datalist>
          </div>
        </div>
        <div>
          <div class="field">
            <label for="employmentType">고용 형태</label>
            <input type="text" id="employmentType" name="employmentType" maxlength="100" list="dl-emp">
            <datalist id="dl-emp"><c:forEach var="v" items="${employmentTypes}"><option value="<c:out value='${v}'/>"></c:forEach></datalist>
          </div>
          <div class="field">
            <label for="career">경력</label>
            <input type="text" id="career" name="career" maxlength="100" list="dl-career">
            <datalist id="dl-career"><c:forEach var="v" items="${careers}"><option value="<c:out value='${v}'/>"></c:forEach></datalist>
          </div>
          <div class="field"><label for="hireCnt">채용 인원</label><input type="number" id="hireCnt" name="hireCnt" min="1" max="9999"></div>
          <div class="field"><label for="startDate">접수 시작일</label><input type="date" id="startDate" name="startDate"></div>
          <div class="field"><label for="endDate">접수 마감일</label><input type="date" id="endDate" name="endDate"></div>
          <div class="field"><label for="url">지원 링크 (http/https)</label><input type="text" id="url" name="url" maxlength="500" placeholder="https://"></div>
        </div>
      </div>
      <div class="btn-row"><button class="btn accent" type="submit">공고 등록 + 알림 발송</button></div>
    </form>
  </section>

<jsp:include page="/WEB-INF/views/admin/includes/bottom.jsp"/>
