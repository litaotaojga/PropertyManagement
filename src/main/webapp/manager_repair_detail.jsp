<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, com.gzsz.util.DBUtil" %>
<%@ include file="public_manager_header_new.jsp" %>

<%
    // 获取报修ID参数
    String idStr = request.getParameter("id");
    if (idStr == null || idStr.isEmpty()) {
        response.sendRedirect("manager_repair_list.jsp");
        return;
    }

    int repairId = Integer.parseInt(idStr);

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    Map<String, Object> repair = null;

    try {
        conn = DBUtil.getConnection();

        // 查询报修详情，关联房屋和报修人信息以便展示更多上下文
        String sql = "SELECT r.*, h.building_no, h.unit_no, h.room_no, u.username AS report_name, u.phone AS report_phone " +
                "FROM repairs r " +
                "LEFT JOIN houses h ON r.house_id = h.id " +
                "LEFT JOIN users u ON r.report_by = u.id " +
                "WHERE r.id = ?";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, repairId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            repair = new HashMap<>();
            repair.put("id", rs.getInt("id"));
            repair.put("repair_no", rs.getString("repair_no"));
            repair.put("title", rs.getString("title"));
            repair.put("description", rs.getString("description"));
            repair.put("images", rs.getString("images"));
            repair.put("status", rs.getString("status"));
            repair.put("priority", rs.getString("priority"));
            repair.put("cost", rs.getBigDecimal("cost"));
            repair.put("feedback", rs.getString("feedback"));
            repair.put("completion_date", rs.getDate("completion_date")); // java.sql.Date
            repair.put("create_time", rs.getTimestamp("create_time"));
            repair.put("building_no", rs.getString("building_no"));
            repair.put("unit_no", rs.getString("unit_no"));
            repair.put("room_no", rs.getString("room_no"));
            repair.put("report_name", rs.getString("report_name"));
            repair.put("report_phone", rs.getString("report_phone"));
        }

    } catch (SQLException e) {
        e.printStackTrace();
        out.println("<div class='alert alert-danger'>数据库查询失败：" + e.getMessage() + "</div>");
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    if (repair == null) {
        // 报修记录不存在，跳转回列表页
        response.sendRedirect("manager_repair_list.jsp");
        return;
    }

    // 格式化日期 - 修正 Date 歧义问题
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    String createTimeStr = repair.get("create_time") != null ? sdf.format((Timestamp) repair.get("create_time")) : "";

    String completionDateStr = "";
    Object completionDateObj = repair.get("completion_date");
    if (completionDateObj != null) {
        // 明确使用 java.sql.Date 进行转换
        java.sql.Date sqlDate = (java.sql.Date) completionDateObj;
        completionDateStr = new SimpleDateFormat("yyyy-MM-dd").format(sqlDate);
    }

    // 状态标签映射
    String status = (String) repair.get("status");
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

<div class="row">
    <div class="col-12">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">报修详情</h5>
                <div class="ms-auto">
                    <a href="manager_repair_list.jsp" class="btn btn-sm btn-secondary">
                        <i class='bx bx-arrow-back'></i> 返回列表
                    </a>
                </div>
            </div>
            <div class="card-body">
                <!-- 基本信息卡片 -->
                <div class="row">
                    <div class="col-md-6">
                        <table class="table table-bordered">
                            <tr>
                                <th style="width: 30%;">报修单号</th>
                                <td><%= repair.get("repair_no") %></td>
                            </tr>
                            <tr>
                                <th>报修标题</th>
                                <td><%= repair.get("title") %></td>
                            </tr>
                            <tr>
                                <th>图片URL</th>
                                <td>
                                    <%
                                        String images = (String) repair.get("images");
                                        if (images != null && !images.isEmpty()) {
                                            // 假设图片URL可能包含多个，用逗号分隔
                                            String[] imgArr = images.split(",");
                                            for (String img : imgArr) {
                                                out.println("<a href='" + img.trim() + "' target='_blank'>" + img.trim() + "</a><br>");
                                            }
                                        } else {
                                            out.println("无");
                                        }
                                    %>
                                </td>
                            </tr>
                            <tr>
                                <th>状态</th>
                                <td><span class="badge <%= statusClass %>"><%= statusText %></span></td>
                            </tr>
                            <tr>
                                <th>维修费用</th>
                                <td><%= repair.get("cost") != null ? "¥" + repair.get("cost") : "未产生" %></td>
                            </tr>
                            <tr>
                                <th>处理反馈</th>
                                <td><%= repair.get("feedback") != null ? repair.get("feedback") : "暂无反馈" %></td>
                            </tr>
                            <tr>
                                <th>完成日期</th>
                                <td><%= completionDateStr.isEmpty() ? "未完成" : completionDateStr %></td>
                            </tr>
                        </table>
                    </div>
                    <div class="col-md-6">
                        <table class="table table-bordered">
                            <tr>
                                <th style="width: 30%;">房屋信息</th>
                                <td>
                                    <%= repair.get("building_no") != null ? repair.get("building_no") : "" %>
                                    <%= repair.get("unit_no") != null ? repair.get("unit_no") : "" %>
                                    <%= repair.get("room_no") != null ? repair.get("room_no") : "" %>
                                </td>
                            </tr>
                            <tr>
                                <th>报修人</th>
                                <td><%= repair.get("report_name") != null ? repair.get("report_name") : "未知" %></td>
                            </tr>
                            <tr>
                                <th>联系电话</th>
                                <td><%= repair.get("report_phone") != null ? repair.get("report_phone") : "未知" %></td>
                            </tr>
                            <tr>
                                <th>优先级</th>
                                <td>
                                    <%
                                        String priority = (String) repair.get("priority");
                                        String priorityClass = "";
                                        String priorityText = "";
                                        if ("urgent".equals(priority)) {
                                            priorityClass = "bg-danger";
                                            priorityText = "紧急";
                                        } else if ("normal".equals(priority)) {
                                            priorityClass = "bg-info";
                                            priorityText = "普通";
                                        } else if ("low".equals(priority)) {
                                            priorityClass = "bg-secondary";
                                            priorityText = "低";
                                        } else {
                                            priorityClass = "bg-light";
                                            priorityText = priority;
                                        }
                                    %>
                                    <span class="badge <%= priorityClass %>"><%= priorityText %></span>
                                </td>
                            </tr>
                            <tr>
                                <th>问题描述</th>
                                <td><%= repair.get("description") != null ? repair.get("description") : "无描述" %></td>
                            </tr>
                            <tr>
                                <th>申请时间</th>
                                <td><%= createTimeStr %></td>
                            </tr>
                        </table>
                    </div>
                </div>

                <!-- 操作按钮（如果状态不是已完成，可进行处理） -->
                <% if (!"completed".equals(status)) { %>
                <div class="mt-3">
                    <a href="manager_repair_assign.jsp?repairId=<%= repair.get("id") %>" class="btn btn-primary">
                        <i class='bx bx-wrench'></i> 处理报修
                    </a>
                </div>
                <% } %>
            </div>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp" %>