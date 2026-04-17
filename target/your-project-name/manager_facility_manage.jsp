<%@ include file="public_manager_header_new.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ page import="com.gzsz.entity.Facility" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%
    // 从 session 获取当前管理员负责的小区ID列表（需确保登录时已存入）
    List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");
    if (communityIds == null || communityIds.isEmpty()) {
        // 如果 session 中没有，尝试根据当前用户ID查询（这里需要您根据实际登录逻辑补全）
        // 示例：Integer userId = (Integer) session.getAttribute("userId");
        // communityIds = adminCommunityDao.findByAdminId(userId);
        // 若无法获取，则置为空列表，页面将显示“暂无设施记录”
        communityIds = new ArrayList<>();
    }

    // 获取请求参数（用于分页和筛选）
    String type = request.getParameter("type");
    String statusParam = request.getParameter("status");
    String keyword = request.getParameter("keyword");
    int pageNo = 1;
    try {
        pageNo = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException ignored) {}
    int pageSize = 10;
    int offset = (pageNo - 1) * pageSize;

    // 构建查询SQL（与 Servlet 中一致）
    StringBuilder sqlBuilder = new StringBuilder("SELECT * FROM facilities WHERE community_id IN (");
    for (int i = 0; i < communityIds.size(); i++) {
        if (i > 0) sqlBuilder.append(",");
        sqlBuilder.append("?");
    }
    sqlBuilder.append(")");

    // 修复类型不匹配问题：使用 addAll 方法逐个添加元素
    List<Object> params = new ArrayList<>();
    params.addAll(communityIds);

    if (type != null && !type.trim().isEmpty()) {
        sqlBuilder.append(" AND facility_type = ?");
        params.add(type);
    }
    if (statusParam != null && !statusParam.trim().isEmpty() && !statusParam.equals("0")) {
        sqlBuilder.append(" AND status = ?");
        params.add(Integer.parseInt(statusParam));
    }
    if (keyword != null && !keyword.trim().isEmpty()) {
        sqlBuilder.append(" AND (facility_name LIKE ? OR facility_code LIKE ? OR location LIKE ?)");
        String like = "%" + keyword.trim() + "%";
        params.add(like);
        params.add(like);
        params.add(like);
    }

    // 查询总数（用于分页）
    String countSql = sqlBuilder.toString().replaceFirst("SELECT \\*", "SELECT COUNT(*)");
    int totalRecords = 0;
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(countSql)) {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        ResultSet rs = ps.executeQuery();
        if (rs.next()) totalRecords = rs.getInt(1);
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 查询当前页数据
    String dataSql = sqlBuilder.toString() + " ORDER BY create_time DESC LIMIT ?, ?";
    params.add(offset);
    params.add(pageSize);
    List<Facility> facilityList = new ArrayList<>();
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(dataSql)) {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            Facility f = new Facility();
            f.setId(rs.getInt("id"));
            f.setCommunityId(rs.getInt("community_id"));
            f.setFacilityCode(rs.getString("facility_code"));
            f.setFacilityName(rs.getString("facility_name"));
            f.setFacilityType(rs.getString("facility_type"));
            f.setBrand(rs.getString("brand"));
            f.setModel(rs.getString("model"));
            f.setLocation(rs.getString("location"));
            f.setInstallDate(rs.getDate("install_date"));
            f.setStatus(rs.getInt("status"));
            f.setWarrantyPeriod(rs.getDate("warranty_period"));
            f.setSupplier(rs.getString("supplier"));
            f.setSupplierPhone(rs.getString("supplier_phone"));
            f.setLastMaintainDate(rs.getDate("last_maintain_date"));
            f.setNextMaintainDate(rs.getDate("next_maintain_date"));
            f.setRemarks(rs.getString("remarks"));
            f.setCreateTime(rs.getTimestamp("create_time"));
            f.setUpdateTime(rs.getTimestamp("update_time"));
            f.setCreateBy(rs.getInt("create_by"));
            facilityList.add(f);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 将数据存入 request 属性，供 JSTL 使用
    request.setAttribute("facilityList", facilityList);
    request.setAttribute("currentPage", pageNo);
    request.setAttribute("totalPages", (int) Math.ceil((double) totalRecords / pageSize));
    request.setAttribute("type", type);
    request.setAttribute("status", statusParam);
    request.setAttribute("keyword", keyword);
%>

<!-- 内容区域：设施管理 -->
<div class="container-fluid">
    <!-- 调试信息：显示 facilityList 状态 -->

    <!-- 页面标题及新增按钮 -->
    <div class="row mb-3">
        <div class="col-md-6">
            <h4>设施设备管理</h4>
        </div>
        <div class="col-md-6 text-end">
            <a href="${pageContext.request.contextPath}/manager/facility/edit" class="btn btn-primary">
                <i class="bx bx-plus"></i> 新增设施
            </a>
        </div>
    </div>

    <!-- 搜索筛选栏 -->
    <div class="card mb-3">
        <div class="card-body">
            <form id="searchForm" class="row g-3" method="get" action="${pageContext.request.contextPath}/manager_facility_manage.jsp">
                <div class="col-md-3">
                    <label class="form-label">设施类型</label>
                    <select class="form-select" name="type">
                        <option value="">全部</option>
                        <option value="电梯" ${param.type == '电梯' ? 'selected' : ''}>电梯</option>
                        <option value="消防" ${param.type == '消防' ? 'selected' : ''}>消防设施</option>
                        <option value="监控" ${param.type == '监控' ? 'selected' : ''}>监控系统</option>
                        <option value="空调" ${param.type == '空调' ? 'selected' : ''}>空调/通风</option>
                        <option value="路灯" ${param.type == '路灯' ? 'selected' : ''}>路灯</option>
                        <option value="绿植" ${param.type == '绿植' ? 'selected' : ''}>绿植景观</option>
                        <option value="其他" ${param.type == '其他' ? 'selected' : ''}>其他</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label">状态</label>
                    <select class="form-select" name="status">
                        <option value="">全部</option>
                        <option value="1" ${param.status == '1' ? 'selected' : ''}>正常</option>
                        <option value="2" ${param.status == '2' ? 'selected' : ''}>维护中</option>
                        <option value="3" ${param.status == '3' ? 'selected' : ''}>故障</option>
                        <option value="4" ${param.status == '4' ? 'selected' : ''}>停用</option>
                        <option value="5" ${param.status == '5' ? 'selected' : ''}>已拆除</option>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label">关键词</label>
                    <input type="text" class="form-control" name="keyword" placeholder="设施名称/编号/位置" value="${param.keyword}">
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <button type="submit" class="btn btn-outline-secondary w-100">搜索</button>
                </div>
            </form>
        </div>
    </div>

    <!-- 设施列表表格 -->
    <div class="card">
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead class="table-light">
                <tr>
                    <th>编号</th>
                    <th>设施名称</th>
                    <th>类型</th>
                    <th>位置</th>
                    <th>品牌/型号</th>
                    <th>安装日期</th>
                    <th>状态</th>
                    <th>下次维保</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${facilityList}" var="f">
                    <tr>
                        <td>${f.facilityCode}</td>
                        <td>${f.facilityName}</td>
                        <td>${f.facilityType}</td>
                        <td>${f.location}</td>
                        <td>${f.brand} ${f.model}</td>
                        <td>${f.installDate}</td>
                        <td>
                            <c:choose>
                                <c:when test="${f.status == 1}"><span class="badge bg-success">正常</span></c:when>
                                <c:when test="${f.status == 2}"><span class="badge bg-warning">维护中</span></c:when>
                                <c:when test="${f.status == 3}"><span class="badge bg-danger">故障</span></c:when>
                                <c:when test="${f.status == 4}"><span class="badge bg-secondary">停用</span></c:when>
                                <c:when test="${f.status == 5}"><span class="badge bg-dark">已拆除</span></c:when>
                            </c:choose>
                        </td>
                        <td>${f.nextMaintainDate}</td>
                        <td>
                            <a href="${pageContext.request.contextPath}/manager/facility/view?id=${f.id}" class="btn btn-sm btn-outline-primary" title="查看"><i class="bx bx-show"></i></a>
                            <a href="${pageContext.request.contextPath}/manager/facility/edit?id=${f.id}" class="btn btn-sm btn-outline-success" title="编辑"><i class="bx bx-edit"></i></a>
                            <a href="${pageContext.request.contextPath}/manager/facility/maintenance/list?facilityId=${f.id}" class="btn btn-sm btn-outline-info" title="维保记录"><i class="bx bx-history"></i></a>
                            <a href="javascript:void(0)" onclick="changeStatus(${f.id}, '${f.status}')" class="btn btn-sm btn-outline-warning" title="变更状态"><i class="bx bx-transfer"></i></a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty facilityList}">
                    <tr><td colspan="9" class="text-center">暂无设施记录</td></tr>
                </c:if>
                </tbody>
            </table>
            <!-- 分页组件 -->
            <c:if test="${totalPages > 1}">
                <nav>
                    <ul class="pagination justify-content-center">
                        <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                            <a class="page-link" href="?page=${currentPage-1}&type=${type}&status=${status}&keyword=${keyword}">上一页</a>
                        </li>
                        <c:forEach begin="1" end="${totalPages}" var="i">
                            <li class="page-item ${i == currentPage ? 'active' : ''}">
                                <a class="page-link" href="?page=${i}&type=${type}&status=${status}&keyword=${keyword}">${i}</a>
                            </li>
                        </c:forEach>
                        <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                            <a class="page-link" href="?page=${currentPage+1}&type=${type}&status=${status}&keyword=${keyword}">下一页</a>
                        </li>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>

