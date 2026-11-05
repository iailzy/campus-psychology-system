<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:choose>
    <c:when test="${sessionScope.currentUser.role == 'STUDENT'}">
        <c:redirect url="/student/dashboard"/>
    </c:when>
    <c:when test="${sessionScope.currentUser.role == 'COUNSELOR'}">
        <c:redirect url="/counselor/dashboard"/>
    </c:when>
    <c:when test="${sessionScope.currentUser.role == 'ADMIN'}">
        <c:redirect url="/admin/dashboard"/>
    </c:when>
    <c:otherwise>
        <c:redirect url="/login"/>
    </c:otherwise>
</c:choose>
