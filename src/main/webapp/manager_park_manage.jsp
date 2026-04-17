<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");
%>
<%@ include file="public_manager_header_new.jsp" %>

<%
    // 显示操作结果消息
    String msg = (String) session.getAttribute("operationMsg");
    if (msg != null) {
        session.removeAttribute("operationMsg");
        out.println("<script>alert('" + msg + "');</script>");
    }

    // 处理添加/编辑/删除请求
    String action = request.getParameter("action");
    if ("add".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        String area = request.getParameter("parking_area");
        String number = request.getParameter("space_number");
        String statusStr = request.getParameter("status");
        String remarks = request.getParameter("remarks");
        int status = (statusStr != null) ? Integer.parseInt(statusStr) : 1;

        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO parking_space (parking_area, space_number, status, remarks) VALUES (?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, area);
            ps.setString(2, number);
            ps.setInt(3, status);
            ps.setString(4, remarks);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                session.setAttribute("operationMsg", "车位添加成功！");
            } else {
                session.setAttribute("operationMsg", "添加失败，请重试。");
            }
        } catch (SQLException e) {
            if (e.getMessage().contains("Duplicate entry")) {
                session.setAttribute("operationMsg", "该区域车位编号已存在！");
            } else {
                e.printStackTrace();
                session.setAttribute("operationMsg", "系统错误，请稍后再试。");
            }
        } finally {
            DBUtil.close(null, ps, conn);
        }
        response.sendRedirect("manager_park_manage.jsp");
        return;
    } else if ("edit".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        String idStr = request.getParameter("id");
        String area = request.getParameter("parking_area");
        String number = request.getParameter("space_number");
        String statusStr = request.getParameter("status");
        String remarks = request.getParameter("remarks");
        int status = (statusStr != null) ? Integer.parseInt(statusStr) : 1;

        if (idStr != null) {
            int id = Integer.parseInt(idStr);
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                conn = DBUtil.getConnection();
                String sql = "UPDATE parking_space SET parking_area=?, space_number=?, status=?, remarks=? WHERE id=?";
                ps = conn.prepareStatement(sql);
                ps.setString(1, area);
                ps.setString(2, number);
                ps.setInt(3, status);
                ps.setString(4, remarks);
                ps.setInt(5, id);
                int rows = ps.executeUpdate();
                if (rows > 0) {
                    session.setAttribute("operationMsg", "车位修改成功！");
                } else {
                    session.setAttribute("operationMsg", "修改失败，请重试。");
                }
            } catch (SQLException e) {
                if (e.getMessage().contains("Duplicate entry")) {
                    session.setAttribute("operationMsg", "该区域车位编号已存在！");
                } else {
                    e.printStackTrace();
                    session.setAttribute("operationMsg", "系统错误，请稍后再试。");
                }
            } finally {
                DBUtil.close(null, ps, conn);
            }
        }
        response.sendRedirect("manager_park_manage.jsp");
        return;
    } else if ("delete".equals(action) && "GET".equalsIgnoreCase(request.getMethod())) {
        String idStr = request.getParameter("id");
        if (idStr != null) {
            int id = Integer.parseInt(idStr);
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                conn = DBUtil.getConnection();
                // 检查该车位是否有未完成的停车费记录
                ps = conn.prepareStatement(
                        "SELECT COUNT(*) FROM parking_fee WHERE (parking_area, parking_space_number) = " +
                                "(SELECT parking_area, space_number FROM parking_space WHERE id=?) AND status=0"
                );
                ps.setInt(1, id);
                ResultSet rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    session.setAttribute("operationMsg", "该车位有未缴费记录，无法删除！");
                } else {
                    rs.close();
                    ps.close();
                    ps = conn.prepareStatement("DELETE FROM parking_space WHERE id=?");
                    ps.setInt(1, id);
                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        session.setAttribute("operationMsg", "车位删除成功！");
                    } else {
                        session.setAttribute("operationMsg", "删除失败，请重试。");
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("operationMsg", "系统错误，请稍后再试。");
            } finally {
                DBUtil.close(null, ps, conn);
            }
        }
        response.sendRedirect("manager_park_manage.jsp");
        return;
    } else if ("toggleStatus".equals(action) && "GET".equalsIgnoreCase(request.getMethod())) {
        String idStr = request.getParameter("id");
        if (idStr != null) {
            int id = Integer.parseInt(idStr);
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                conn = DBUtil.getConnection();
                ps = conn.prepareStatement("SELECT status FROM parking_space WHERE id=?");
                ps.setInt(1, id);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    int currentStatus = rs.getInt("status");
                    int newStatus;
                    if (currentStatus == 0) newStatus = 1;
                    else if (currentStatus == 1) newStatus = 0;
                    else newStatus = 2;
                    rs.close();
                    ps.close();
                    ps = conn.prepareStatement("UPDATE parking_space SET status=? WHERE id=?");
                    ps.setInt(1, newStatus);
                    ps.setInt(2, id);
                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        session.setAttribute("operationMsg", "状态更新成功！");
                    } else {
                        session.setAttribute("operationMsg", "状态更新失败！");
                    }
                } else {
                    session.setAttribute("operationMsg", "车位不存在！");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("operationMsg", "系统错误，请稍后再试。");
            } finally {
                DBUtil.close(null, ps, conn);
            }
        }
        response.sendRedirect("manager_park_manage.jsp");
        return;
    }

    // 分页查询车位列表
    int pageSize = 10;
    int currentPage = 1;
    String pageStr = request.getParameter("page");
    if (pageStr != null && !pageStr.isEmpty()) {
        try { currentPage = Integer.parseInt(pageStr); } catch (Exception e) { currentPage = 1; }
    }
    int offset = (currentPage - 1) * pageSize;

    String areaFilter = request.getParameter("area");
    String statusFilter = request.getParameter("status");

    StringBuilder countSql = new StringBuilder("SELECT COUNT(*) FROM parking_space WHERE 1=1 ");
    StringBuilder dataSql = new StringBuilder("SELECT id, parking_area, space_number, status, remarks, created_at FROM parking_space WHERE 1=1 ");
    List<String> params = new ArrayList<>();

    if (areaFilter != null && !areaFilter.isEmpty()) {
        countSql.append(" AND parking_area = ?");
        dataSql.append(" AND parking_area = ?");
        params.add(areaFilter);
    }
    if (statusFilter != null && !statusFilter.isEmpty()) {
        countSql.append(" AND status = ?");
        dataSql.append(" AND status = ?");
        params.add(statusFilter);
    }

    dataSql.append(" ORDER BY parking_area, space_number LIMIT ? OFFSET ?");

    int totalRecords = 0;
    List<Map<String, Object>> spaceList = new ArrayList<>();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = DBUtil.getConnection();

        // 查询总数
        ps = conn.prepareStatement(countSql.toString());
        for (int i = 0; i < params.size(); i++) {
            ps.setString(i + 1, params.get(i));
        }
        rs = ps.executeQuery();
        if (rs.next()) totalRecords = rs.getInt(1);
        DBUtil.close(rs, ps, null);

        // 查询当前页数据
        ps = conn.prepareStatement(dataSql.toString());
        for (int i = 0; i < params.size(); i++) {
            ps.setString(i + 1, params.get(i));
        }
        ps.setInt(params.size() + 1, pageSize);
        ps.setInt(params.size() + 2, offset);
        rs = ps.executeQuery();
        while (rs.next()) {
            Map<String, Object> row = new HashMap<>();
            row.put("id", rs.getInt("id"));
            row.put("parking_area", rs.getString("parking_area"));
            row.put("space_number", rs.getString("space_number"));
            row.put("status", rs.getInt("status"));
            row.put("remarks", rs.getString("remarks"));
            row.put("created_at", rs.getTimestamp("created_at"));
            spaceList.add(row);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, ps, conn);
    }

    request.setAttribute("spaceList", spaceList);
    request.setAttribute("totalRecords", totalRecords);
    request.setAttribute("currentPage", currentPage);
    request.setAttribute("pageSize", pageSize);
    request.setAttribute("areaFilter", areaFilter);
    request.setAttribute("statusFilter", statusFilter);
