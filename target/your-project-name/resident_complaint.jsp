<%@ page import="java.util.*, java.sql.*, com.gzsz.util.DBUtil" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_resident_header.jsp" %>
<%
    // 强制设置请求编码（必须在任何 request.getParameter 之前）
    request.setCharacterEncoding("UTF-8");
    response.setContentType("text/html;charset=UTF-8");
    response.setCharacterEncoding("UTF-8");

    // 获取当前登录用户信息
    String currentUsername = (String) session.getAttribute("username");
    if (currentUsername == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取用户ID和所属小区ID
    Map<String, Object> userInfo = DBUtil.getUserInfo(currentUsername);
    int userId = 0;
    if (userInfo != null && userInfo.get("id") != null) {
        userId = (int) userInfo.get("id");
    } else {
        out.println("<script>alert('无法获取用户信息，请重新登录'); location.href='login.jsp';</script>");
        return;
    }

    // 获取用户小区ID（通过业主关联）
    Integer communityId = DBUtil.getUserCommunityId(userId);
    if (communityId == null) {
        // 若未关联房屋，可设置默认小区或提示
        communityId = 1; // 默认阳光花园，可根据实际情况调整
    }

    // 处理表单提交（新增投诉/建议）
    String action = request.getParameter("action");
    if ("submit".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        String type = request.getParameter("type");
        String title = request.getParameter("title");
        String content = request.getParameter("content");

        // ========== 调试输出：查看接收到的参数是否乱码 ==========
        System.out.println("===== 调试信息 =====");
        System.out.println("type: " + type);
        System.out.println("title: " + title);
        System.out.println("content: " + content);
        System.out.println("====================");
        // ===================================================

        // 可选：如果接收到的参数乱码，尝试转换（仅作后备方案）
        // 若页面正常，可注释掉以下代码
        // if (title != null && title.getBytes().length > 0 && !title.equals(new String(title.getBytes("ISO-8859-1"), "UTF-8"))) {
        //     title = new String(title.getBytes("ISO-8859-1"), "UTF-8");
        // }
        // if (content != null) {
        //     content = new String(content.getBytes("ISO-8859-1"), "UTF-8");
        // }

        if (type != null && title != null && content != null &&
                !title.trim().isEmpty() && !content.trim().isEmpty()) {
            int result = DBUtil.insertComplaint(type, title, content, userId, communityId);
            if (result > 0) {
                response.sendRedirect("resident_complaint.jsp?success=1");
                return;
            } else {
                response.sendRedirect("resident_complaint.jsp?error=1");
                return;
            }
        } else {
            response.sendRedirect("resident_complaint.jsp?error=2"); // 参数不完整
            return;
        }
    }

    // 查询当前用户的所有投诉建议
    List<Map<String, Object>> complaintList = new ArrayList<>();
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        String sql = "SELECT id, complaint_no, type, title, content, status, priority, response, create_time " +
                "FROM complaints WHERE submit_by = ? ORDER BY create_time DESC";
        conn = DBUtil.getConnection();
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        while (rs.next()) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", rs.getInt("id"));
            map.put("complaint_no", rs.getString("complaint_no"));
            map.put("type", rs.getString("type"));
            map.put("title", rs.getString("title"));
            map.put("content", rs.getString("content"));
            map.put("status", rs.getString("status"));
            map.put("priority", rs.getString("priority"));
            map.put("response", rs.getString("response"));
            map.put("create_time", rs.getTimestamp("create_time"));
            complaintList.add(map);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }
%>

