<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ include file="public_manager_header_new.jsp"%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>设施维保记录 - ${facility.facilityName} (${facility.facilityCode})</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="${pageContext.request.contextPath}/manager/facility/list" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回设施列表
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead class="table-light">
                <tr>
                    <th>维保日期</th>
                    <th>类型</th>
                    <th>内容描述</th>
                    <th>费用(元)</th>
                    <th>操作人/公司</th>
                    <th>结果</th>
                    <th>下次维保日期</th>
                    <th>备注</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${maintenanceList}" var="m">
                    <tr>
                        <td><fmt:formatDate value="${m.maintenanceDate}" pattern="yyyy-MM-dd"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${m.maintenanceType == 'regular'}">例行维护</c:when>
                                <c:when test="${m.maintenanceType == 'repair'}">维修</c:when>
                                <c:when test="${m.maintenanceType == 'inspection'}">检查</c:when>
                                <c:when test="${m.maintenanceType == 'overhaul'}">大修</c:when>
                                <c:when test="${m.maintenanceType == 'status_change'}">状态变更</c:when>
                                <c:otherwise>${m.maintenanceType}</c:otherwise>
                            </c:choose>
                        </td>
                        <td>${m.description}</td>
                        <td><fmt:formatNumber value="${m.cost}" pattern="#,##0.00"/></td>
                        <td>${m.operator}</td>
                        <td>
                            <c:choose>
                                <c:when test="${m.result == 'completed'}"><span class="badge bg-success">完成</span></c:when>
                                <c:when test="${m.result == 'pending'}"><span class="badge bg-warning">待处理</span></c:when>
                                <c:when test="${m.result == 'failed'}"><span class="badge bg-danger">失败</span></c:when>
                                <c:otherwise>${m.result}</c:otherwise>
                            </c:choose>
                        </td>
                        <td><fmt:formatDate value="${m.nextMaintenanceDate}" pattern="yyyy-MM-dd"/></td>
                        <td>${m.remarks}</td>
                    </tr>
                </c:forEach>
                <c:if test="${empty maintenanceList}">
                    <tr><td colspan="8" class="text-center">暂无维保记录</td></tr>
                </c:if>
                </tbody>
            </table>
            <!-- 分页组件（可复用之前的分页样式） -->
            <c:if test="${totalPages > 1}">
                <nav>
                    <ul class="pagination justify-content-center">
                        <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                            <a class="page-link" href="?facilityId=${facilityId}&page=${currentPage-1}">上一页</a>
                        </li>
                        <c:forEach begin="1" end="${totalPages}" var="i">
                            <li class="page-item ${i == currentPage ? 'active' : ''}">
                                <a class="page-link" href="?facilityId=${facilityId}&page=${i}">${i}</a>
                            </li>
                        </c:forEach>
                        <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                            <a class="page-link" href="?facilityId=${facilityId}&page=${currentPage+1}">下一页</a>
                        </li>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp"%>