<%@ page import="java.util.*, java.sql.*, com.gzsz.util.DBUtil" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_manager_header_new.jsp" %>

<%
    // 直接使用头部已声明的 username 变量（无需重新声明）
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    // 直接使用头部已获取的 userInfo 变量
    int adminId = 0;
    if (userInfo != null && userInfo.get("id") != null) {
        adminId = (int) userInfo.get("id");
    } else {
        out.println("<script>alert('无法获取用户信息，请重新登录'); location.href='login.jsp';</script>");
        return;
    }

    // 获取管理员管理的小区ID列表
    List<Integer> communityIds = DBUtil.getAdminCommunities(adminId);
    boolean hasCommunities = (communityIds != null && !communityIds.isEmpty());

    // 处理回复提交
    String action = request.getParameter("action");
    if ("reply".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String complaintIdStr = request.getParameter("complaintId");
        String responseText = request.getParameter("response");
        String newStatus = request.getParameter("status");

        if (complaintIdStr != null && responseText != null && newStatus != null) {
            try {
                int complaintId = Integer.parseInt(complaintIdStr);
                int rows = DBUtil.updateComplaintResponse(complaintId, responseText, adminId, newStatus);
                if (rows > 0) {
                    response.sendRedirect("manager_complaint_list.jsp?success=1");
                } else {
                    response.sendRedirect("manager_complaint_list.jsp?error=1");
                }
                return;
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("manager_complaint_list.jsp?error=2");
                return;
            }
        }
    }

    // 获取过滤状态参数
    String filterStatus = request.getParameter("status");
    if (filterStatus == null || filterStatus.isEmpty()) {
        filterStatus = "";
    }

    // 查询投诉建议列表
    List<Map<String, Object>> complaintList = new ArrayList<>();
    if (hasCommunities) {
        complaintList = DBUtil.getComplaintsByCommunityIds(communityIds, filterStatus.isEmpty() ? null : filterStatus);
    }
%>

