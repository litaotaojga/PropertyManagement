<%@ include file="public_manager_header_new.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>发布公告</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="${pageContext.request.contextPath}/manager_notice_list.jsp" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <form method="post" action="${pageContext.request.contextPath}/manager/notice/save" id="noticeForm">
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">公告标题 <span class="text-danger">*</span></label>
                    <div class="col-sm-8">
                        <input type="text" name="title" class="form-control" required maxlength="200">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">公告类型</label>
                    <div class="col-sm-4">
                        <select name="noticeType" class="form-select">
                            <option value="general">一般</option>
                            <option value="important">重要</option>
                            <option value="emergency">紧急</option>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">过期时间</label>
                    <div class="col-sm-4">
                        <input type="date" name="expireDate" class="form-control">
                    </div>
                    <div class="col-sm-6">
                        <small class="text-muted">留空表示永不过期</small>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">状态</label>
                    <div class="col-sm-4">
                        <select name="status" class="form-select">
                            <option value="published">立即发布</option>
                            <option value="draft">存为草稿</option>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">公告内容 <span class="text-danger">*</span></label>
                    <div class="col-sm-8">
                        <textarea name="content" class="form-control" rows="10" required></textarea>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-sm-10 offset-sm-2">
                        <button type="submit" class="btn btn-primary">保存</button>
                        <a href="${pageContext.request.contextPath}/manager_notice_list.jsp" class="btn btn-secondary">取消</a>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp"%>