<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, com.gzsz.util.DBUtil" %>
<%@ include file="public_resident_header.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取当前用户ID
    int userId = -1;
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    List<Map<String, Object>> repairList = new ArrayList<>();

    try {
        conn = DBUtil.getConnection();

        // 查询用户ID
        String sqlUserId = "SELECT id FROM users WHERE username = ?";
        pstmt = conn.prepareStatement(sqlUserId);
        pstmt.setString(1, username);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            userId = rs.getInt("id");
        }
        rs.close();
        pstmt.close();

        if (userId == -1) {
            out.println("<div class='alert alert-danger'>无法获取用户信息，请重新登录。</div>");
            return;
        }

        // 处理撤回操作（需在获取 userId 之后）
        String action = request.getParameter("action");
        if ("cancel".equals(action)) {
            String idStr = request.getParameter("id");
            if (idStr != null && !idStr.isEmpty()) {
                int repairId = Integer.parseInt(idStr);
                // 验证该报修属于当前用户且状态为 pending
                String sqlCheck = "SELECT status, report_by FROM repairs WHERE id = ?";
                try (PreparedStatement pstmtCheck = conn.prepareStatement(sqlCheck)) {
                    pstmtCheck.setInt(1, repairId);
                    try (ResultSet rsCheck = pstmtCheck.executeQuery()) {
                        if (rsCheck.next()) {
                            int reportBy = rsCheck.getInt("report_by");
                            String status = rsCheck.getString("status");
                            if (reportBy == userId && "pending".equals(status)) {
                                // 执行删除
                                String sqlDelete = "DELETE FROM repairs WHERE id = ?";
                                DBUtil.executeUpdate(sqlDelete, repairId);
                                response.sendRedirect("resident_repair_history.jsp");
                                return;
                            } else {
                                out.println("<script>alert('无法撤回：报修不存在或当前状态不允许撤回。'); window.location.href='resident_repair_history.jsp';</script>");
                                return;
                            }
                        } else {
                            out.println("<script>alert('报修记录不存在。'); window.location.href='resident_repair_history.jsp';</script>");
                            return;
                        }
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    out.println("<div class='alert alert-danger'>操作失败：" + e.getMessage() + "</div>");
                    return;
                }
            }
        }

        // 查询该用户的报修记录（排除已撤回的记录，此处我们通过物理删除实现，故无需排除）
        String sqlRepairs = "SELECT r.id, r.repair_no, r.title, r.description, r.status, r.create_time, " +
                "h.building_no, h.unit_no, h.room_no, u.phone " +
                "FROM repairs r " +
                "JOIN houses h ON r.house_id = h.id " +
                "LEFT JOIN users u ON r.report_by = u.id " +
                "WHERE r.report_by = ? " +
                "ORDER BY r.create_time DESC";
        pstmt = conn.prepareStatement(sqlRepairs);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();

        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        while (rs.next()) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", rs.getInt("id"));
            map.put("repair_no", rs.getString("repair_no"));
            map.put("title", rs.getString("title"));
            map.put("description", rs.getString("description"));
            map.put("status", rs.getString("status"));
            map.put("create_time", sdf.format(rs.getTimestamp("create_time")));
            map.put("building_no", rs.getString("building_no"));
            map.put("unit_no", rs.getString("unit_no"));
            map.put("room_no", rs.getString("room_no"));
            map.put("phone", rs.getString("phone"));
            repairList.add(map);
        }
        rs.close();
        pstmt.close();

    } catch (SQLException e) {
        e.printStackTrace();
        out.println("<div class='alert alert-danger'>数据库查询失败：" + e.getMessage() + "</div>");
        return;
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    // 检查是否从提交页面跳转过来（success=1）
    String success = request.getParameter("success");
%>

<div class="row">
    <div class="col-12">
        <div class="card">
            <div class="card-header d-flex justify-content-between align-items-center">
                <h5 class="mb-0">我的维修记录</h5>
                <a href="resident_repair_request.jsp" class="btn btn-primary shadow-sm rounded-pill px-4">
                    <i class='bx bx-plus-circle me-2'></i> 我要报修
                </a>
            </div>
            <div class="card-body">
                <% if ("1".equals(success)) { %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class='bx bx-check-circle'></i> 报修已成功提交，请等待物业处理。
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
                <% } %>

                <div class="table-responsive">
                    <table class="table table-striped table-bordered">
                        <thead>
                        实例
                        <th>报修单号</th>
                        <th>楼宇号</th>
                        <th>单元号</th>
                        <th>房间号</th>
                        <th>联系人手机</th>
                        <th>维修类型</th>
                        <th>问题描述</th>
                        <th>申请时间</th>
                        <th>状态</th>
                        <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <% if (repairList.isEmpty()) { %>
                        <tr>
                            <td colspan="10" class="text-center">暂无报修记录</td>
                        </tr>
                        <% } else {
                            for (Map<String, Object> item : repairList) {
                                String status = (String) item.get("status");
                                String statusClass = "";
                                String statusText = "";
                                if ("pending".equals(status)) {
                                    statusClass = "bg-warning";
                                    statusText = "待处理";
                                } else if ("processing".equals(status)) {
                                    statusClass = "bg-info";
                                    statusText = "处理中";
                                } else if ("completed".equals(status)) {
                                    statusClass = "bg-success";
                                    statusText = "已完成";
                                } else {
                                    statusClass = "bg-secondary";
                                    statusText = status;
                                }
                        %>
                        <tr>
                            <td><%= item.get("repair_no") %></td>
                            <td><%= item.get("building_no") %></td>
                            <td><%= item.get("unit_no") %></td>
                            <td><%= item.get("room_no") %></td>
                            <td><%= item.get("phone") != null ? item.get("phone") : "无" %></td>
                            <td><%= item.get("title") %></td>
                            <td><%= item.get("description") %></td>
                            <td><%= item.get("create_time") %></td>
                            <td><span class="badge <%= statusClass %>"><%= statusText %></span></td>
                            <td>
                                <a href="?action=cancel&id=<%= item.get("id") %>" class="btn btn-sm btn-danger" onclick="return confirm('确定要撤回该报修吗？');">撤回</a>
                            </td>
                        </tr>
                        <%
                                }
                            } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="public_resident_footer.jsp" %>