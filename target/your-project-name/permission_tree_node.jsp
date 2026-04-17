<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<li>
    <div class="folder">
        <c:if test="${not empty node.children and fn:length(node.children) > 0}">
            <i class="bx bx-chevron-right"></i>
        </c:if>
        <c:if test="${empty node.children or fn:length(node.children) == 0}">
            <span style="display:inline-block; width:20px;"></span>
        </c:if>
        <input type="checkbox" class="checkbox-item" data-permission-id="${node.id}"
               <c:if test="${empty node.children or fn:length(node.children) == 0}">name="permissionIds"</c:if> />
        <span class="folder-name">${node.name}</span>
    </div>
    <c:if test="${not empty node.children and fn:length(node.children) > 0}">
        <ul class="children">
            <c:forEach var="child" items="${node.children}">
                <c:set var="node" value="${child}" scope="request"/>
                <c:import url="permission_tree_node.jsp"/>
            </c:forEach>
        </ul>
    </c:if>
</li>