<div class="container-fluid">
    <!-- 提示信息 -->
    <% if ("1".equals(request.getParameter("success"))) { %>
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        回复成功！
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <% } else if ("1".equals(request.getParameter("error")) || "2".equals(request.getParameter("error"))) { %>
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        操作失败，请重试。
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <% } %>

    <!-- 页面标题和过滤 -->
    <div class="row">
        <div class="col-12">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5 class="mb-0">投诉建议管理</h5>
                    <div class="d-flex">
                        <select class="form-select me-2" id="statusFilter" style="width: 150px;" onchange="filterByStatus()">
                            <option value="">全部状态</option>
                            <option value="pending" <%= "pending".equals(filterStatus) ? "selected" : "" %>>待处理</option>
                            <option value="processing" <%= "processing".equals(filterStatus) ? "selected" : "" %>>处理中</option>
                            <option value="completed" <%= "completed".equals(filterStatus) ? "selected" : "" %>>已完成</option>
                        </select>
                        <input type="text" class="form-control me-2" placeholder="搜索标题/内容" id="searchInput" style="width: 200px;">
                        <button class="btn btn-primary" onclick="search()">搜索</button>
                    </div>
                </div>
                <div class="card-body">
                    <% if (!hasCommunities) { %>
                    <div class="alert alert-warning">
                        您目前没有管理任何小区，无法查看投诉建议。请先关联小区。
                    </div>
                    <% } else if (complaintList.isEmpty()) { %>
                    <div class="alert alert-info">
                        暂无符合条件的投诉建议记录。
                    </div>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead>
                            <tr>
                                <th>单号</th>
                                <th>类型</th>
                                <th>标题</th>
                                <th>提交人</th>
                                <th>联系电话</th>
                                <th>提交时间</th>
                                <th>状态</th>
                                <th>优先级</th>
                                <th>操作</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% for (Map<String, Object> item : complaintList) {
                                String status = (String) item.get("status");
                                String statusText = "";
                                String statusClass = "";
                                if ("pending".equals(status)) {
                                    statusText = "待处理";
                                    statusClass = "badge bg-warning";
                                } else if ("processing".equals(status)) {
                                    statusText = "处理中";
                                    statusClass = "badge bg-info";
                                } else if ("completed".equals(status)) {
                                    statusText = "已完成";
                                    statusClass = "badge bg-success";
                                } else {
                                    statusText = status;
                                    statusClass = "badge bg-secondary";
                                }

                                String priority = (String) item.get("priority");
                                String priorityText = "";
                                if ("urgent".equals(priority)) {
                                    priorityText = "紧急";
                                } else if ("high".equals(priority)) {
                                    priorityText = "高";
                                } else if ("normal".equals(priority)) {
                                    priorityText = "普通";
                                } else {
                                    priorityText = "低";
                                }
                            %>
                            <tr>
                                <td><%= item.get("complaint_no") %></td>
                                <td><%= "complaint".equals(item.get("type")) ? "投诉" : "建议" %></td>
                                <td><%= item.get("title") %></td>
                                <td><%= item.get("submit_username") %></td>
                                <td><%= item.get("submit_phone") != null ? item.get("submit_phone") : "" %></td>
                                <td><%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(item.get("create_time")) %></td>
                                <td><span class="<%= statusClass %>"><%= statusText %></span></td>
                                <td><%= priorityText %></td>
                                <td>
                                    <button class="btn btn-sm btn-outline-primary me-1"
                                            onclick="viewDetail(<%= item.get("id") %>, '<%= item.get("title") %>', '<%= item.get("content") %>', '<%= item.get("response") == null ? "" : item.get("response") %>', '<%= statusText %>', '<%= item.get("submit_username") %>', '<%= item.get("submit_phone") %>', '<%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(item.get("create_time")) %>')">
                                        查看
                                    </button>
                                    <% if (!"completed".equals(status)) { %>
                                    <button class="btn btn-sm btn-outline-success"
                                            onclick="replyComplaint(<%= item.get("id") %>, '<%= item.get("title") %>', '<%= item.get("content") %>', '<%= status %>')">
                                        回复
                                    </button>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 查看详情模态框 -->
<div class="modal fade" id="detailModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">投诉建议详情</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <table class="table table-bordered">
                    <tr>
                        <th style="width: 120px;">提交人</th>
                        <td><span id="detailSubmitter"></span></td>
                        <th>联系电话</th>
                        <td><span id="detailPhone"></span></td>
                    </tr>
                    <tr>
                        <th>提交时间</th>
                        <td><span id="detailTime"></span></td>
                        <th>状态</th>
                        <td><span id="detailStatus" class="badge"></span></td>
                    </tr>
                    <tr>
                        <th>标题</th>
                        <td colspan="3"><span id="detailTitle"></span></td>
                    </tr>
                    <tr>
                        <th>内容</th>
                        <td colspan="3"><div id="detailContent" class="p-2 bg-light rounded"></div></td>
                    </tr>
                    <tr>
                        <th>物业回复</th>
                        <td colspan="3"><div id="detailResponse" class="p-2 bg-light rounded"></div></td>
                    </tr>
                </table>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">关闭</button>
            </div>
        </div>
    </div>
</div>

<!-- 回复模态框 -->
<div class="modal fade" id="replyModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="manager_complaint_list.jsp">
                <input type="hidden" name="action" value="reply">
                <input type="hidden" name="complaintId" id="replyId">
                <div class="modal-header">
                    <h5 class="modal-title">回复投诉建议</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">标题</label>
                        <p id="replyTitle" class="form-control-static border p-2 rounded bg-light"></p>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">原始内容</label>
                        <p id="replyContent" class="form-control-static border p-2 rounded bg-light" style="min-height: 80px;"></p>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">回复内容 <span class="text-danger">*</span></label>
                        <textarea name="response" class="form-control" rows="4" required maxlength="1000"></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">更新状态</label>
                        <select name="status" class="form-select" id="replyStatus">
                            <option value="pending">待处理</option>
                            <option value="processing">处理中</option>
                            <option value="completed">已完成</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn btn-primary">提交回复</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function filterByStatus() {
        var status = document.getElementById('statusFilter').value;
        var url = 'manager_complaint_list.jsp';
        if (status) {
            url += '?status=' + status;
        }
        window.location.href = url;
    }

    function search() {
        var keyword = document.getElementById('searchInput').value;
        // 简单实现：跳转并附加 keyword 参数，实际需要在后端实现搜索，这里先略
        alert('搜索功能需后端配合，当前演示仅支持状态过滤。');
    }

    function viewDetail(id, title, content, response, status, submitter, phone, time) {
        document.getElementById('detailTitle').innerText = title;
        document.getElementById('detailContent').innerText = content;
        document.getElementById('detailResponse').innerText = response || '暂无回复';
        document.getElementById('detailSubmitter').innerText = submitter;
        document.getElementById('detailPhone').innerText = phone || '无';
        document.getElementById('detailTime').innerText = time;
        var statusSpan = document.getElementById('detailStatus');
        statusSpan.innerText = status;
        statusSpan.className = 'badge';
        if (status === '已完成') {
            statusSpan.classList.add('bg-success');
        } else if (status === '处理中') {
            statusSpan.classList.add('bg-info');
        } else {
            statusSpan.classList.add('bg-warning');
        }
        var modal = new bootstrap.Modal(document.getElementById('detailModal'));
        modal.show();
    }

    function replyComplaint(id, title, content, currentStatus) {
        document.getElementById('replyId').value = id;
        document.getElementById('replyTitle').innerText = title;
        document.getElementById('replyContent').innerText = content;
        var select = document.getElementById('replyStatus');
        // 设置当前状态选中
        for (var i = 0; i < select.options.length; i++) {
            if (select.options[i].value === currentStatus) {
                select.options[i].selected = true;
                break;
            }
        }
        var modal = new bootstrap.Modal(document.getElementById('replyModal'));
        modal.show();
    }
</script>

<%@ include file="public_manager_footer.jsp" %>