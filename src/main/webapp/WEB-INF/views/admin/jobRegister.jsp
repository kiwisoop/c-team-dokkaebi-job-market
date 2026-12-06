<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<jsp:include page="/WEB-INF/views/admin/includes/top.jsp">
  <jsp:param name="title" value="공고 직접 등록"/>
  <jsp:param name="active" value="job"/>
</jsp:include>

  <section class="card" aria-labelledby="h-job">
    <div class="card-head"><h2 id="h-job">신규 공고 등록</h2></div>
    <p class="muted" style="margin-top:0">고용24·잡알리오에서 가져온 공고와 같은 항목으로 등록됩니다. 등록하면 채용정보 목록의 검색·필터에 그대로 나타나고, 상세 화면도 같은 모양으로 보입니다.</p>
    <form class="admin-form" action="<c:url value='/admin/job/register'/>" method="post">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

      <div class="admin-row two">
        <div class="field"><label for="title">공고 제목 *</label><input type="text" id="title" name="title" maxlength="200" required></div>
        <div class="field"><label for="orgName">기관/기업명 *</label><input type="text" id="orgName" name="orgName" maxlength="100" required></div>
      </div>

      <div class="admin-row four">
        <div class="field">
          <label for="companyType">기업 구분</label>
          <select id="companyType" name="companyType">
            <option value="">선택 안 함</option>
            <c:forEach var="v" items="${companyTypes}"><option value="<c:out value='${v}'/>"><c:out value="${v}"/></option></c:forEach>
          </select>
        </div>
        <div class="field">
          <label for="ncsNm">직무(분야) *</label>
          <select id="ncsNm" name="ncsNm" required>
            <option value="">선택</option>
            <c:forEach var="v" items="${jobTypes}"><option value="<c:out value='${v}'/>"><c:out value="${v}"/></option></c:forEach>
          </select>
        </div>
        <div class="field">
          <label for="recrutSeNm">경력</label>
          <select id="recrutSeNm" name="recrutSeNm">
            <option value="">선택 안 함</option>
            <c:forEach var="v" items="${careers}"><option value="<c:out value='${v}'/>"><c:out value="${v}"/></option></c:forEach>
          </select>
        </div>
        <div class="field">
          <label for="acbgCondNm">학력</label>
          <select id="acbgCondNm" name="acbgCondNm">
            <option value="">선택 안 함</option>
            <c:forEach var="v" items="${educations}"><option value="<c:out value='${v}'/>"><c:out value="${v}"/></option></c:forEach>
          </select>
        </div>
      </div>

      <div class="field">
        <label>고용 형태 <span class="muted">(복수 선택)</span></label>
        <div class="chips">
          <c:forEach var="v" items="${employmentTypes}">
            <label class="chip"><input type="checkbox" name="hireTypeNm" value="<c:out value='${v}'/>"><span><c:out value="${v}"/></span></label>
          </c:forEach>
        </div>
      </div>

      <div class="field">
        <label>근무 지역 <span class="muted">(복수 선택)</span></label>
        <div class="chips">
          <c:forEach var="v" items="${regions}">
            <label class="chip"><input type="checkbox" name="workRgnNm" value="<c:out value='${v}'/>"><span><c:out value="${v}"/></span></label>
          </c:forEach>
        </div>
      </div>

      <div class="admin-row three">
        <div class="field"><label for="hireCnt">채용 인원</label><input type="number" id="hireCnt" name="hireCnt" min="1" max="9999"></div>
        <div class="field"><label for="startDate">모집 시작일</label><input type="date" id="startDate" name="startDate"></div>
        <div class="field"><label for="endDate">모집 마감일</label><input type="date" id="endDate" name="endDate"></div>
      </div>

      <div class="field"><label for="url">지원 링크 (http/https)</label><input type="text" id="url" name="url" maxlength="500" placeholder="https://"></div>

      <div class="field"><label for="qualifyCn">지원자격</label><textarea id="qualifyCn" name="qualifyCn" rows="5" maxlength="2000"></textarea></div>
      <div class="field"><label for="prefCn">우대사항</label><textarea id="prefCn" name="prefCn" rows="4" maxlength="2000"></textarea></div>
      <div class="field"><label for="procedureCn">전형절차</label><textarea id="procedureCn" name="procedureCn" rows="4" maxlength="2000"></textarea></div>

      <div class="field" style="border-top:1px solid var(--line, #e3e7ec); padding-top:16px;">
        <label for="notifyField">알림 보낼 관심 분야</label>
        <select id="notifyField" name="notifyField">
          <option value="">알림 보내지 않음</option>
          <c:forEach var="f" items="${fields}"><option value="<c:out value='${f}'/>"><c:out value="${f}"/></option></c:forEach>
        </select>
        <p class="muted" style="margin:6px 0 0">선택한 분야를 관심 분야로 저장한 회원에게 맞춤 알림이 갑니다. (공고 항목과는 별개의 알림용 선택입니다.)</p>
      </div>

      <div class="btn-row"><button class="btn accent" type="submit">공고 등록</button></div>
    </form>
  </section>

<jsp:include page="/WEB-INF/views/admin/includes/bottom.jsp"/>
