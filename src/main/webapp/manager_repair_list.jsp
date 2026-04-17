<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, com.gzsz.util.DBUtil" %>
<%@ include file="public_manager_header_new.jsp" %>

<div class="row">
    <div class="col-12">
        <div class="card">
            <div class="card-body">
                <div class="d-flex align-items-center mb-3">
                    <h5 class="mb-0">报修列表</h5>
                    <div class="ms-auto">
                        <a href="manager_repair_assign.jsp" class="btn btn-sm btn-primary"><i class='bx bx-plus'></i> 派单</a>
                        <a href="manager_facility_manage.jsp" class="btn btn-sm btn-secondary"><i class='bx bx-cog'></i> 设施管理</a>
                    </div>
                </div>

                <!-- 状态标签页 -->
                <ul class="nav nav-tabs nav-primary" role="tablist">
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= (request.getParameter("status") == null || "all".equals(request.getParameter("status"))) ? "active" : "" %>" href="?status=all" role="tab">全部</a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "pending".equals(request.getParameter("status")) ? "active" : "" %>" href="?status=pending" role="tab">待处理</a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "processing".equals(request.getParameter("status")) ? "active" : "" %>" href="?status=processing" role="tab">处理中</a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "completed".equals(request.getParameter("status")) ? "active" : "" %>" href="?status=completed" role="tab">已完成</a>
                    </li>
                </ul>

                <!-- 搜索表单 -->
                <form method="get" action="manager_repair_list.jsp" class="row g-3 mt-3">
                    <input type="hidden" name="status" value="<%= request.getParameter("status") != null ? request.getParameter("status") : "all" %>">
                    <div class="col-md-3">
                        <label for="buildingNo" class="form-label">楼宇号</label>
                        <input type="text" class="form-control" id="buildingNo" name="buildingNo" value="<%= request.getParameter("buildingNo") != null ? request.getParameter("buildingNo") : "" %>" placeholder="请输入楼宇号">
                    </div>
                    <div class="col-md-3">
                        <label for="unitNo" class="form-label">单元号</label>
                        <input type="text" class="form-control" id="unitNo" name="unitNo" value="<%= request.getParameter("unitNo") != null ? request.getParameter("unitNo") : "" %>" placeholder="请输入单元号">
                    </div>
                    <div class="col-md-3">
                        <label for="roomNo" class="form-label">房间号</label>
                        <input type="text" class="form-control" id="roomNo" name="roomNo" value="<%= request.getParameter("roomNo") != null ? request.getParameter("roomNo") : "" %>" placeholder="请输入房间号">
                    </div>
                    <div class="col-md-3 d-flex align-items-end">
                        <button type="submit" class="btn btn-primary me-2"><i class='bx bx-search'></i> 搜索</button>
                        <a href="manager_repair_list.jsp" class="btn btn-secondary"><i class='bx bx-refresh'></i> 刷新</a>
                    </div>
                </form>

                <!-- 报修数据表格 -->
                <%
                    // username 和 role 已在 header 中定义，直接使用
                    if (username == null) {
                        response.sendRedirect("login.jsp");
                        return;
                    }

                    Map<String, Object> currentUser = DBUtil.getUserInfo(username);
                    if (currentUser == null) {
                        response.sendRedirect("login.jsp");
                        return;
                    }

                    int userId = (Integer) currentUser.get("id");
                    // role 已存在，无需再次获取

                    Connection conn = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;

                    List<Integer> communityIds = new ArrayList<>();

                    try {
                        conn = DBUtil.getConnection();

                        // 获取管理员关联的小区ID（如果是物业管理人员role=0，则查询admin_community；如果是系统管理员role=1，则查询所有小区）
                        if (role == 0) {
                            String sqlCommunity = "SELECT community_id FROM admin_community WHERE admin_id = ?";
                            pstmt = conn.prepareStatement(sqlCommunity);
                            pstmt.setInt(1, userId);
                            rs = pstmt.executeQuery();
                            while (rs.next()) {
                                communityIds.add(rs.getInt("community_id"));
                            }
                            rs.close();
                            pstmt.close();
                        } else {
                            // 系统管理员可以查看所有小区，这里简单查询所有小区ID
                            String sqlAllCommunity = "SELECT id FROM community WHERE status = 1";
                            pstmt = conn.prepareStatement(sqlAllCommunity);
                            rs = pstmt.executeQuery();
                            while (rs.next()) {
                                communityIds.add(rs.getInt("id"));
                            }
                            rs.close();
                            pstmt.close();
                        }

                        // 如果没有关联任何小区，则显示空数据
                        if (communityIds.isEmpty()) {
                            // 显示空表格
                        }

                        // 接收请求参数
                        String statusParam = request.getParameter("status");
                        if (statusParam == null) statusParam = "all";
                        String buildingNo = request.getParameter("buildingNo");
                        String unitNo = request.getParameter("unitNo");
                        String roomNo = request.getParameter("roomNo");
                        int pageNum = 1;
                        int pageSize = 10;
                        String pageStr = request.getParameter("page");
                        if (pageStr != null && !pageStr.isEmpty()) {
                            try {
                                pageNum = Integer.parseInt(pageStr);
                            } catch (NumberFormatException e) {}
                        }
                        int offset = (pageNum - 1) * pageSize;

                        // 构建查询语句
                        StringBuilder countSql = new StringBuilder("SELECT COUNT(*) FROM repairs r ");
                        StringBuilder dataSql = new StringBuilder("SELECT r.id, r.repair_no, r.title, r.description, r.status, r.create_time, ");
                        dataSql.append("h.building_no, h.unit_no, h.room_no, u.phone ");
                        dataSql.append("FROM repairs r ");
                        dataSql.append("JOIN houses h ON r.house_id = h.id ");
                        dataSql.append("JOIN users u ON r.report_by = u.id ");
                        dataSql.append("WHERE h.community_id IN (");

                        for (int i = 0; i < communityIds.size(); i++) {
                            if (i > 0) dataSql.append(",");
                            dataSql.append("?");
                        }
                        dataSql.append(") ");

                        countSql.append("JOIN houses h ON r.house_id = h.id WHERE h.community_id IN (");
                        for (int i = 0; i < communityIds.size(); i++) {
                            if (i > 0) countSql.append(",");
                            countSql.append("?");
                        }
                        countSql.append(") ");

                        // 参数列表
                        List<Object> params = new ArrayList<>();
                        params.addAll(communityIds);

                        if (buildingNo != null && !buildingNo.trim().isEmpty()) {
                            dataSql.append("AND h.building_no LIKE ? ");
                            countSql.append("AND h.building_no LIKE ? ");
                            params.add("%" + buildingNo.trim() + "%");
                        }
                        if (unitNo != null && !unitNo.trim().isEmpty()) {
                            dataSql.append("AND h.unit_no LIKE ? ");
                            countSql.append("AND h.unit_no LIKE ? ");
                            params.add("%" + unitNo.trim() + "%");
                        }
                        if (roomNo != null && !roomNo.trim().isEmpty()) {
                            dataSql.append("AND h.room_no LIKE ? ");
                            countSql.append("AND h.room_no LIKE ? ");
                            params.add("%" + roomNo.trim() + "%");
                        }
                        if (!"all".equals(statusParam)) {
                            if ("pending".equals(statusParam)) {
                                dataSql.append("AND r.status = 'pending' ");
                                countSql.append("AND r.status = 'pending' ");
                            } else if ("processing".equals(statusParam)) {
                                dataSql.append("AND r.status = 'processing' ");
                                countSql.append("AND r.status = 'processing' ");
                            } else if ("completed".equals(statusParam)) {
                                dataSql.append("AND r.status = 'completed' ");
                                countSql.append("AND r.status = 'completed' ");
                            }
                        }

                        // 分页
                        dataSql.append("ORDER BY r.create_time DESC LIMIT ? OFFSET ?");

                        // 查询总记录数
                        int totalCount = 0;
                        pstmt = conn.prepareStatement(countSql.toString());
                        for (int i = 0; i < params.size(); i++) {
                            pstmt.setObject(i + 1, params.get(i));
                        }
                        rs = pstmt.executeQuery();
                        if (rs.next()) {
                            totalCount = rs.getInt(1);
                        }
                        rs.close();
                        pstmt.close();

                        int totalPages = (int) Math.ceil((double) totalCount / pageSize);

                        // 查询当前页数据
                        List<Map<String, Object>> repairList = new ArrayList<>();
                        pstmt = conn.prepareStatement(dataSql.toString());
                        for (int i = 0; i < params.size(); i++) {
                            pstmt.setObject(i + 1, params.get(i));
                        }
                        pstmt.setInt(params.size() + 1, pageSize);
                        pstmt.setInt(params.size() + 2, offset);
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

                        // 将数据存入请求属性，以便在JSP中显示
                        request.setAttribute("repairList", repairList);
                        request.setAttribute("totalPages", totalPages);
                        request.setAttribute("currentPage", pageNum);
                        request.setAttribute("totalCount", totalCount);
                        request.setAttribute("statusParam", statusParam);
                        request.setAttribute("buildingNo", buildingNo);
                        request.setAttribute("unitNo", unitNo);
                        request.setAttribute("roomNo", roomNo);

                    } catch (SQLException e) {
                        e.printStackTrace();
                        out.println("<div class='alert alert-danger'>数据库查询失败：" + e.getMessage() + "</div>");
                    } finally {
                        DBUtil.close(rs, pstmt, conn);
                    }
                %>

                <div class="table-responsive mt-3">
                    <table class="table table-striped table-bordered">
                        <thead>
                        <tr>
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
                        <%
                            List<Map<String, Object>> list = (List<Map<String, Object>>) request.getAttribute("repairList");
                            if (list != null && !list.isEmpty()) {
                                for (Map<String, Object> item : list) {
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
                            <td><%= item.get("phone") %></td>
                            <td><%= item.get("title") %></td>
                            <td><%= item.get("description") %></td>
                            <td><%= item.get("create_time") %></td>
                            <td><span class="badge <%= statusClass %>"><%= statusText %></span></td>
                            <td>
                                <a href="manager_repair_detail.jsp?id=<%= item.get("id") %>" class="btn btn-sm btn-info">查看</a>
                                <% if (!"completed".equals(status)) { %>
                                <a href="manager_repair_assign.jsp?repairId=<%= item.get("id") %>" class="btn btn-sm btn-primary">处理</a>
                                <% } %>
                            </td>
                        </tr>
                        <%
                            }
                        } else {
                        %>
                        <tr>
                            <td colspan="10" class="text-center">暂无报修记录</td>
                        </tr>
                        <%
                            }
                        %>
                        </tbody>
                    </table>
                </div>

                <!-- 分页导航 -->
                <%
                    Integer totalPages = (Integer) request.getAttribute("totalPages");
                    Integer currentPage = (Integer) request.getAttribute("currentPage");
                    Integer totalCount = (Integer) request.getAttribute("totalCount");
                    String statusParam = (String) request.getAttribute("statusParam");
                    String buildingNoParam = (String) request.getAttribute("buildingNo");
                    String unitNoParam = (String) request.getAttribute("unitNo");
                    String roomNoParam = (String) request.getAttribute("roomNo");

                    if (totalPages != null && totalPages > 1) {
                %>
                <nav aria-label="Page navigation" class="mt-3">
                    <ul class="pagination justify-content-center">
                        <li class="page-item <%= currentPage == 1 ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage-1 %>&status=<%= statusParam %>&buildingNo=<%= buildingNoParam != null ? buildingNoParam : "" %>&unitNo=<%= unitNoParam != null ? unitNoParam : "" %>&roomNo=<%= roomNoParam != null ? roomNoParam : "" %>">上一页</a>
                        </li>
                        <% for (int i = 1; i <= totalPages; i++) { %>
                        <li class="page-item <%= i == currentPage ? "active" : "" %>">
                            <a class="page-link" href="?page=<%= i %>&status=<%= statusParam %>&buildingNo=<%= buildingNoParam != null ? buildingNoParam : "" %>&unitNo=<%= unitNoParam != null ? unitNoParam : "" %>&roomNo=<%= roomNoParam != null ? roomNoParam : "" %>"><%= i %></a>
                        </li>
                        <% } %>
                        <li class="page-item <%= currentPage == totalPages ? "disabled" : "" %>">
                            <a class="page-link" href="?page=<%= currentPage+1 %>&status=<%= statusParam %>&buildingNo=<%= buildingNoParam != null ? buildingNoParam : "" %>&unitNo=<%= unitNoParam != null ? unitNoParam : "" %>&roomNo=<%= roomNoParam != null ? roomNoParam : "" %>">下一页</a>
                        </li>
                    </ul>
                </nav>
                <div class="text-center text-muted">共 <%= totalCount %> 条记录</div>
                <%
                    }
                %>
            </div>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp" %>