<!-- 模态框：状态变更 -->
<div class="modal fade" id="statusModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">变更设施状态</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="statusForm">
                    <input type="hidden" name="id" id="facilityId">
                    <div class="mb-3">
                        <label class="form-label">新状态</label>
                        <select class="form-select" name="status" id="newStatus" required>
                            <option value="1">正常</option>
                            <option value="2">维护中</option>
                            <option value="3">故障</option>
                            <option value="4">停用</option>
                            <option value="5">已拆除</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">备注</label>
                        <textarea class="form-control" name="remarks" rows="2"></textarea>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn btn-primary" id="saveStatusBtn">保存</button>
            </div>
        </div>
    </div>
</div>

<!-- 自定义脚本 -->
<script>
    // 打开状态变更模态框
    window.changeStatus = function(id, currentStatus) {
        $('#facilityId').val(id);
        // 预选当前状态（可选，但允许修改）
        $('#newStatus').val(currentStatus);
        $('#statusModal').modal('show');
    };

    // 提交状态变更
    $('#saveStatusBtn').click(function() {
        var formData = $('#statusForm').serialize();
        $.post('${pageContext.request.contextPath}/manager/facility/changeStatus', formData, function(res) {
            if (res.success) {
                $('#statusModal').modal('hide');
                location.reload();
            } else {
                alert('操作失败：' + res.message);
            }
        }, 'json');
    });
</script>

<%@ include file="public_manager_footer.jsp"%>