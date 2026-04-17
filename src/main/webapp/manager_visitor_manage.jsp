<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.sql.*, com.gzsz.util.DBUtil" %>
<%@ include file="public_manager_header_new.jsp" %>

<%
    // 处理操作请求（确认或取消）
    String action = request.getParameter("action");
    String reservationIdStr = request.getParameter("reservationId");
    String filterStatus = request.getParameter("statusFilter");

    if (action != null && reservationIdStr != null) {
        try {
            int reservationId = Integer.parseInt(reservationIdStr);
            Connection conn = null;
            PreparedStatement pstmt = null;
            try {
                conn = DBUtil.getConnection();
                if ("confirm".equals(action)) {
                    String sql = "UPDATE reservation SET status = 'confirmed' WHERE id = ?";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setInt(1, reservationId);
                    pstmt.executeUpdate();
                } else if ("cancel".equals(action)) {
                    String sql = "UPDATE reservation SET status = 'cancelled' WHERE id = ?";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setInt(1, reservationId);
                    pstmt.executeUpdate();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            } finally {
                DBUtil.close(null, pstmt, conn);
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
        }
        // 重定向到本页面，避免刷新时重复提交
        String redirectUrl = "manager_visitor_manage.jsp";
        if (filterStatus != null && !filterStatus.isEmpty()) {
            redirectUrl += "?statusFilter=" + filterStatus;
        }
        response.sendRedirect(redirectUrl);
        return;
    }

    // 获取当前登录管理员的ID（假设已存入session）
    Integer adminId = (Integer) session.getAttribute("userId");
    // 获取管理员管理的小区ID列表（简化：若未实现小区权限，则查询所有预定）
    List<Integer> communityIds = new ArrayList<>();
    if (adminId != null) {
        // 从 admin_community 表查询
        String sql = "SELECT community_id FROM admin_community WHERE admin_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, adminId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                communityIds.add(rs.getInt("community_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
    }

    // 构建查询条件
    StringBuilder querySql = new StringBuilder();
    List<Object> params = new ArrayList<>();
    querySql.append("SELECT r.*, u.username, u.phone, h.room_no, h.address, c.community_name ");
    querySql.append("FROM reservation r ");
    querySql.append("LEFT JOIN users u ON r.user_id = u.id ");
    querySql.append("LEFT JOIN houses h ON r.room_id = h.id ");
    querySql.append("LEFT JOIN community c ON h.community_id = c.id ");
    querySql.append("WHERE 1=1 ");

    if (!communityIds.isEmpty()) {
        querySql.append("AND h.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) querySql.append(",");
            querySql.append("?");
        }
        querySql.append(") ");
        params.addAll(communityIds);
    }

    if (filterStatus != null && !filterStatus.isEmpty() && !"all".equals(filterStatus)) {
        querySql.append("AND r.status = ? ");
        params.add(filterStatus);
    }

    querySql.append("ORDER BY r.create_time DESC");

    // 执行查询
    List<Map<String, Object>> reservationList = new ArrayList<>();
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        pstmt = conn.prepareStatement(querySql.toString());
        for (int i = 0; i < params.size(); i++) {
            pstmt.setObject(i + 1, params.get(i));
        }
        rs = pstmt.executeQuery();
        ResultSetMetaData meta = rs.getMetaData();
        while (rs.next()) {
            Map<String, Object> row = new HashMap<>();
            for (int i = 1; i <= meta.getColumnCount(); i++) {
                row.put(meta.getColumnName(i), rs.getObject(i));
            }
            reservationList.add(row);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    // 获取状态统计（用于筛选显示）
    Map<String, Integer> statusCount = new HashMap<>();
    statusCount.put("pending", 0);
    statusCount.put("confirmed", 0);
    statusCount.put("cancelled", 0);
    statusCount.put("completed", 0);
    for (Map<String, Object> res : reservationList) {
        String status = (String) res.get("status");
        statusCount.put(status, statusCount.getOrDefault(status, 0) + 1);
    }
%>

<div class="container-fluid">
    <div class="row">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h5 class="card-title">预定办理</h5>
                    <p class="card-text">业主提交的房间预定申请，可在此确认入住或取消预定。</p>
                </div>
                <div class="card-body">
                    <!-- 状态筛选栏 -->
                    <div class="row mb-3">
                        <div class="col-md-8">
                            <form method="get" action="manager_visitor_manage.jsp" class="row g-3">
                                <div class="col-auto">
                                    <label for="statusFilter" class="col-form-label">状态筛选：</label>
                                </div>
                                <div class="col-auto">
                                    <select class="form-select" id="statusFilter" name="statusFilter">
                                        <option value="all" <%= "all".equals(filterStatus) || filterStatus == null ? "selected" : "" %>>全部 (<%= reservationList.size() %>)</option>
                                        <option value="pending" <%= "pending".equals(filterStatus) ? "selected" : "" %>>待处理 (<%= statusCount.get("pending") %>)</option>
                                        <option value="confirmed" <%= "confirmed".equals(filterStatus) ? "selected" : "" %>>已确认 (<%= statusCount.get("confirmed") %>)</option>
                                        <option value="cancelled" <%= "cancelled".equals(filterStatus) ? "selected" : "" %>>已取消 (<%= statusCount.get("cancelled") %>)</option>
                                        <option value="completed" <%= "completed".equals(filterStatus) ? "selected" : "" %>>已完成 (<%= statusCount.get("completed") %>)</option>
                                    </select>
                                </div>
                                <div class="col-auto">
                                    <button type="submit" class="btn btn-primary">筛选</button>
                                </div>
                                <div class="col-auto">
                                    <a href="manager_visitor_manage.jsp" class="btn btn-outline-secondary">重置</a>
                                </div>
                            </form>
                        </div>
                    </div>

                    <!-- 预定列表表格 -->
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>申请人</th>
                                <th>联系电话</th>
                                <th>小区名称</th>
                                <th>房间号</th>
                                <th>地址</th>
                                <th>申请日期</th>
                                <th>结束日期</th>
                                <th>人数</th>
                                <th>状态</th>
                                <th>提交时间</th>
                                <th>备注</th>
                                <th>操作</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% if (reservationList.isEmpty()) { %>
                            <tr>
                                <td colspan="13" class="text-center py-4">
                                    <div class="text-muted">
                                        <i class="bx bx-calendar-x display-4"></i>
                                        <h5 class="mt-3">暂无预定记录</h5>
                                        <p>业主提交的预定将显示在此处</p>
                                    </div>
                                </td>
                            </tr>
                            <% } else { %>
                            <% for (Map<String, Object> res : reservationList) {
                                String status = (String) res.get("status");
                                String statusBadge = "";
                                switch (status) {
                                    case "pending": statusBadge = "bg-warning text-dark"; break;
                                    case "confirmed": statusBadge = "bg-success text-white"; break;
                                    case "cancelled": statusBadge = "bg-secondary text-white"; break;
                                    case "completed": statusBadge = "bg-info text-white"; break;
                                    default: statusBadge = "bg-light text-dark";
                                }
                            %>
                            <tr>
                                <td><%= res.get("id") %></td>
                                <td><%= res.get("username") != null ? res.get("username") : "-" %></td>
                                <td><%= res.get("phone") != null ? res.get("phone") : "-" %></td>
                                <td><%= res.get("community_name") != null ? res.get("community_name") : "-" %></td>
                                <td><%= res.get("room_no") != null ? res.get("room_no") : "-" %></td>
                                <td><%= res.get("address") != null ? res.get("address") : "-" %></td>
                                <td><%= res.get("check_in_date") %></td>
                                <td><%= res.get("check_out_date") %></td>
                                <td><%= res.get("guests") %></td>
                                <td><span class="badge <%= statusBadge %>"><%= status %></span></td>
                                <td><%= res.get("create_time") %></td>
                                <td><%= res.get("remarks") != null ? res.get("remarks") : "-" %></td>
                                <td>
                                    <% if ("pending".equals(status)) { %>
                                    <form method="post" style="display:inline;" onsubmit="return confirm('确认该预定？')">
                                        <input type="hidden" name="action" value="confirm">
                                        <input type="hidden" name="reservationId" value="<%= res.get("id") %>">
                                        <input type="hidden" name="statusFilter" value="<%= filterStatus != null ? filterStatus : "" %>">
                                        <button type="submit" class="btn btn-sm btn-success" title="确认入住">
                                            <i class="bx bx-check"></i> 确认
                                        </button>
                                    </form>
                                    <form method="post" style="display:inline;" onsubmit="return confirm('确定取消该预定？')">
                                        <input type="hidden" name="action" value="cancel">
                                        <input type="hidden" name="reservationId" value="<%= res.get("id") %>">
                                        <input type="hidden" name="statusFilter" value="<%= filterStatus != null ? filterStatus : "" %>">
                                        <button type="submit" class="btn btn-sm btn-secondary" title="取消预定">
                                            <i class="bx bx-x"></i> 取消
                                        </button>
                                    </form>
                                    <% } else { %>
                                    <span class="text-muted">-</span>
                                    <% } %>
                                </td>
                            </tr>
                            <% } %>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp" %>