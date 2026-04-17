<%@ include file="public_manager_header_new.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>公告详情</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="${pageContext.request.contextPath}/manager/notice/list" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
            <a href="${pageContext.request.contextPath}/manager/notice/edit?id=${notice.id}" class="btn btn-primary">
                <i class="bx bx-edit"></i> 编辑
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <table class="table table-bordered">
                <tr>
                    <th style="width:150px;">标题</th>
                    <td>${notice.title}</td>
                </tr>
                <tr>
                    <th>类型</th>
                    <td>
                        <c:choose>
                            <c:when test="${notice.noticeType == 'general'}">一般</c:when>
                            <c:when test="${notice.noticeType == 'important'}">重要</c:when>
                            <c:when test="${notice.noticeType == 'emergency'}">紧急</c:when>
                            <c:otherwise>${notice.noticeType}</c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                <tr>
                    <th>发布时间</th>
                    <td><fmt:formatDate value="${notice.publishTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                </tr>
                <tr>
                    <th>过期时间</th>
                    <td>
                        <fmt:formatDate value="${notice.expireDate}" pattern="yyyy-MM-dd"/>
                        <c:if test="${empty notice.expireDate}">永不过期</c:if>
                    </td>
                </tr>
                <tr>
                    <th>状态</th>
                    <td>
                        <c:choose>
                            <c:when test="${notice.status == 'published'}"><span class="badge bg-success">已发布</span></c:when>
                            <c:when test="${notice.status == 'draft'}"><span class="badge bg-secondary">草稿</span></c:when>
                            <c:when test="${notice.status == 'expired'}"><span class="badge bg-danger">已过期</span></c:when>
                            <c:otherwise>${notice.status}</c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                <tr>
                    <th>内容</th>
                    <td style="white-space: pre-wrap;">${notice.content}</td>
                </tr>
            </table>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp"%>