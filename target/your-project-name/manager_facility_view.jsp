<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ include file="public_manager_header_new.jsp"%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>设施详情 - ${facility.facilityName}</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="${pageContext.request.contextPath}/manager/facility/list" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
            <a href="${pageContext.request.contextPath}/manager/facility/edit?id=${facility.id}" class="btn btn-primary">
                <i class="bx bx-edit"></i> 编辑
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <table class="table table-bordered">
                <tr><th style="width:200px;">设施编号</th><td>${facility.facilityCode}</td></tr>
                <tr><th>设施名称</th><td>${facility.facilityName}</td></tr>
                <tr><th>设施类型</th><td>${facility.facilityType}</td></tr>
                <tr><th>品牌</th><td>${facility.brand}</td></tr>
                <tr><th>型号</th><td>${facility.model}</td></tr>
                <tr><th>位置</th><td>${facility.location}</td></tr>
                <tr><th>安装日期</th><td><fmt:formatDate value="${facility.installDate}" pattern="yyyy-MM-dd"/></td></tr>
                <tr><th>状态</th>
                    <td>
                        <c:choose>
                            <c:when test="${facility.status == 1}"><span class="badge bg-success">正常</span></c:when>
                            <c:when test="${facility.status == 2}"><span class="badge bg-warning">维护中</span></c:when>
                            <c:when test="${facility.status == 3}"><span class="badge bg-danger">故障</span></c:when>
                            <c:when test="${facility.status == 4}"><span class="badge bg-secondary">停用</span></c:when>
                            <c:when test="${facility.status == 5}"><span class="badge bg-dark">已拆除</span></c:when>
                        </c:choose>
                    </td>
                </tr>
                <tr><th>保修截止</th><td><fmt:formatDate value="${facility.warrantyPeriod}" pattern="yyyy-MM-dd"/></td></tr>
                <tr><th>供应商</th><td>${facility.supplier}</td></tr>
                <tr><th>供应商电话</th><td>${facility.supplierPhone}</td></tr>
                <tr><th>上次维保</th><td><fmt:formatDate value="${facility.lastMaintainDate}" pattern="yyyy-MM-dd"/></td></tr>
                <tr><th>下次维保</th><td><fmt:formatDate value="${facility.nextMaintainDate}" pattern="yyyy-MM-dd"/></td></tr>
                <tr><th>备注</th><td>${facility.remarks}</td></tr>
                <tr><th>创建时间</th><td><fmt:formatDate value="${facility.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td></tr>
                <tr><th>最后更新</th><td><fmt:formatDate value="${facility.updateTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td></tr>
            </table>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp"%>