%>

<div class="container-fluid">
    <div class="row">
        <div class="col-12">
            <div class="page-title-box d-flex align-items-center justify-content-between">
                <h4 class="mb-0">车位管理</h4>
                <div class="page-title-right">
                    <ol class="breadcrumb m-0">
                        <li class="breadcrumb-item"><a href="manager_home.jsp">工作台</a></li>
                        <li class="breadcrumb-item active">车位管理</li>
                    </ol>
                </div>
            </div>
        </div>
    </div>

    <!-- 搜索和操作栏 -->
    <div class="card">
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <form method="get" action="manager_park_manage.jsp" id="filterForm">
                        <label class="form-label">停车区域</label>
                        <select name="area" class="form-select" onchange="this.form.submit()">
                            <option value="">全部区域</option>
                            <%
                                Connection conn2 = null;
                                PreparedStatement ps2 = null;
                                ResultSet rs2 = null;
                                try {
                                    conn2 = DBUtil.getConnection();
                                    ps2 = conn2.prepareStatement("SELECT DISTINCT parking_area FROM parking_space ORDER BY parking_area");
                                    rs2 = ps2.executeQuery();
                                    String selectedArea = request.getParameter("area");
                                    while (rs2.next()) {
                                        String area = rs2.getString("parking_area");
                                        out.print("<option value=\"" + area + "\" " + (area.equals(selectedArea) ? "selected" : "") + ">" + area + "</option>");
                                    }
                                } catch (Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    DBUtil.close(rs2, ps2, conn2);
                                }
                            %>
                        </select>
                    </form>
                </div>
                <div class="col-md-3">
                    <form method="get" action="manager_park_manage.jsp" id="statusForm">
                        <label class="form-label">状态</label>
                        <select name="status" class="form-select" onchange="this.form.submit()">
                            <option value="">全部状态</option>
                            <option value="1" <%= "1".equals(request.getParameter("status")) ? "selected" : "" %>>空闲</option>
                            <option value="0" <%= "0".equals(request.getParameter("status")) ? "selected" : "" %>>占用</option>
                            <option value="2" <%= "2".equals(request.getParameter("status")) ? "selected" : "" %>>维修</option>
                        </select>
                    </form>
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addSpaceModal">
                        <i class='bx bx-plus'></i> 新增车位
                    </button>
                    <a href="manager_park_manage.jsp" class="btn btn-secondary ms-2">重置</a>
                </div>
            </div>
        </div>
    </div>

    <!-- 车位列表 -->
    <div class="card">
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-striped table-bordered align-middle">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>区域</th>
                        <th>车位编号</th>
                        <th>状态</th>
                        <th>备注</th>
                        <th>创建时间</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="space" items="${spaceList}">
                        <tr>
                            <td>${space.id}</td>
                            <td>${space.parking_area}</td>
                            <td>${space.space_number}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${space.status == 1}">
                                        <span class="badge bg-success">空闲</span>
                                    </c:when>
                                    <c:when test="${space.status == 0}">
                                        <span class="badge bg-warning">占用</span>
                                    </c:when>
                                    <c:when test="${space.status == 2}">
                                        <span class="badge bg-secondary">维修</span>
                                    </c:when>
                                </c:choose>
                            </td>
                            <td>${space.remarks}</td>
                            <td><fmt:formatDate value="${space.created_at}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <button type="button" class="btn btn-sm btn-info" onclick="editSpace(${space.id}, '${space.parking_area}', '${space.space_number}', ${space.status}, '${space.remarks}')">编辑</button>
                                <a href="javascript:void(0)" onclick="confirmDelete(${space.id})" class="btn btn-sm btn-danger">删除</a>
                                <a href="manager_park_manage.jsp?action=toggleStatus&id=${space.id}" class="btn btn-sm btn-warning" onclick="return confirm('确定切换状态？')">切换状态</a>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty spaceList}">
                        <tr><td colspan="7" class="text-center">暂无数据</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>

            <!-- 分页 -->
            <div class="d-flex justify-content-between align-items-center mt-3">
                <div>共 ${totalRecords} 条</div>
                <nav>
                    <ul class="pagination pagination-sm">
                        <%
                            int totalPages = (totalRecords + pageSize - 1) / pageSize;
                            for (int p = 1; p <= totalPages; p++) {
                                String link = "?page=" + p;
                                if (areaFilter != null && !areaFilter.isEmpty()) link += "&area=" + areaFilter;
                                if (statusFilter != null && !statusFilter.isEmpty()) link += "&status=" + statusFilter;
                                out.print("<li class='page-item " + (p == currentPage ? "active" : "") + "'>");
                                out.print("<a class='page-link' href='" + link + "'>" + p + "</a>");
                                out.print("</li>");
                            }
                        %>
                    </ul>
                </nav>
            </div>
        </div>
    </div>
