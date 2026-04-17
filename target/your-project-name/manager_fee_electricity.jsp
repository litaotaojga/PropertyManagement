<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@include file="public_manager_header.jsp"%>
<html>
<head>
    <title>电费管理 - 理性物业</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <style>
        .chart-container {
            position: relative;
            height: 500px;
            width: 100%;
            overflow-y: auto;
            border: 1px solid #e9ecef;
            border-radius: 0.375rem;
            padding: 10px;
        }
        .chart-container canvas {
            display: block;
            width: 100%;
            height: auto;
            min-height: 400px;
        }
    </style>
</head>
<body>
<%
    // 显示操作结果消息
    String msg = (String) session.getAttribute("operationMsg");
    String msgType = (String) session.getAttribute("operationMsgType");
    if (msg != null && msgType != null) {
        session.removeAttribute("operationMsg");
        session.removeAttribute("operationMsgType");
        out.println("<script>alert('" + msg + "');</script>");
    }
%>
<div class="page-wrapper">
    <div class="page-content">
        <div class="container-fluid">

            <!-- 统计卡片行 -->
            <div class="row">
                <div class="col-12 col-lg-4">
                    <div class="card radius-10 bg-gradient-kyoto text-white">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-white">总电费 (元)</p>
                                    <h4 class="mb-0 text-white">
                                        <%
                                            BigDecimal totalFee = BigDecimal.ZERO;
                                            Connection conn = null;
                                            PreparedStatement ps = null;
                                            ResultSet rs = null;
                                            try {
                                                conn = DBUtil.getConnection();
                                                ps = conn.prepareStatement("SELECT COALESCE(SUM(electricity_fee),0) FROM electricity_bill");
                                                rs = ps.executeQuery();
                                                if(rs.next()) totalFee = rs.getBigDecimal(1);
                                            } catch(Exception e){
                                                e.printStackTrace();
                                            } finally {
                                                DBUtil.close(rs, ps, conn);
                                            }
                                            out.print(totalFee);
                                        %>
                                    </h4>
                                </div>
                                <div class="ms-auto"><i class='bx bx-bolt font-30'></i></div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-lg-4">
                    <div class="card radius-10 bg-gradient-moonlit text-white">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-white">总用电量 (度)</p>
                                    <h4 class="mb-0 text-white">
                                        <%
                                            BigDecimal totalUsage = BigDecimal.ZERO;
                                            try {
                                                conn = DBUtil.getConnection();
                                                ps = conn.prepareStatement("SELECT COALESCE(SUM(electricity_usage),0) FROM electricity_bill");
                                                rs = ps.executeQuery();
                                                if(rs.next()) totalUsage = rs.getBigDecimal(1);
                                            } catch(Exception e){
                                                e.printStackTrace();
                                            } finally {
                                                DBUtil.close(rs, ps, conn);
                                            }
                                            out.print(totalUsage);
                                        %>
                                    </h4>
                                </div>
                                <div class="ms-auto"><i class='bx bx-flame font-30'></i></div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-lg-4">
                    <div class="card radius-10 bg-gradient-cosmic text-white">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-white">平均电价 (元/度)</p>
                                    <h4 class="mb-0 text-white">
                                        <%
                                            BigDecimal avgPrice = BigDecimal.ZERO;
                                            if(totalUsage.compareTo(BigDecimal.ZERO) > 0) {
                                                avgPrice = totalFee.divide(totalUsage, 2, BigDecimal.ROUND_HALF_UP);
                                            }
                                            out.print(avgPrice);
                                        %>
                                    </h4>
                                </div>
                                <div class="ms-auto"><i class='bx bx-calculator font-30'></i></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!-- 统计卡片行结束 -->

            <!-- 搜索栏 -->
            <div class="card radius-10 mt-3">
                <div class="card-body">
                    <form method="get" action="manager_fee_electricity.jsp" class="row g-3 align-items-end">
                        <div class="col-md-3">
                            <label class="form-label">楼栋号</label>
                            <select name="buildingNo" class="form-select">
                                <option value="">请选择楼栋号</option>
                                <%
                                    try {
                                        conn = DBUtil.getConnection();
                                        ps = conn.prepareStatement("SELECT DISTINCT building_no FROM building WHERE status=1 ORDER BY building_no");
                                        rs = ps.executeQuery();
                                        String selectedBld = request.getParameter("buildingNo");
                                        while(rs.next()) {
                                            String bno = rs.getString("building_no");
                                            out.print("<option value=\""+bno+"\" "+(bno.equals(selectedBld)?"selected":"")+">"+bno+"</option>");
                                        }
                                    } catch(Exception e){
                                        e.printStackTrace();
                                    } finally {
                                        DBUtil.close(rs, ps, conn);
                                    }
                                %>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">单元号</label>
                            <select name="unitNo" class="form-select">
                                <option value="">请选择单元</option>
                                <%
                                    try {
                                        conn = DBUtil.getConnection();
                                        ps = conn.prepareStatement("SELECT DISTINCT unit_no FROM houses WHERE unit_no IS NOT NULL AND unit_no!='' ORDER BY unit_no");
                                        rs = ps.executeQuery();
                                        String selectedUnit = request.getParameter("unitNo");
                                        while(rs.next()) {
                                            String uno = rs.getString("unit_no");
                                            out.print("<option value=\""+uno+"\" "+(uno.equals(selectedUnit)?"selected":"")+">"+uno+"</option>");
                                        }
                                    } catch(Exception e){
                                        e.printStackTrace();
                                    } finally {
                                        DBUtil.close(rs, ps, conn);
                                    }
                                %>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">房间号</label>
                            <input type="text" name="roomNo" class="form-control" placeholder="请输入房间号" value="<%= request.getParameter("roomNo")!=null?request.getParameter("roomNo"):"" %>">
                        </div>
                        <div class="col-md-3">
                            <button type="submit" class="btn btn-primary"><i class='bx bx-search'></i> 搜索</button>
                            <a href="manager_fee_electricity.jsp" class="btn btn-secondary"><i class='bx bx-refresh'></i> 刷新</a>
                        </div>
                    </form>
                </div>
            </div>

            <!-- 处理添加电费请求 -->
            <%
                String addAction = request.getParameter("action");
                if ("addElectricityBill".equals(addAction) && "POST".equalsIgnoreCase(request.getMethod())) {
                    String houseIdStr = request.getParameter("house_id");
                    String usageStr = request.getParameter("electricity_usage");
                    String billMonth = request.getParameter("bill_month");

                    if (houseIdStr != null && usageStr != null && billMonth != null) {
                        try {
                            int houseId = Integer.parseInt(houseIdStr);
                            BigDecimal usage = new BigDecimal(usageStr);
                            Object priceObj = session.getAttribute("electricity_unit_price");
                            BigDecimal unitPrice = (priceObj != null) ? new BigDecimal(priceObj.toString()) : new BigDecimal("0.8");
                            BigDecimal fee = usage.multiply(unitPrice).setScale(2, BigDecimal.ROUND_HALF_UP);

                            conn = DBUtil.getConnection();
                            String insertSql = "INSERT INTO electricity_bill (house_id, electricity_usage, electricity_fee, bill_month, status) VALUES (?, ?, ?, ?, 'unpaid')";
                            ps = conn.prepareStatement(insertSql);
                            ps.setInt(1, houseId);
                            ps.setBigDecimal(2, usage);
                            ps.setBigDecimal(3, fee);
                            ps.setString(4, billMonth);
                            int rows = ps.executeUpdate();
                            if (rows > 0) {
                                session.setAttribute("operationMsg", "电费账单添加成功！");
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
                    // 重定向避免表单重复提交，并保留搜索参数
                    response.sendRedirect("manager_fee_electricity.jsp" + (request.getQueryString() != null ? "?" + request.getQueryString() : ""));
                    return;
                }
            %>

            <!-- 选项卡 -->
            <div class="card radius-10">
                <div class="card-header">
                    <ul class="nav nav-tabs card-header-tabs" role="tablist">
                        <li class="nav-item" role="presentation">
                            <a class="nav-link active" data-bs-toggle="tab" href="#feeInfo" role="tab" aria-selected="true">电费信息</a>
                        </li>
                        <li class="nav-item" role="presentation">
                            <a class="nav-link" data-bs-toggle="tab" href="#feeStats" role="tab" aria-selected="false">电费统计</a>
                        </li>
                        <li class="nav-item" role="presentation">
                            <a class="nav-link" data-bs-toggle="modal" data-bs-target="#feeSettingModal" href="#" role="button">电费设置</a>
                        </li>
                    </ul>
                </div>
                <div class="card-body">
                    <div class="tab-content">
                        <!-- 电费信息列表 tab -->
                        <div class="tab-pane fade show active" id="feeInfo" role="tabpanel">
                            <%
                                int pageSize = 10;
                                int currentPage = 1;
                                String pageStr = request.getParameter("page");
                                if(pageStr != null && !pageStr.isEmpty()) {
                                    try{ currentPage = Integer.parseInt(pageStr); } catch(Exception e){ currentPage = 1; }
                                }
                                int offset = (currentPage - 1) * pageSize;

                                String buildingNo = request.getParameter("buildingNo");
                                String unitNo = request.getParameter("unitNo");
                                String roomNo = request.getParameter("roomNo");

                                StringBuilder countSql = new StringBuilder("SELECT COUNT(*) FROM electricity_bill eb LEFT JOIN houses h ON eb.house_id = h.id WHERE 1=1 ");
                                StringBuilder dataSql = new StringBuilder(
                                        "SELECT eb.id, eb.house_id, eb.electricity_usage, eb.electricity_fee, eb.bill_month, eb.status, " +
                                                "h.building_no, h.unit_no, h.room_no, u.username AS owner_name " +
                                                "FROM electricity_bill eb " +
                                                "LEFT JOIN houses h ON eb.house_id = h.id " +
                                                "LEFT JOIN owner o ON h.owner_id = o.id " +
                                                "LEFT JOIN users u ON o.user_id = u.id " +
                                                "WHERE 1=1 "
                                );

                                List<String> params = new ArrayList<>();
                                if(buildingNo != null && !buildingNo.isEmpty()) {
                                    countSql.append(" AND h.building_no = ?");
                                    dataSql.append(" AND h.building_no = ?");
                                    params.add(buildingNo);
                                }
                                if(unitNo != null && !unitNo.isEmpty()) {
                                    countSql.append(" AND h.unit_no = ?");
                                    dataSql.append(" AND h.unit_no = ?");
                                    params.add(unitNo);
                                }
                                if(roomNo != null && !roomNo.isEmpty()) {
                                    countSql.append(" AND h.room_no LIKE ?");
                                    dataSql.append(" AND h.room_no LIKE ?");
                                    params.add("%"+roomNo+"%");
                                }
                                dataSql.append(" ORDER BY h.building_no, h.unit_no, h.room_no LIMIT ? OFFSET ?");

                                int totalRecords = 0;
                                List<Map<String, Object>> billList = new ArrayList<>();

                                try {
                                    conn = DBUtil.getConnection();
                                    // 查询总数
                                    ps = conn.prepareStatement(countSql.toString());
                                    for(int i=0; i<params.size(); i++) {
                                        ps.setString(i+1, params.get(i));
                                    }
                                    rs = ps.executeQuery();
                                    if(rs.next()) totalRecords = rs.getInt(1);
                                    DBUtil.close(rs, ps, null);

                                    // 查询当前页数据
                                    ps = conn.prepareStatement(dataSql.toString());
                                    for(int i=0; i<params.size(); i++) {
                                        ps.setString(i+1, params.get(i));
                                    }
                                    ps.setInt(params.size()+1, pageSize);
                                    ps.setInt(params.size()+2, offset);
                                    rs = ps.executeQuery();
                                    while(rs.next()) {
                                        Map<String,Object> row = new HashMap<>();
                                        row.put("id", rs.getInt("id"));
                                        row.put("house_id", rs.getInt("house_id"));
                                        row.put("electricity_usage", rs.getBigDecimal("electricity_usage"));
                                        row.put("electricity_fee", rs.getBigDecimal("electricity_fee"));
                                        row.put("bill_month", rs.getString("bill_month"));
                                        row.put("status", rs.getString("status"));
                                        row.put("building_no", rs.getString("building_no"));
                                        row.put("unit_no", rs.getString("unit_no"));
                                        row.put("room_no", rs.getString("room_no"));
                                        row.put("owner_name", rs.getString("owner_name") == null ? "--" : rs.getString("owner_name"));
                                        billList.add(row);
                                    }
                                } catch(Exception e) {
                                    e.printStackTrace();
                                } finally {
                                    DBUtil.close(rs, ps, conn);
                                }

                                request.setAttribute("billList", billList);
                                request.setAttribute("totalRecords", totalRecords);
                                request.setAttribute("currentPage", currentPage);
                                request.setAttribute("pageSize", pageSize);
                            %>

                            <div class="table-responsive">
                                <table class="table table-striped table-bordered align-middle">
                                    <thead>
                                    <tr>
                                        <th>业主</th>
                                        <th>楼栋号</th>
                                        <th>单元号</th>
                                        <th>房间号</th>
                                        <th>账单月份</th>
                                        <th>用电量（度）</th>
                                        <th>电费（元）</th>
                                        <th>状态</th>
                                        <th>操作</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="item" items="${billList}">
                                        <tr>
                                            <td>${item.owner_name}</td>
                                            <td>${item.building_no}</td>
                                            <td>${item.unit_no}</td>
                                            <td>${item.room_no}</td>
                                            <td>${item.bill_month}</td>
                                            <td>${item.electricity_usage}</td>
                                            <td>${item.electricity_fee}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.status == 'paid'}"><span class="badge bg-success">已缴</span></c:when>
                                                    <c:otherwise><span class="badge bg-warning">未缴</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <a href="manager_payment_detail_electricity.jsp?houseId=${item.house_id}&type=electricity" class="btn btn-sm btn-info">缴费明细</a>
                                                <button type="button" class="btn btn-sm btn-success" data-bs-toggle="modal" data-bs-target="#addElectricityBillModal"
                                                        data-house-id="${item.house_id}"
                                                        data-building="${item.building_no}"
                                                        data-unit="${item.unit_no}"
                                                        data-room="${item.room_no}">
                                                    添加缴费
                                                </button>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty billList}">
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
                                            for(int p=1; p<=totalPages; p++) {
                                                out.print("<li class='page-item " + (p==currentPage?"active":"") + "'>");
                                                out.print("<a class='page-link' href='?page="+p+buildQueryString(request)+"'>"+p+"</a>");
                                                out.print("</li>");
                                            }
                                        %>
                                    </ul>
                                </nav>
                            </div>
                        </div>

                        <!-- 电费统计 tab -->
                        <div class="tab-pane fade" id="feeStats" role="tabpanel">
                            <%
                                // 获取每个房间在各个月份的用电量
                                Map<String, Map<String, BigDecimal>> roomMonthlyData = new LinkedHashMap<>();
                                Set<String> allMonths = new TreeSet<>();
                                try {
                                    conn = DBUtil.getConnection();
                                    String sql =
                                            "SELECT h.building_no, h.unit_no, h.room_no, eb.bill_month, eb.electricity_usage " +
                                                    "FROM electricity_bill eb " +
                                                    "JOIN houses h ON eb.house_id = h.id " +
                                                    "ORDER BY h.building_no, h.unit_no, h.room_no, eb.bill_month";
                                    ps = conn.prepareStatement(sql);
                                    rs = ps.executeQuery();
                                    while(rs.next()) {
                                        String building = rs.getString("building_no");
                                        String unit = rs.getString("unit_no");
                                        String room = rs.getString("room_no");
                                        String month = rs.getString("bill_month");
                                        BigDecimal usage = rs.getBigDecimal("electricity_usage");

                                        String roomKey = building + "-" + (unit==null?"":unit) + "-" + room;
                                        allMonths.add(month);

                                        Map<String, BigDecimal> monthMap = roomMonthlyData.get(roomKey);
                                        if (monthMap == null) {
                                            monthMap = new HashMap<String, BigDecimal>();
                                            roomMonthlyData.put(roomKey, monthMap);
                                        }
                                        monthMap.put(month, usage);
                                    }
                                } catch(Exception e){
                                    e.printStackTrace();
                                } finally {
                                    DBUtil.close(rs, ps, conn);
                                }

                                List<String> monthList = new ArrayList<>(allMonths);
                                request.setAttribute("monthList", monthList);
                                request.setAttribute("roomMonthlyData", roomMonthlyData);
                            %>

                            <div class="chart-container">
                                <canvas id="electricityRoomChart"></canvas>
                            </div>

                            <script>
                                (function() {
                                    var months = [
                                        <c:forEach var="m" items="${monthList}" varStatus="loop">
                                        '${m}'${!loop.last ? ',' : ''}
                                        </c:forEach>
                                    ];

                                    var roomData = {
                                        <c:forEach var="entry" items="${roomMonthlyData}" varStatus="loop">
                                        '${entry.key}': {
                                            <c:forEach var="monthEntry" items="${entry.value}" varStatus="innerLoop">
                                            '${monthEntry.key}': ${monthEntry.value}${!innerLoop.last ? ',' : ''}
                                            </c:forEach>
                                        }${!loop.last ? ',' : ''}
                                        </c:forEach>
                                    };

                                    var colorPalette = [
                                        '#FF6384', '#36A2EB', '#FFCE56', '#4BC0C0', '#9966FF',
                                        '#FF9F40', '#FFCD56', '#C9CBCF', '#7B92A8', '#8D6E63'
                                    ];

                                    var datasets = [];
                                    var roomIndex = 0;
                                    for (var roomKey in roomData) {
                                        if (roomData.hasOwnProperty(roomKey)) {
                                            var roomUsage = roomData[roomKey];
                                            var dataPoints = months.map(function(month) {
                                                return roomUsage[month] || null;
                                            });

                                            datasets.push({
                                                label: roomKey,
                                                data: dataPoints,
                                                borderColor: colorPalette[roomIndex % colorPalette.length],
                                                backgroundColor: 'transparent',
                                                tension: 0.2,
                                                spanGaps: true
                                            });
                                            roomIndex++;
                                        }
                                    }

                                    var ctx = document.getElementById('electricityRoomChart').getContext('2d');
                                    var chart = null;

                                    function renderChart() {
                                        if (chart) chart.destroy();
                                        chart = new Chart(ctx, {
                                            type: 'line',
                                            data: {
                                                labels: months,
                                                datasets: datasets
                                            },
                                            options: {
                                                responsive: true,
                                                maintainAspectRatio: false,
                                                interaction: { mode: 'index', intersect: false },
                                                plugins: {
                                                    legend: { position: 'top', labels: { boxWidth: 12, font: { size: 10 } } },
                                                    title: { display: true, text: '各房间月度用电量趋势' }
                                                },
                                                scales: {
                                                    y: { beginAtZero: true, title: { display: true, text: '用电量 (度)' } }
                                                }
                                            }
                                        });
                                    }

                                    document.addEventListener('DOMContentLoaded', function() {
                                        if (document.querySelector('#feeStats.tab-pane.active')) {
                                            renderChart();
                                        }
                                        var statsTabTrigger = document.querySelector('a[data-bs-toggle="tab"][href="#feeStats"]');
                                        if (statsTabTrigger) {
                                            statsTabTrigger.addEventListener('shown.bs.tab', renderChart);
                                        }
                                    });
                                })();
                            </script>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 添加电费账单模态框 -->
            <div class="modal fade" id="addElectricityBillModal" tabindex="-1" aria-labelledby="addElectricityBillModalLabel" aria-hidden="true">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <form method="post" action="manager_fee_electricity.jsp">
                            <div class="modal-header">
                                <h5 class="modal-title" id="addElectricityBillModalLabel">添加电费账单</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
                            </div>
                            <div class="modal-body">
                                <input type="hidden" name="action" value="addElectricityBill">
                                <input type="hidden" name="house_id" id="modal_house_id">
                                <div class="mb-3">
                                    <label class="form-label">房屋地址</label>
                                    <input type="text" class="form-control" id="modal_address" readonly>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">用电量（度）</label>
                                    <input type="number" step="0.01" name="electricity_usage" class="form-control" required>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">账单月份</label>
                                    <input type="month" name="bill_month" class="form-control" required value="<%= new java.text.SimpleDateFormat("yyyy-MM").format(new java.util.Date()) %>">
                                </div>
                                <div class="alert alert-info">
                                    当前电价：<strong>
                                    <%
                                        Object priceObj = session.getAttribute("electricity_unit_price");
                                        out.print(priceObj != null ? priceObj : "0.8");
                                    %>
                                </strong> 元/度（可在“电费设置”中修改）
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

            <!-- 电费设置模态框 -->
            <div class="modal fade" id="feeSettingModal" tabindex="-1" aria-labelledby="feeSettingModalLabel" aria-hidden="true">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title" id="feeSettingModalLabel">电费设置</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
                        </div>
                        <div class="modal-body">
                            <%
                                Object unitPriceObj = session.getAttribute("electricity_unit_price");
                                Object alertObj = session.getAttribute("electricity_alert");
                                if(unitPriceObj == null) unitPriceObj = "0.8";
                                if(alertObj == null) alertObj = "100";
                            %>
                            <form method="post" action="manager_fee_electricity.jsp" class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label">电价（元/度）</label>
                                    <input type="number" step="0.01" name="unitPrice" class="form-control" value="<%= unitPriceObj %>">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">用电量提醒值（度）</label>
                                    <input type="number" step="1" name="alertValue" class="form-control" value="<%= alertObj %>">
                                </div>
                                <div class="col-12">
                                    <button type="submit" name="saveSetting" class="btn btn-primary">保存</button>
                                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>

        </div><!-- container-fluid -->
    </div><!-- page-content -->
</div><!-- page-wrapper -->

<%
    // 处理设置提交
    if("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("saveSetting") != null) {
        String newPrice = request.getParameter("unitPrice");
        String newAlert = request.getParameter("alertValue");
        if(newPrice != null && !newPrice.isEmpty()) session.setAttribute("electricity_unit_price", newPrice);
        if(newAlert != null && !newAlert.isEmpty()) session.setAttribute("electricity_alert", newAlert);
        session.setAttribute("operationMsg", "电费设置已更新！");
        session.setAttribute("operationMsgType", "success");
        response.sendRedirect("manager_fee_electricity.jsp");
        return;
    }
%>

<%!
    private String buildQueryString(HttpServletRequest request) {
        StringBuilder sb = new StringBuilder();
        String buildingNo = request.getParameter("buildingNo");
        String unitNo = request.getParameter("unitNo");
        String roomNo = request.getParameter("roomNo");
        if(buildingNo != null && !buildingNo.isEmpty()) sb.append("&buildingNo=").append(buildingNo);
        if(unitNo != null && !unitNo.isEmpty()) sb.append("&unitNo=").append(unitNo);
        if(roomNo != null && !roomNo.isEmpty()) sb.append("&roomNo=").append(roomNo);
        return sb.toString();
    }
%>

<script>
    // 传递房屋信息到添加模态框
    var addModal = document.getElementById('addElectricityBillModal');
    addModal.addEventListener('show.bs.modal', function (event) {
        var button = event.relatedTarget;
        var houseId = button.getAttribute('data-house-id');
        var building = button.getAttribute('data-building');
        var unit = button.getAttribute('data-unit');
        var room = button.getAttribute('data-room');
        var address = (building || '') + ' ' + (unit || '') + ' ' + (room || '');
        var modalHouseId = addModal.querySelector('#modal_house_id');
        var modalAddress = addModal.querySelector('#modal_address');
        modalHouseId.value = houseId;
        modalAddress.value = address;
    });
</script>

</body>
</html>