<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal, java.text.SimpleDateFormat" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="public_manager_header_new.jsp" %>

<%
    // 显示操作结果消息
    String msg = (String) session.getAttribute("operationMsg");
    String msgType = (String) session.getAttribute("operationMsgType");
    if (msg != null && msgType != null) {
        session.removeAttribute("operationMsg");
        session.removeAttribute("operationMsgType");
        out.println("<script>alert('" + msg + "');</script>");
    }

    // 处理添加维修费请求
    String action = request.getParameter("action");
    if ("addMaintenanceBill".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        String repairIdStr = request.getParameter("repair_id");
        String houseIdStr = request.getParameter("house_id");
        String amountStr = request.getParameter("amount");
        String billMonth = request.getParameter("bill_month");

        if (repairIdStr != null && houseIdStr != null && amountStr != null && billMonth != null) {
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                int repairId = Integer.parseInt(repairIdStr);
                int houseId = Integer.parseInt(houseIdStr);
                BigDecimal amount = new BigDecimal(amountStr);

                conn = DBUtil.getConnection();
                String sql = "INSERT INTO maintenance_bill (repair_id, house_id, amount, bill_month, status) VALUES (?, ?, ?, ?, 'unpaid')";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, repairId);
                ps.setInt(2, houseId);
                ps.setBigDecimal(3, amount);
                ps.setString(4, billMonth);
                int rows = ps.executeUpdate();
                if (rows > 0) {
                    session.setAttribute("operationMsg", "维修费账单添加成功！");
                    session.setAttribute("operationMsgType", "success");
                } else {
                    session.setAttribute("operationMsg", "添加失败，请重试。");
                    session.setAttribute("operationMsgType", "error");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("operationMsg", "系统错误，请稍后再试。");
                session.setAttribute("operationMsgType", "error");
            } finally {
                DBUtil.close(null, ps, conn);
            }
        } else {
            session.setAttribute("operationMsg", "参数不完整！");
            session.setAttribute("operationMsgType", "error");
        }
        response.sendRedirect("manager_fee_maintenance.jsp" + (request.getQueryString() != null ? "?" + request.getQueryString() : ""));
        return;
    }

    // 获取请求参数
    String pageStr = request.getParameter("page");
    String buildingNo = request.getParameter("buildingNo");
    String unitNo = request.getParameter("unitNo");
    String roomNo = request.getParameter("roomNo");
    String statusFilter = request.getParameter("status"); // repairs.status
    String feeStatusFilter = request.getParameter("feeStatus"); // 维修费缴费状态

    int pageSize = 10;
    int currentPage = 1;
    if (pageStr != null && !pageStr.isEmpty()) {
        try { currentPage = Integer.parseInt(pageStr); } catch (Exception e) { currentPage = 1; }
    }
    int offset = (currentPage - 1) * pageSize;

    // 构建查询语句：关联 repairs, houses, owner, users, 并左连接 maintenance_bill 获取费用信息
    StringBuilder countSql = new StringBuilder(
            "SELECT COUNT(DISTINCT r.id) FROM repairs r " +
                    "LEFT JOIN houses h ON r.house_id = h.id " +
                    "LEFT JOIN owner o ON h.owner_id = o.id " +
                    "LEFT JOIN users u ON o.user_id = u.id " +
                    "WHERE 1=1 "
    );

    StringBuilder dataSql = new StringBuilder(
            "SELECT r.id, r.repair_no, r.title, r.description, r.status AS repair_status, r.priority, " +
                    "r.completion_date, r.cost AS repair_cost, r.feedback, r.rating, " +
                    "h.building_no, h.unit_no, h.room_no, h.address, " +
                    "u.username AS owner_name, " +
                    "mb.id AS bill_id, mb.amount AS bill_amount, mb.bill_month, mb.status AS fee_status " +
                    "FROM repairs r " +
                    "LEFT JOIN houses h ON r.house_id = h.id " +
                    "LEFT JOIN owner o ON h.owner_id = o.id " +
                    "LEFT JOIN users u ON o.user_id = u.id " +
                    "LEFT JOIN maintenance_bill mb ON r.id = mb.repair_id " +
                    "WHERE 1=1 "
    );

    List<String> params = new ArrayList<>();

    if (buildingNo != null && !buildingNo.isEmpty()) {
        countSql.append(" AND h.building_no = ?");
        dataSql.append(" AND h.building_no = ?");
        params.add(buildingNo);
    }
    if (unitNo != null && !unitNo.isEmpty()) {
        countSql.append(" AND h.unit_no = ?");
        dataSql.append(" AND h.unit_no = ?");
        params.add(unitNo);
    }
    if (roomNo != null && !roomNo.isEmpty()) {
        countSql.append(" AND h.room_no LIKE ?");
        dataSql.append(" AND h.room_no LIKE ?");
        params.add("%" + roomNo + "%");
    }
    if (statusFilter != null && !statusFilter.isEmpty()) {
        countSql.append(" AND r.status = ?");
        dataSql.append(" AND r.status = ?");
        params.add(statusFilter);
    }
    if (feeStatusFilter != null && !feeStatusFilter.isEmpty()) {
        if ("unpaid".equals(feeStatusFilter)) {
            dataSql.append(" AND mb.id IS NOT NULL AND mb.status = 'unpaid'");
            countSql.append(" AND EXISTS (SELECT 1 FROM maintenance_bill mb2 WHERE mb2.repair_id = r.id AND mb2.status = 'unpaid')");
        } else if ("paid".equals(feeStatusFilter)) {
            dataSql.append(" AND mb.id IS NOT NULL AND mb.status = 'paid'");
            countSql.append(" AND EXISTS (SELECT 1 FROM maintenance_bill mb2 WHERE mb2.repair_id = r.id AND mb2.status = 'paid')");
        } else if ("none".equals(feeStatusFilter)) {
            dataSql.append(" AND mb.id IS NULL");
            countSql.append(" AND NOT EXISTS (SELECT 1 FROM maintenance_bill mb2 WHERE mb2.repair_id = r.id)");
        }
    }

    dataSql.append(" ORDER BY r.create_time DESC LIMIT ? OFFSET ?");

    int totalRecords = 0;
    List<Map<String, Object>> repairList = new ArrayList<>();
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
            row.put("repair_no", rs.getString("repair_no"));
            row.put("title", rs.getString("title"));
            row.put("description", rs.getString("description"));
            row.put("repair_status", rs.getString("repair_status"));
            row.put("priority", rs.getString("priority"));
            row.put("completion_date", rs.getDate("completion_date"));
            row.put("repair_cost", rs.getBigDecimal("repair_cost"));
            row.put("feedback", rs.getString("feedback"));
            row.put("rating", rs.getInt("rating"));
            row.put("building_no", rs.getString("building_no"));
            row.put("unit_no", rs.getString("unit_no"));
            row.put("room_no", rs.getString("room_no"));
            row.put("address", rs.getString("address"));
            row.put("owner_name", rs.getString("owner_name"));
            row.put("bill_id", rs.getObject("bill_id")); // 可能为null
            row.put("bill_amount", rs.getBigDecimal("bill_amount"));
            row.put("bill_month", rs.getString("bill_month"));
            row.put("fee_status", rs.getString("fee_status"));
            repairList.add(row);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, ps, conn);
    }

    request.setAttribute("repairList", repairList);
    request.setAttribute("totalRecords", totalRecords);
    request.setAttribute("currentPage", currentPage);
    request.setAttribute("pageSize", pageSize);

    // 用于统计卡片的汇总数据
    BigDecimal totalMaintenanceFee = BigDecimal.ZERO;
    int pendingCount = 0; // 待处理报修
    int completedCount = 0; // 已完成报修
    int unpaidCount = 0; // 未缴费维修费
    try {
        conn = DBUtil.getConnection();
        ps = conn.prepareStatement("SELECT COALESCE(SUM(amount),0) FROM maintenance_bill WHERE status='paid'");
        rs = ps.executeQuery();
        if (rs.next()) totalMaintenanceFee = rs.getBigDecimal(1);
        DBUtil.close(rs, ps, null);

        ps = conn.prepareStatement("SELECT COUNT(*) FROM repairs WHERE status='pending'");
        rs = ps.executeQuery();
        if (rs.next()) pendingCount = rs.getInt(1);
        DBUtil.close(rs, ps, null);

        ps = conn.prepareStatement("SELECT COUNT(*) FROM repairs WHERE status='completed'");
        rs = ps.executeQuery();
        if (rs.next()) completedCount = rs.getInt(1);
        DBUtil.close(rs, ps, null);

        ps = conn.prepareStatement("SELECT COUNT(*) FROM maintenance_bill WHERE status='unpaid'");
        rs = ps.executeQuery();
        if (rs.next()) unpaidCount = rs.getInt(1);
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, ps, conn);
    }
    request.setAttribute("totalMaintenanceFee", totalMaintenanceFee);
    request.setAttribute("pendingCount", pendingCount);
    request.setAttribute("completedCount", completedCount);
    request.setAttribute("unpaidCount", unpaidCount);
