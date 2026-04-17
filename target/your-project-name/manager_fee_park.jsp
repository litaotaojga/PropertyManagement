<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.gzsz.entity.ParkingFee, com.gzsz.dao.ParkingFeeDao" %>
<%@ page import="com.gzsz.util.DBUtil, java.sql.*, java.text.SimpleDateFormat" %>
<%@ page import="com.google.gson.Gson" %>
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

    // 处理添加停车费请求
    String addAction = request.getParameter("action");
    if ("addParkingFee".equals(addAction) && "POST".equalsIgnoreCase(request.getMethod())) {
        String plateNumber = request.getParameter("plate_number");
        String parkingArea = request.getParameter("parking_area");
        String parkingSpaceNumber = request.getParameter("parking_space_number");
        String entryTimeStr = request.getParameter("entry_time");
        String exitTimeStr = request.getParameter("exit_time");
        String feeStr = request.getParameter("fee");
        String parkingDurationStr = request.getParameter("parking_duration");

        if (plateNumber != null && parkingArea != null && parkingSpaceNumber != null &&
                entryTimeStr != null && exitTimeStr != null && feeStr != null) {
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                conn = DBUtil.getConnection();
                String sql = "INSERT INTO parking_fee (plate_number, parking_area, parking_space_number, entry_time, exit_time, fee, parking_duration, status) VALUES (?, ?, ?, ?, ?, ?, ?, 0)";
                ps = conn.prepareStatement(sql);
                ps.setString(1, plateNumber);
                ps.setString(2, parkingArea);
                ps.setString(3, parkingSpaceNumber);
                ps.setTimestamp(4, Timestamp.valueOf(entryTimeStr.replace("T", " ") + ":00"));
                ps.setTimestamp(5, Timestamp.valueOf(exitTimeStr.replace("T", " ") + ":00"));
                ps.setBigDecimal(6, new BigDecimal(feeStr));
                if (parkingDurationStr != null && !parkingDurationStr.isEmpty()) {
                    ps.setInt(7, Integer.parseInt(parkingDurationStr));
                } else {
                    ps.setNull(7, Types.INTEGER);
                }
                int rows = ps.executeUpdate();
                if (rows > 0) {
                    session.setAttribute("operationMsg", "停车费记录添加成功！");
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
        response.sendRedirect("manager_fee_park.jsp" + (request.getQueryString() != null ? "?" + request.getQueryString() : ""));
        return;
    }

    // 获取请求参数
    String plate = request.getParameter("plate");
    String statusParam = request.getParameter("status");
    String pageStr = request.getParameter("page");

    Integer status = null;
    if (statusParam != null && !statusParam.isEmpty()) {
        try { status = Integer.parseInt(statusParam); } catch (NumberFormatException e) {}
    }

    int currentPage = 1;
    if (pageStr != null && !pageStr.isEmpty()) {
        try { currentPage = Integer.parseInt(pageStr); } catch (NumberFormatException e) {}
    }
    int pageSize = 10;

    ParkingFeeDao dao = new ParkingFeeDao();

    if (request.getAttribute("list") == null) {
        List<ParkingFee> list = dao.findList(plate, status, currentPage, pageSize);
        int totalCount = dao.count(plate, status);
        int totalPages = (int) Math.ceil((double) totalCount / pageSize);

        request.setAttribute("list", list);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("plate", plate);
        request.setAttribute("statusParam", statusParam);
    }

    int paidCount = dao.count(plate, 1);
    int unpaidCount = dao.count(plate, 0);
    request.setAttribute("paidCount", paidCount);
    request.setAttribute("unpaidCount", unpaidCount);

    // 从 parking_space 表获取区域和车位编号
    Map<String, List<String>> areaSpaceMap = new LinkedHashMap<>();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        String sql = "SELECT parking_area, space_number FROM parking_space ORDER BY parking_area, space_number";
        ps = conn.prepareStatement(sql);
        rs = ps.executeQuery();
        while (rs.next()) {
            String area = rs.getString("parking_area");
            String space = rs.getString("space_number");
            if (!areaSpaceMap.containsKey(area)) {
                areaSpaceMap.put(area, new ArrayList<String>());
            }
            areaSpaceMap.get(area).add(space);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, ps, conn);
    }

    // 存入 request 供 scriptlet 和 JSON 使用
    request.setAttribute("areaSpaceMap", areaSpaceMap);
    String areaSpaceJson = new Gson().toJson(areaSpaceMap);
    request.setAttribute("areaSpaceJson", areaSpaceJson);
%>

<!-- 饼图区域（增强版） -->
<div class="row mb-4">
    <div class="col-md-6 offset-md-3">
        <canvas id="feePieChart" width="400" height="200"></canvas>
    </div>
</div>

<!-- 添加停车费按钮 -->
<div class="mb-3">
    <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addParkingFeeModal">
        <i class='bx bx-plus'></i> 添加停车费
    </button>
</div>

<!-- 停车费管理表格内容 -->
<div class="card">
    <div class="card-header">
        <h5>停车费管理</h5>
        <div class="row mt-3">
            <div class="col-md-3">
                <input type="text" class="form-control" id="searchPlate" placeholder="搜索车牌号" value="${plate}">
            </div>
            <div class="col-md-2">
                <select class="form-select" id="statusFilter">
                    <option value="">全部状态</option>
                    <option value="0" <c:if test="${statusParam == '0'}">selected</c:if>>未缴费</option>
                    <option value="1" <c:if test="${statusParam == '1'}">selected</c:if>>已缴费</option>
                </select>
            </div>
            <div class="col-md-2">
                <button class="btn btn-primary" onclick="search()">搜索</button>
                <button class="btn btn-secondary" onclick="resetSearch()">重置</button>
            </div>
        </div>
    </div>
    <div class="card-body">
        <div class="table-responsive">
            <table class="table table-striped table-bordered">
                <thead>
                <tr>
                    <th>车牌号</th>
                    <th>停车区域</th>
                    <th>车位编号</th>
                    <th>入场时间</th>
                    <th>出场时间</th>
                    <th>停车时间(分钟)</th>
                    <th>停车费用(元)</th>
                    <th>状态</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty list}">
                        <tr>
                            <td colspan="9" class="text-center">暂无数据</td>
                        </tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="fee" items="${list}">
                            <tr>
                                <td>${fee.plateNumber}</td>
                                <td>${fee.parkingArea}</td>
                                <td>${fee.parkingSpaceNumber}</td>
                                <td><fmt:formatDate value="${fee.entryTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                                <td><fmt:formatDate value="${fee.exitTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                                <td>${fee.parkingDuration}</td>
                                <td><fmt:formatNumber value="${fee.fee}" pattern="#,##0.00"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${fee.status == 0}">
                                            <span class="badge bg-warning">未缴费</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-success">已缴费</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:if test="${fee.status == 0}">
                                        <button class="btn btn-sm btn-primary" onclick="payFee(${fee.id})">缴费</button>
                                    </c:if>
                                    <c:if test="${fee.status == 1}">
                                        <button class="btn btn-sm btn-secondary" disabled>已缴费</button>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
                </tbody>
            </table>
        </div>

        <!-- 分页导航 -->
        <c:if test="${totalPages > 1}">
            <nav aria-label="Page navigation">
                <ul class="pagination justify-content-center">
                    <li class="page-item <c:if test="${currentPage == 1}">disabled</c:if>">
                        <a class="page-link" href="javascript:goPage(${currentPage - 1})" aria-label="Previous">
                            <span aria-hidden="true">&laquo;</span>
                        </a>
                    </li>
                    <c:forEach begin="1" end="${totalPages}" var="i">
                        <li class="page-item <c:if test="${i == currentPage}">active</c:if>">
                            <a class="page-link" href="javascript:goPage(${i})">${i}</a>
                        </li>
                    </c:forEach>
                    <li class="page-item <c:if test="${currentPage == totalPages}">disabled</c:if>">
                        <a class="page-link" href="javascript:goPage(${currentPage + 1})" aria-label="Next">
                            <span aria-hidden="true">&raquo;</span>
                        </a>
                    </li>
                </ul>
            </nav>
            <div class="text-center text-muted small">
                共 ${totalCount} 条记录，第 ${currentPage}/${totalPages} 页
            </div>
        </c:if>
    </div>
</div>

<!-- 添加停车费模态框（使用 scriptlet 生成区域选项） -->
<div class="modal fade" id="addParkingFeeModal" tabindex="-1" aria-labelledby="addParkingFeeModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form method="post" action="manager_fee_park.jsp">
                <div class="modal-header">
                    <h5 class="modal-title" id="addParkingFeeModalLabel">添加停车费记录</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="action" value="addParkingFee">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">车牌号</label>
                            <input type="text" name="plate_number" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">停车区域</label>
                            <select name="parking_area" id="parkingAreaSelect" class="form-select" required>
                                <option value="">请选择停车区域</option>
                                <%
                                    Map<String, List<String>> map = (Map<String, List<String>>) request.getAttribute("areaSpaceMap");
                                    if (map != null) {
                                        for (String area : map.keySet()) {
                                            out.print("<option value=\"" + area + "\">" + area + "</option>");
                                        }
                                    }
                                %>
                            </select>
                            <c:if test="${empty areaSpaceMap}">
                                <div class="text-danger small mt-1">暂无可用车位，请先在车位管理中录入车位</div>
                            </c:if>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">车位编号</label>
                            <select name="parking_space_number" id="parkingSpaceSelect" class="form-select" required>
                                <option value="">请先选择区域</option>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">入场时间</label>
                            <input type="datetime-local" name="entry_time" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">出场时间</label>
                            <input type="datetime-local" name="exit_time" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">停车费用（元）</label>
                            <input type="number" step="0.01" name="fee" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">停车时长（分钟，可选）</label>
                            <input type="number" name="parking_duration" class="form-control" placeholder="如不填将自动计算">
                        </div>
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
    // 停车区域与车位映射数据
    var areaSpaceMap = ${areaSpaceJson};
    console.log('区域-车位映射 (areaSpaceMap):', areaSpaceMap);

    $(document).ready(function() {
        $('#addParkingFeeModal').on('hidden.bs.modal', function () {
            $('#parkingAreaSelect').val('');
            $('#parkingSpaceSelect').empty().append('<option value="">请先选择区域</option>');
        });

        $('#parkingAreaSelect').change(function() {
            var selectedArea = $(this).val();
            var spaceSelect = $('#parkingSpaceSelect');
            spaceSelect.empty();
            if (selectedArea && areaSpaceMap[selectedArea] && areaSpaceMap[selectedArea].length > 0) {
                spaceSelect.append('<option value="">请选择车位编号</option>');
                var spaces = areaSpaceMap[selectedArea];
                for (var i = 0; i < spaces.length; i++) {
                    spaceSelect.append('<option value="' + spaces[i] + '">' + spaces[i] + '</option>');
                }
            } else {
                spaceSelect.append('<option value="">该区域暂无车位</option>');
            }
        });

        // 原有饼图代码已移至 window.onload，此处删除避免重复
    });

    function payFee(id) {
        if (confirm('确认将该停车记录标记为已缴费？')) {
            $.ajax({
                url: 'updateParkingFeeStatus',
                type: 'POST',
                data: { id: id, status: 1 },
                dataType: 'json',
                success: function(res) {
                    if (res.success) {
                        location.reload();
                    } else {
                        alert('操作失败：' + res.message);
                    }
                },
                error: function() {
                    alert('请求失败，请稍后重试');
                }
            });
        }
    }

    function search() {
        var plate = $('#searchPlate').val();
        var status = $('#statusFilter').val();
        window.location.href = 'manager_fee_park.jsp?plate=' + encodeURIComponent(plate) + '&status=' + encodeURIComponent(status) + '&page=1';
    }

    function resetSearch() {
        window.location.href = 'manager_fee_park.jsp';
    }

    function goPage(page) {
        if (page < 1 || page > ${totalPages}) return;
        var plate = $('#searchPlate').val();
        var status = $('#statusFilter').val();
        window.location.href = 'manager_fee_park.jsp?plate=' + encodeURIComponent(plate) + '&status=' + encodeURIComponent(status) + '&page=' + page;
    }

    // 增强饼图：在页面完全加载后绘制，确保 canvas 存在
    window.addEventListener('load', function() {
        var paid = ${paidCount};
        var unpaid = ${unpaidCount};
        var total = paid + unpaid;
        var canvas = document.getElementById('feePieChart');
        if (!canvas) {
            console.error('饼图 canvas 元素未找到');
            return;
        }
        if (total === 0) {
            // 无数据时显示提示信息
            var parent = canvas.parentNode;
            parent.innerHTML = '<p class="text-center text-muted">暂无缴费数据</p>';
            return;
        }
        var paidPercent = (paid / total * 100).toFixed(1);
        var unpaidPercent = (unpaid / total * 100).toFixed(1);
        var ctx = canvas.getContext('2d');
        var pieChart = new Chart(ctx, {
            type: 'pie',
            data: {
                labels: ['已缴费 (' + paidPercent + '%)', '未缴费 (' + unpaidPercent + '%)'],
                datasets: [{
                    data: [paid, unpaid],
                    backgroundColor: ['#28a745', '#dc3545'],
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                plugins: {
                    legend: { position: 'bottom' },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                var label = context.label || '';
                                var value = context.raw;
                                var total = context.dataset.data.reduce((a, b) => a + b, 0);
                                var percentage = ((value / total) * 100).toFixed(1);
                                return label + ': ' + value + ' (' + percentage + '%)';
                            }
                        }
                    }
                }
            }
        });
    });
</script>

<%@ include file="public_manager_footer.jsp" %>