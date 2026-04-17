<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@include file="public_manager_header.jsp"%>
<html>
<head>
  <title>水费管理 - 理性物业</title>
  <!-- 引入 Chart.js 用于绘制条形统计图 -->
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
                  <p class="mb-0 text-white">总水费 (元)</p>
                  <h4 class="mb-0 text-white">
                    <%
                      BigDecimal totalFee = BigDecimal.ZERO;
                      Connection conn = null;
                      PreparedStatement ps = null;
                      ResultSet rs = null;
                      try {
                        conn = DBUtil.getConnection();
                        ps = conn.prepareStatement("SELECT COALESCE(SUM(water_fee),0) FROM water_bill");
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
                <div class="ms-auto"><i class='bx bx-water font-30'></i></div>
              </div>
            </div>
          </div>
        </div>
        <div class="col-12 col-lg-4">
          <div class="card radius-10 bg-gradient-moonlit text-white">
            <div class="card-body">
              <div class="d-flex align-items-center">
                <div>
                  <p class="mb-0 text-white">总用水量 (吨)</p>
                  <h4 class="mb-0 text-white">
                    <%
                      BigDecimal totalUsage = BigDecimal.ZERO;
                      try {
                        conn = DBUtil.getConnection();
                        ps = conn.prepareStatement("SELECT COALESCE(SUM(water_usage),0) FROM water_bill");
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
                <div class="ms-auto"><i class='bx bx-droplet font-30'></i></div>
              </div>
            </div>
          </div>
        </div>
        <div class="col-12 col-lg-4">
          <div class="card radius-10 bg-gradient-cosmic text-white">
            <div class="card-body">
              <div class="d-flex align-items-center">
                <div>
                  <p class="mb-0 text-white">平均单价 (元/吨)</p>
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
          <form method="get" action="manager_fee_water.jsp" class="row g-3 align-items-end">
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
              <a href="manager_fee_water.jsp" class="btn btn-secondary"><i class='bx bx-refresh'></i> 刷新</a>
            </div>
          </form>
        </div>
      </div>

      <!-- 处理添加水费请求 -->
      <%
        String addAction = request.getParameter("action");
        if ("addWaterBill".equals(addAction) && "POST".equalsIgnoreCase(request.getMethod())) {
          String houseIdStr = request.getParameter("house_id");
          String waterUsageStr = request.getParameter("water_usage");
          String billMonth = request.getParameter("bill_month");
          String remark = request.getParameter("remark"); // 暂时未用

          if (houseIdStr != null && waterUsageStr != null && billMonth != null) {
            try {
              int houseId = Integer.parseInt(houseIdStr);
              BigDecimal waterUsage = new BigDecimal(waterUsageStr);
              // 从 session 获取单价，如果没有则使用默认值 9.8
              Object priceObj = session.getAttribute("water_unit_price");
              BigDecimal unitPrice = (priceObj != null) ? new BigDecimal(priceObj.toString()) : new BigDecimal("9.8");
              BigDecimal waterFee = waterUsage.multiply(unitPrice).setScale(2, BigDecimal.ROUND_HALF_UP);

              conn = DBUtil.getConnection();
              String insertSql = "INSERT INTO water_bill (house_id, water_usage, water_fee, bill_month, status) VALUES (?, ?, ?, ?, 'unpaid')";
              ps = conn.prepareStatement(insertSql);
              ps.setInt(1, houseId);
              ps.setBigDecimal(2, waterUsage);
              ps.setBigDecimal(3, waterFee);
              ps.setString(4, billMonth);
              int rows = ps.executeUpdate();
              if (rows > 0) {
                out.println("<script>alert('水费账单添加成功！');</script>");
              } else {
                out.println("<script>alert('添加失败，请重试。');</script>");
              }
            } catch (Exception e) {
              e.printStackTrace();
              out.println("<script>alert('系统错误，请稍后再试。');</script>");
            } finally {
              DBUtil.close(null, ps, conn);
            }
          } else {
            out.println("<script>alert('参数不完整！');</script>");
          }
          // 重定向避免表单重复提交
          response.sendRedirect("manager_fee_water.jsp" + (request.getQueryString() != null ? "?" + request.getQueryString() : ""));
          return;
        }
      %>

      <!-- 选项卡 / 水费信息列表 -->
      <div class="card radius-10">
        <div class="card-header">
          <ul class="nav nav-tabs card-header-tabs" role="tablist">
            <li class="nav-item" role="presentation">
              <a class="nav-link active" data-bs-toggle="tab" href="#feeInfo" role="tab" aria-selected="true">水费信息</a>
            </li>
            <li class="nav-item" role="presentation">
              <a class="nav-link" data-bs-toggle="tab" href="#feeStats" role="tab" aria-selected="false">水费统计</a>
            </li>
            <li class="nav-item" role="presentation">
              <a class="nav-link" data-bs-toggle="modal" data-bs-target="#feeSettingModal" href="#" role="button">水费设置</a>
            </li>
          </ul>
        </div>
        <div class="card-body">
          <div class="tab-content">
            <!-- 水费信息列表 tab -->
            <div class="tab-pane fade show active" id="feeInfo" role="tabpanel">
              <%
                // 分页逻辑
                int pageSize = 10;
                int currentPage = 1;
                String pageStr = request.getParameter("page");
                if(pageStr != null && !pageStr.isEmpty()) {
                  try{ currentPage = Integer.parseInt(pageStr); } catch(Exception e){ currentPage = 1; }
                }
                int offset = (currentPage - 1) * pageSize;

                // 获取搜索参数
                String buildingNo = request.getParameter("buildingNo");
                String unitNo = request.getParameter("unitNo");
                String roomNo = request.getParameter("roomNo");

                // 构建查询条件（修改为显示用户名）
                StringBuilder countSql = new StringBuilder("SELECT COUNT(*) FROM water_bill wb LEFT JOIN houses h ON wb.house_id = h.id WHERE 1=1 ");
                StringBuilder dataSql = new StringBuilder(
                        "SELECT wb.id, wb.house_id, wb.water_usage, wb.water_fee, wb.bill_month, wb.status, " +
                                "h.building_no, h.unit_no, h.room_no, u.username AS owner_name " +
                                "FROM water_bill wb " +
                                "LEFT JOIN houses h ON wb.house_id = h.id " +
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
                    row.put("water_usage", rs.getBigDecimal("water_usage"));
                    row.put("water_fee", rs.getBigDecimal("water_fee"));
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
                    <th>用水量（吨）</th>
                    <th>水费（元）</th>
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
                      <td>${item.water_usage}</td>
                      <td>${item.water_fee}</td>
                      <td>
                        <c:choose>
                          <c:when test="${item.status == 'paid'}"><span class="badge bg-success">已缴</span></c:when>
                          <c:otherwise><span class="badge bg-warning">未缴</span></c:otherwise>
                        </c:choose>
                      </td>
                      <td>
                        <a href="manager_payment_detail_water.jsp?houseId=${item.house_id}" class="btn btn-sm btn-info">缴费明细</a>
                        <!-- 添加缴费按钮 -->
                        <button type="button" class="btn btn-sm btn-success" data-bs-toggle="modal" data-bs-target="#addWaterBillModal"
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

            <!-- 水费统计 tab - 条形统计图 -->
            <div class="tab-pane fade" id="feeStats" role="tabpanel">
              <%
                // 按楼栋单元房间统计 (数据用于图表)
                List<Map<String,Object>> statsList = new ArrayList<>();
                try {
                  conn = DBUtil.getConnection();
                  ps = conn.prepareStatement(
                          "SELECT h.building_no, h.unit_no, h.room_no, SUM(wb.water_usage) as total_usage, SUM(wb.water_fee) as total_fee " +
                                  "FROM water_bill wb JOIN houses h ON wb.house_id = h.id " +
                                  "GROUP BY h.building_no, h.unit_no, h.room_no ORDER BY h.building_no, h.unit_no, h.room_no"
                  );
                  rs = ps.executeQuery();
                  while(rs.next()) {
                    Map<String,Object> row = new HashMap<>();
                    row.put("building_no", rs.getString("building_no"));
                    row.put("unit_no", rs.getString("unit_no"));
                    row.put("room_no", rs.getString("room_no"));
                    row.put("total_usage", rs.getBigDecimal("total_usage"));
                    row.put("total_fee", rs.getBigDecimal("total_fee"));
                    statsList.add(row);
                  }
                } catch(Exception e){
                  e.printStackTrace();
                } finally {
                  DBUtil.close(rs, ps, conn);
                }
                request.setAttribute("statsList", statsList);
              %>

              <!-- 图表容器 -->
              <div class="chart-container">
                <canvas id="waterStatsChart"></canvas>
              </div>
              <p class="text-muted small mt-2">横向条形图：每个房间的总用水量（蓝色）与总水费（红色）对比。</p>

              <script>
                (function() {
                  var labels = [];
                  var usageData = [];
                  var feeData = [];

                  <c:forEach var="stat" items="${statsList}" varStatus="loop">
                  labels.push('${stat.building_no}-${stat.unit_no}-${stat.room_no}');
                  usageData.push(Number('${stat.total_usage}'));
                  feeData.push(Number('${stat.total_fee}'));
                  </c:forEach>

                  var ctx = document.getElementById('waterStatsChart').getContext('2d');
                  var chart = null;

                  function renderChart() {
                    if (chart) {
                      chart.destroy();
                    }
                    chart = new Chart(ctx, {
                      type: 'bar',
                      data: {
                        labels: labels,
                        datasets: [
                          {
                            label: '总用水量 (吨)',
                            data: usageData,
                            backgroundColor: 'rgba(54, 162, 235, 0.7)',
                            borderColor: 'rgba(54, 162, 235, 1)',
                            borderWidth: 1
                          },
                          {
                            label: '总水费 (元)',
                            data: feeData,
                            backgroundColor: 'rgba(255, 99, 132, 0.7)',
                            borderColor: 'rgba(255, 99, 132, 1)',
                            borderWidth: 1
                          }
                        ]
                      },
                      options: {
                        indexAxis: 'y',
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                          legend: { position: 'top' },
                          tooltip: { mode: 'index', intersect: false }
                        },
                        scales: {
                          x: { beginAtZero: true }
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
                      statsTabTrigger.addEventListener('shown.bs.tab', function (event) {
                        renderChart();
                      });
                    }
                  });
                })();
              </script>
            </div>
          </div>
        </div>
      </div>

    </div><!-- container-fluid -->
  </div><!-- page-content -->
</div><!-- page-wrapper -->

<!-- 添加水费模态框 -->
<div class="modal fade" id="addWaterBillModal" tabindex="-1" aria-labelledby="addWaterBillModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <form method="post" action="manager_fee_water.jsp">
        <div class="modal-header">
          <h5 class="modal-title" id="addWaterBillModalLabel">添加水费账单</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
        </div>
        <div class="modal-body">
          <input type="hidden" name="action" value="addWaterBill">
          <input type="hidden" name="house_id" id="modal_house_id">
          <div class="mb-3">
            <label class="form-label">房屋地址</label>
            <input type="text" class="form-control" id="modal_address" readonly>
          </div>
          <div class="mb-3">
            <label class="form-label">用水量（吨）</label>
            <input type="number" step="0.01" name="water_usage" class="form-control" required>
          </div>
          <div class="mb-3">
            <label class="form-label">账单月份</label>
            <input type="month" name="bill_month" class="form-control" required value="<%= new java.text.SimpleDateFormat("yyyy-MM").format(new java.util.Date()) %>">
          </div>
          <div class="mb-3">
            <label class="form-label">备注（可选）</label>
            <input type="text" name="remark" class="form-control" placeholder="例如：抄表读数">
          </div>
          <div class="alert alert-info">
            当前水费单价：<strong>
            <%
              Object priceObj = session.getAttribute("water_unit_price");
              out.print(priceObj != null ? priceObj : "9.8");
            %>
          </strong> 元/吨（可在“水费设置”中修改）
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

<!-- 水费设置模态框 -->
<div class="modal fade" id="feeSettingModal" tabindex="-1" aria-labelledby="feeSettingModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title" id="feeSettingModalLabel">水费设置</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
      </div>
      <div class="modal-body">
        <%
          Object unitPriceObj = session.getAttribute("water_unit_price");
          Object alertObj = session.getAttribute("water_alert");
          if(unitPriceObj == null) unitPriceObj = "9.8";
          if(alertObj == null) alertObj = "20";
        %>
        <form method="post" action="manager_fee_water.jsp" class="row g-3">
          <div class="col-md-6">
            <label class="form-label">水费单价（元/吨）</label>
            <input type="number" step="0.01" name="unitPrice" class="form-control" value="<%= unitPriceObj %>">
          </div>
          <div class="col-md-6">
            <label class="form-label">水量余额提醒值（吨）</label>
            <input type="number" step="1" name="alertValue" class="form-control" value="<%= alertObj %>">
          </div>
          <div class="col-12">
            <button type="submit" name="saveSetting" class="btn btn-primary">提交</button>
            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</div>

<%
  // 处理设置提交
  if("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("saveSetting") != null) {
    String newPrice = request.getParameter("unitPrice");
    String newAlert = request.getParameter("alertValue");
    if(newPrice != null && !newPrice.isEmpty()) session.setAttribute("water_unit_price", newPrice);
    if(newAlert != null && !newAlert.isEmpty()) session.setAttribute("water_alert", newAlert);
    response.sendRedirect("manager_fee_water.jsp");
    return;
  }
%>

<%!
  // 辅助方法：保留原有查询参数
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
  var addModal = document.getElementById('addWaterBillModal');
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