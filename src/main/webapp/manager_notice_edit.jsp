<%@ include file="public_manager_header_new.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>${empty notice.id ? '发布公告' : '编辑公告'}</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="${pageContext.request.contextPath}/manager/notice/list" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
        </div>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="card">
        <div class="card-body">
            <form method="post" action="${pageContext.request.contextPath}/manager/notice/save" id="noticeForm">
                <input type="hidden" name="id" value="${notice.id}">
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">公告标题 <span class="text-danger">*</span></label>
                    <div class="col-sm-8">
                        <input type="text" name="title" class="form-control" required maxlength="200" value="${notice.title}">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">公告类型</label>
                    <div class="col-sm-4">
                        <select name="noticeType" class="form-select">
                            <option value="general" ${notice.noticeType == 'general' ? 'selected' : ''}>一般</option>
                            <option value="important" ${notice.noticeType == 'important' ? 'selected' : ''}>重要</option>
                            <option value="emergency" ${notice.noticeType == 'emergency' ? 'selected' : ''}>紧急</option>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">过期时间</label>
                    <div class="col-sm-4">
                        <input type="date" name="expireDate" class="form-control" value="<fmt:formatDate value='${notice.expireDate}' pattern='yyyy-MM-dd'/>">
                    </div>
                    <div class="col-sm-6">
                        <small class="text-muted">留空表示永不过期</small>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">状态</label>
                    <div class="col-sm-4">
                        <select name="status" class="form-select">
                            <option value="published" ${notice.status == 'published' ? 'selected' : ''}>立即发布</option>
                            <option value="draft" ${notice.status == 'draft' ? 'selected' : ''}>存为草稿</option>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">公告内容 <span class="text-danger">*</span></label>
                    <div class="col-sm-8">
                        <textarea name="content" class="form-control" rows="10" required>${notice.content}</textarea>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-sm-10 offset-sm-2">
                        <button type="submit" class="btn btn-primary">保存</button>
                        <a href="${pageContext.request.contextPath}/manager/notice/list" class="btn btn-secondary">取消</a>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp"%>