<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ include file="public_manager_header_new.jsp"%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>${empty facility.id ? '新增设施' : '编辑设施'}</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="${pageContext.request.contextPath}/manager/facility/list" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <form method="post" action="${pageContext.request.contextPath}/manager/facility/save">
                <input type="hidden" name="id" value="${facility.id}">
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">所属小区</label>
                    <div class="col-sm-4">
                        <select name="communityId" class="form-select" required>
                            <option value="">请选择</option>
                            <c:forEach items="${communityList}" var="c">
                                <option value="${c.id}" ${c.id == facility.communityId ? 'selected' : ''}>${c.communityName}</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">设施编号</label>
                    <div class="col-sm-4">
                        <input type="text" name="facilityCode" class="form-control" value="${facility.facilityCode}" required>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">设施名称</label>
                    <div class="col-sm-4">
                        <input type="text" name="facilityName" class="form-control" value="${facility.facilityName}" required>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">设施类型</label>
                    <div class="col-sm-4">
                        <select name="facilityType" class="form-select" required>
                            <option value="">请选择</option>
                            <option value="电梯" ${facility.facilityType == '电梯' ? 'selected' : ''}>电梯</option>
                            <option value="消防" ${facility.facilityType == '消防' ? 'selected' : ''}>消防设施</option>
                            <option value="监控" ${facility.facilityType == '监控' ? 'selected' : ''}>监控系统</option>
                            <option value="空调" ${facility.facilityType == '空调' ? 'selected' : ''}>空调/通风</option>
                            <option value="路灯" ${facility.facilityType == '路灯' ? 'selected' : ''}>路灯</option>
                            <option value="绿植" ${facility.facilityType == '绿植' ? 'selected' : ''}>绿植景观</option>
                            <option value="其他" ${facility.facilityType == '其他' ? 'selected' : ''}>其他</option>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">品牌</label>
                    <div class="col-sm-4">
                        <input type="text" name="brand" class="form-control" value="${facility.brand}">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">型号</label>
                    <div class="col-sm-4">
                        <input type="text" name="model" class="form-control" value="${facility.model}">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">位置</label>
                    <div class="col-sm-4">
                        <input type="text" name="location" class="form-control" value="${facility.location}">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">安装日期</label>
                    <div class="col-sm-4">
                        <input type="date" name="installDate" class="form-control" value="<fmt:formatDate value='${facility.installDate}' pattern='yyyy-MM-dd'/>">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">状态</label>
                    <div class="col-sm-4">
                        <select name="status" class="form-select" required>
                            <option value="1" ${facility.status == 1 ? 'selected' : ''}>正常</option>
                            <option value="2" ${facility.status == 2 ? 'selected' : ''}>维护中</option>
                            <option value="3" ${facility.status == 3 ? 'selected' : ''}>故障</option>
                            <option value="4" ${facility.status == 4 ? 'selected' : ''}>停用</option>
                            <option value="5" ${facility.status == 5 ? 'selected' : ''}>已拆除</option>
                        </select>
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">保修截止</label>
                    <div class="col-sm-4">
                        <input type="date" name="warrantyPeriod" class="form-control" value="<fmt:formatDate value='${facility.warrantyPeriod}' pattern='yyyy-MM-dd'/>">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">供应商</label>
                    <div class="col-sm-4">
                        <input type="text" name="supplier" class="form-control" value="${facility.supplier}">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">供应商电话</label>
                    <div class="col-sm-4">
                        <input type="text" name="supplierPhone" class="form-control" value="${facility.supplierPhone}">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">上次维保</label>
                    <div class="col-sm-4">
                        <input type="date" name="lastMaintainDate" class="form-control" value="<fmt:formatDate value='${facility.lastMaintainDate}' pattern='yyyy-MM-dd'/>">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">下次维保</label>
                    <div class="col-sm-4">
                        <input type="date" name="nextMaintainDate" class="form-control" value="<fmt:formatDate value='${facility.nextMaintainDate}' pattern='yyyy-MM-dd'/>">
                    </div>
                </div>
                <div class="row mb-3">
                    <label class="col-sm-2 col-form-label">备注</label>
                    <div class="col-sm-6">
                        <textarea name="remarks" class="form-control" rows="3">${facility.remarks}</textarea>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-sm-10 offset-sm-2">
                        <button type="submit" class="btn btn-primary">保存</button>
                        <a href="${pageContext.request.contextPath}/manager/facility/list" class="btn btn-secondary">取消</a>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp"%>