</div>

<!-- 添加车位模态框 -->
<div class="modal fade" id="addSpaceModal" tabindex="-1" aria-labelledby="addSpaceModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="manager_park_manage.jsp" accept-charset="UTF-8">
                <input type="hidden" name="action" value="add">
                <div class="modal-header">
                    <h5 class="modal-title" id="addSpaceModalLabel">新增车位</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">停车区域</label>
                        <input type="text" name="parking_area" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">车位编号</label>
                        <input type="text" name="space_number" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">状态</label>
                        <select name="status" class="form-select">
                            <option value="1">空闲</option>
                            <option value="0">占用</option>
                            <option value="2">维修</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">备注</label>
                        <textarea name="remarks" class="form-control" rows="2"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn btn-primary">保存</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- 编辑车位模态框 -->
<div class="modal fade" id="editSpaceModal" tabindex="-1" aria-labelledby="editSpaceModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="manager_park_manage.jsp" accept-charset="UTF-8">
                <input type="hidden" name="action" value="edit">
                <input type="hidden" name="id" id="edit_id">
                <div class="modal-header">
                    <h5 class="modal-title" id="editSpaceModalLabel">编辑车位</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">停车区域</label>
                        <input type="text" name="parking_area" id="edit_area" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">车位编号</label>
                        <input type="text" name="space_number" id="edit_number" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">状态</label>
                        <select name="status" id="edit_status" class="form-select">
                            <option value="1">空闲</option>
                            <option value="0">占用</option>
                            <option value="2">维修</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">备注</label>
                        <textarea name="remarks" id="edit_remarks" class="form-control" rows="2"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn btn-primary">保存</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function editSpace(id, area, number, status, remarks) {
        document.getElementById('edit_id').value = id;
        document.getElementById('edit_area').value = area;
        document.getElementById('edit_number').value = number;
        document.getElementById('edit_status').value = status;
        document.getElementById('edit_remarks').value = remarks;
        new bootstrap.Modal(document.getElementById('editSpaceModal')).show();
    }

    function confirmDelete(id) {
        if (confirm('确定要删除该车位吗？如果该车位有关联的未缴费记录，则无法删除。')) {
            window.location.href = 'manager_park_manage.jsp?action=delete&id=' + id;
        }
    }
</script>

<%@ include file="public_manager_footer.jsp" %>