<div class="container-fluid">
    <!-- 提示信息 -->
    <% if ("1".equals(request.getParameter("success"))) { %>
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        提交成功！物业将尽快处理。
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <% } else if ("1".equals(request.getParameter("error"))) { %>
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        提交失败，请稍后重试。
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <% } else if ("2".equals(request.getParameter("error"))) { %>
    <div class="alert alert-warning alert-dismissible fade show" role="alert">
        请完整填写标题和内容。
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <% } %>

    <div class="row">
        <!-- 左侧：提交表单 -->
        <div class="col-lg-4">
            <div class="card">
                <div class="card-header">
                    <h5 class="mb-0">提交新投诉/建议</h5>
                </div>
                <div class="card-body">
                    <form method="post" action="resident_complaint.jsp" accept-charset="UTF-8">
                        <input type="hidden" name="action" value="submit">
                        <div class="mb-3">
                            <label class="form-label">类型</label>
                            <select name="type" class="form-select">
                                <option value="complaint">投诉</option>
                                <option value="suggestion">建议</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">标题</label>
                            <input type="text" name="title" class="form-control" required maxlength="100">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">内容</label>
                            <textarea name="content" class="form-control" rows="5" required maxlength="2000"></textarea>
                        </div>
                        <button type="submit" class="btn btn-primary">提交</button>
                    </form>
                </div>
            </div>
        </div>

        <!-- 右侧：历史列表 -->
        <div class="col-lg-8">
            <div class="card">
                <div class="card-header">
                    <h5 class="mb-0">我的投诉建议记录</h5>
                </div>
                <div class="card-body">
                    <% if (complaintList.isEmpty()) { %>
                    <p class="text-muted">暂无历史记录，您可以提交新的投诉或建议。</p>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead>
                            实例
                            <th>单号</th>
                            <th>类型</th>
                            <th>标题</th>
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
                                String priorityIcon = "";
                                if ("urgent".equals(priority)) {
                                    priorityIcon = "<i class='bx bxs-error-circle text-danger' title='紧急'></i>";
                                } else if ("high".equals(priority)) {
                                    priorityIcon = "<i class='bx bxs-flag-alt text-warning' title='高'></i>";
                                } else if ("normal".equals(priority)) {
                                    priorityIcon = "<i class='bx bx-flag text-info' title='普通'></i>";
                                } else {
                                    priorityIcon = "<i class='bx bx-flag text-secondary' title='低'></i>";
                                }
                            %>
                            实例
                            <td><%= item.get("complaint_no") %></td>
                            <td><%= "complaint".equals(item.get("type")) ? "投诉" : "建议" %></td>
                            <td><%= item.get("title") %></td>
                            <td><%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(item.get("create_time")) %></td>
                            <td><span class="<%= statusClass %>"><%= statusText %></span></td>
                            <td><%= priorityIcon %></td>
                            <td>
                                <button type="button" class="btn btn-sm btn-outline-primary"
                                        data-bs-toggle="modal"
                                        data-bs-target="#detailModal"
                                        data-title="<%= item.get("title") %>"
                                        data-content="<%= item.get("content") %>"
                                        data-response="<%= item.get("response") == null ? "" : item.get("response") %>"
                                        data-status="<%= statusText %>">
                                    查看
                                </button>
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

<!-- 详情模态框 -->
<div class="modal fade" id="detailModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">投诉建议详情</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <p><strong>标题：</strong><span id="detailTitle"></span></p>
                <p><strong>内容：</strong></p>
                <p id="detailContent" class="border p-2 rounded bg-light"></p>
                <p><strong>状态：</strong><span id="detailStatus" class="badge"></span></p>
                <p><strong>物业回复：</strong></p>
                <p id="detailResponse" class="border p-2 rounded bg-light text-muted"></p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">关闭</button>
            </div>
        </div>
    </div>
</div>

<script>
    // 填充模态框数据
    $('#detailModal').on('show.bs.modal', function (event) {
        var button = $(event.relatedTarget);
        var title = button.data('title');
        var content = button.data('content');
        var response = button.data('response') || '暂无回复';
        var status = button.data('status');

        var modal = $(this);
        modal.find('#detailTitle').text(title);
        modal.find('#detailContent').text(content);
        modal.find('#detailResponse').text(response);
        modal.find('#detailStatus').text(status).removeClass().addClass('badge').addClass(
            status === '已完成' ? 'bg-success' : (status === '处理中' ? 'bg-info' : 'bg-warning')
        );
    });
</script>

<%@ include file="public_resident_footer.jsp" %>