%>

<div class="container-fluid">
    <div class="row">
        <div class="col-12">
            <div class="page-title-box d-flex align-items-center justify-content-between">
                <h4 class="mb-0">维修费管理</h4>
                <div class="page-title-right">
                    <ol class="breadcrumb m-0">
                        <li class="breadcrumb-item"><a href="manager_home.jsp">工作台</a></li>
                        <li class="breadcrumb-item active">维修费管理</li>
                    </ol>
                </div>
            </div>
        </div>
    </div>

    <!-- 统计卡片 -->
    <div class="row">
        <div class="col-md-3">
            <div class="card radius-10 bg-gradient-kyoto text-white">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div>
                            <p class="mb-0 text-white">已收维修费 (元)</p>
                            <h4 class="mb-0 text-white">¥ ${totalMaintenanceFee}</h4>
                        </div>
                        <div class="ms-auto"><i class='bx bx-wrench font-30'></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card radius-10 bg-gradient-moonlit text-white">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div>
                            <p class="mb-0 text-white">待处理报修</p>
                            <h4 class="mb-0 text-white">${pendingCount}</h4>
                        </div>
                        <div class="ms-auto"><i class='bx bx-time font-30'></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card radius-10 bg-gradient-cosmic text-white">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div>
                            <p class="mb-0 text-white">已完成报修</p>
                            <h4 class="mb-0 text-white">${completedCount}</h4>
                        </div>
                        <div class="ms-auto"><i class='bx bx-check-circle font-30'></i></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card radius-10 bg-gradient-burning text-white">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div>
                            <p class="mb-0 text-white">未缴费维修费</p>
                            <h4 class="mb-0 text-white">${unpaidCount}</h4>
                        </div>
                        <div class="ms-auto"><i class='bx bx-error-circle font-30'></i></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 搜索栏 -->
    <div class="card radius-10 mt-3">
        <div class="card-body">
            <form method="get" action="manager_fee_maintenance.jsp" class="row g-3 align-items-end">
                <div class="col-md-2">
                    <label class="form-label">楼栋号</label>
                    <select name="buildingNo" class="form-select">
                        <option value="">全部</option>
                        <%
                            Connection conn2 = null;
                            PreparedStatement ps2 = null;
                            ResultSet rs2 = null;
                            try {
                                conn2 = DBUtil.getConnection();
                                ps2 = conn2.prepareStatement("SELECT DISTINCT building_no FROM houses ORDER BY building_no");
                                rs2 = ps2.executeQuery();
                                String selectedBld = request.getParameter("buildingNo");
                                while (rs2.next()) {
                                    String bno = rs2.getString("building_no");
                                    out.print("<option value=\"" + bno + "\" " + (bno.equals(selectedBld) ? "selected" : "") + ">" + bno + "</option>");
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                DBUtil.close(rs2, ps2, conn2);
                            }
                        %>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label">单元号</label>
                    <select name="unitNo" class="form-select">
                        <option value="">全部</option>
                        <%
                            try {
                                conn2 = DBUtil.getConnection();
                                ps2 = conn2.prepareStatement("SELECT DISTINCT unit_no FROM houses WHERE unit_no IS NOT NULL AND unit_no!='' ORDER BY unit_no");
                                rs2 = ps2.executeQuery();
                                String selectedUnit = request.getParameter("unitNo");
                                while (rs2.next()) {
                                    String uno = rs2.getString("unit_no");
                                    out.print("<option value=\"" + uno + "\" " + (uno.equals(selectedUnit) ? "selected" : "") + ">" + uno + "</option>");
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                DBUtil.close(rs2, ps2, conn2);
                            }
                        %>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label">房间号</label>
                    <input type="text" name="roomNo" class="form-control" placeholder="请输入房间号" value="<%= request.getParameter("roomNo")!=null?request.getParameter("roomNo"):"" %>">
                </div>
                <div class="col-md-2">
                    <label class="form-label">报修状态</label>
                    <select name="status" class="form-select">
                        <option value="">全部</option>
                        <option value="pending" <%= "pending".equals(request.getParameter("status")) ? "selected" : "" %>>待处理</option>
                        <option value="processing" <%= "processing".equals(request.getParameter("status")) ? "selected" : "" %>>处理中</option>
                        <option value="completed" <%= "completed".equals(request.getParameter("status")) ? "selected" : "" %>>已完成</option>
                    </select>
                </div>
                <div class="col-md-2">
                    <label class="form-label">缴费状态</label>
                    <select name="feeStatus" class="form-select">
                        <option value="">全部</option>
                        <option value="none" <%= "none".equals(request.getParameter("feeStatus")) ? "selected" : "" %>>未生成账单</option>
                        <option value="unpaid" <%= "unpaid".equals(request.getParameter("feeStatus")) ? "selected" : "" %>>未缴费</option>
                        <option value="paid" <%= "paid".equals(request.getParameter("feeStatus")) ? "selected" : "" %>>已缴费</option>
                    </select>
                </div>
                <div class="col-md-2">
                    <button type="submit" class="btn btn-primary"><i class='bx bx-search'></i> 搜索</button>
                    <a href="manager_fee_maintenance.jsp" class="btn btn-secondary"><i class='bx bx-refresh'></i> 重置</a>
                </div>
            </form>
        </div>
    </div>

    <!-- 维修费列表 -->
    <div class="card radius-10">
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-striped table-bordered align-middle">
                    <thead>
                    <tr>
                        <th>报修单号</th>
                        <th>业主</th>
                        <th>房屋地址</th>
                        <th>报修标题</th>
                        <th>报修状态</th>
                        <th>维修费用(元)</th>
                        <th>缴费状态</th>
                        <th>账单月份</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="item" items="${repairList}">
                        <tr>
                            <td>${item.repair_no}</td>
                            <td>${item.owner_name}</td>
                            <td>${item.address}</td>
                            <td>${item.title}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${item.repair_status == 'pending'}"><span class="badge bg-warning">待处理</span></c:when>
                                    <c:when test="${item.repair_status == 'processing'}"><span class="badge bg-info">处理中</span></c:when>
                                    <c:when test="${item.repair_status == 'completed'}"><span class="badge bg-success">已完成</span></c:when>
                                    <c:otherwise><span class="badge bg-secondary">${item.repair_status}</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:if test="${not empty item.bill_amount}">
                                    ¥ ${item.bill_amount}
                                </c:if>
                                <c:if test="${empty item.bill_amount}">
                                    --
                                </c:if>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${item.fee_status == 'paid'}"><span class="badge bg-success">已缴</span></c:when>
                                    <c:when test="${item.fee_status == 'unpaid'}"><span class="badge bg-warning">未缴</span></c:when>
                                    <c:otherwise><span class="badge bg-secondary">未生成</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>${item.bill_month}</td>
                            <td>
                                <c:if test="${item.repair_status == 'completed' && empty item.bill_id}">
                                    <button type="button" class="btn btn-sm btn-success" data-bs-toggle="modal" data-bs-target="#addMaintenanceModal"
                                            data-repair-id="${item.id}"
                                            data-house-id="${item.house_id}"
                                            data-address="${item.address}">
                                        添加费用
                                    </button>
                                </c:if>
                                <c:if test="${not empty item.bill_id && item.fee_status == 'unpaid'}">
                                    <a href="manager_payment_detail_maintenance.jsp?billId=${item.bill_id}" class="btn btn-sm btn-info">缴费明细</a>
                                </c:if>
                                <c:if test="${not empty item.bill_id && item.fee_status == 'paid'}">
                                    <span class="text-muted">已缴费</span>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty repairList}">
                        <tr><td colspan="9" class="text-center">暂无数据</td></tr>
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
                                if (buildingNo != null && !buildingNo.isEmpty()) link += "&buildingNo=" + buildingNo;
                                if (unitNo != null && !unitNo.isEmpty()) link += "&unitNo=" + unitNo;
                                if (roomNo != null && !roomNo.isEmpty()) link += "&roomNo=" + roomNo;
                                if (statusFilter != null && !statusFilter.isEmpty()) link += "&status=" + statusFilter;
                                if (feeStatusFilter != null && !feeStatusFilter.isEmpty()) link += "&feeStatus=" + feeStatusFilter;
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

<!-- 添加维修费模态框 -->
<div class="modal fade" id="addMaintenanceModal" tabindex="-1" aria-labelledby="addMaintenanceModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="manager_fee_maintenance.jsp">
                <div class="modal-header">
                    <h5 class="modal-title" id="addMaintenanceModalLabel">添加维修费账单</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="action" value="addMaintenanceBill">
                    <input type="hidden" name="repair_id" id="modal_repair_id">
                    <input type="hidden" name="house_id" id="modal_house_id">
                    <div class="mb-3">
                        <label class="form-label">房屋地址</label>
                        <input type="text" class="form-control" id="modal_address" readonly>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">维修费用（元）</label>
                        <input type="number" step="0.01" name="amount" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">账单月份</label>
                        <input type="month" name="bill_month" class="form-control" required value="<%= new SimpleDateFormat("yyyy-MM").format(new java.util.Date()) %>">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn btn-primary">确认添加</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    $(document).ready(function() {
        // 传递数据到添加模态框
        $('#addMaintenanceModal').on('show.bs.modal', function (event) {
            var button = $(event.relatedTarget);
            var repairId = button.data('repair-id');
            var houseId = button.data('house-id');
            var address = button.data('address');
            var modal = $(this);
            modal.find('#modal_repair_id').val(repairId);
            modal.find('#modal_house_id').val(houseId);
            modal.find('#modal_address').val(address);
        });
    });
</script>

<%@ include file="public_manager_footer.jsp" %>