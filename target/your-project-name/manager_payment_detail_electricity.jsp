<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@include file="public_manager_header.jsp"%>
<html>
<head>
    <title>缴费明细 - 理性物业</title>
</head>
<body>
<div class="page-wrapper">
    <div class="page-content">
        <div class="container-fluid">
            <div class="card radius-10">
                <div class="card-header">
                    <h5 class="mb-0">
                        <c:choose>
                            <c:when test="${param.type == 'electricity'}">电费缴费明细</c:when>
                            <c:otherwise>水费缴费明细</c:otherwise>
                        </c:choose>
                    </h5>
                </div>
                <div class="card-body">
                    <%
                        String houseIdStr = request.getParameter("houseId");
                        String type = request.getParameter("type"); // water 或 electricity
                        if (houseIdStr == null || houseIdStr.isEmpty()) {
                            out.print("<div class='alert alert-warning'>未指定房屋ID</div>");
                        } else {
                            int houseId = Integer.parseInt(houseIdStr);
                            List<Map<String, Object>> paymentList = new ArrayList<>();
                            Connection conn = null;
                            PreparedStatement ps = null;
                            ResultSet rs = null;
                            try {
                                conn = DBUtil.getConnection();
                                String sql = "";
                                if ("electricity".equals(type)) {
                                    // 电费明细：关联 electricity_bill
                                    sql =
                                            "SELECT " +
                                                    "  o.name AS owner_name, " +
                                                    "  h.building_no, " +
                                                    "  h.unit_no, " +
                                                    "  h.room_no, " +
                                                    "  eb.electricity_usage AS usage_amount, " +
                                                    "  p.amount AS payment_amount, " +
                                                    "  p.payment_method, " +
                                                    "  p.payment_date " +
                                                    "FROM payments p " +
                                                    "LEFT JOIN electricity_bill eb ON p.electricity_bill_id = eb.id " +
                                                    "LEFT JOIN houses h ON p.house_id = h.id " +
                                                    "LEFT JOIN owner o ON h.owner_id = o.id " +
                                                    "WHERE p.house_id = ? AND p.payment_type = 'electricity' AND p.status = 'paid' " +
                                                    "ORDER BY p.payment_date DESC";
                                } else {
                                    // 默认水费明细
                                    sql =
                                            "SELECT " +
                                                    "  o.name AS owner_name, " +
                                                    "  h.building_no, " +
                                                    "  h.unit_no, " +
                                                    "  h.room_no, " +
                                                    "  wb.water_usage AS usage_amount, " +
                                                    "  p.amount AS payment_amount, " +
                                                    "  p.payment_method, " +
                                                    "  p.payment_date " +
                                                    "FROM payments p " +
                                                    "LEFT JOIN water_bill wb ON p.water_bill_id = wb.id " +
                                                    "LEFT JOIN houses h ON p.house_id = h.id " +
                                                    "LEFT JOIN owner o ON h.owner_id = o.id " +
                                                    "WHERE p.house_id = ? AND p.payment_type = 'water' AND p.status = 'paid' " +
                                                    "ORDER BY p.payment_date DESC";
                                }
                                ps = conn.prepareStatement(sql);
                                ps.setInt(1, houseId);
                                rs = ps.executeQuery();
                                while (rs.next()) {
                                    Map<String, Object> row = new HashMap<>();
                                    row.put("owner_name", rs.getString("owner_name") != null ? rs.getString("owner_name") : "--");
                                    row.put("building_no", rs.getString("building_no"));
                                    row.put("unit_no", rs.getString("unit_no"));
                                    row.put("room_no", rs.getString("room_no"));
                                    row.put("usage_amount", rs.getBigDecimal("usage_amount"));
                                    row.put("payment_amount", rs.getBigDecimal("payment_amount"));
                                    row.put("payment_method", rs.getString("payment_method"));
                                    row.put("payment_date", rs.getDate("payment_date"));
                                    paymentList.add(row);
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            } finally {
                                DBUtil.close(rs, ps, conn);
                            }
                            request.setAttribute("paymentList", paymentList);
                            request.setAttribute("feeType", type);
                        }
                    %>

                    <c:if test="${not empty paymentList}">
                        <div class="table-responsive">
                            <table class="table table-striped table-bordered">
                                <thead>
                                <tr>
                                    <th>业主姓名</th>
                                    <th>楼栋号</th>
                                    <th>单元号</th>
                                    <th>房间号</th>
                                    <th>
                                        <c:choose>
                                            <c:when test="${feeType == 'electricity'}">用电量（度）</c:when>
                                            <c:otherwise>用水量（吨）</c:otherwise>
                                        </c:choose>
                                    </th>
                                    <th>缴费金额（元）</th>
                                    <th>支付方式</th>
                                    <th>缴费时间</th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach var="pay" items="${paymentList}">
                                    <tr>
                                        <td>${pay.owner_name}</td>
                                        <td>${pay.building_no}</td>
                                        <td>${pay.unit_no}</td>
                                        <td>${pay.room_no}</td>
                                        <td><fmt:formatNumber value="${pay.usage_amount}" pattern="#,##0.00"/></td>
                                        <td><fmt:formatNumber value="${pay.payment_amount}" pattern="#,##0.00"/></td>
                                        <td>${pay.payment_method}</td>
                                        <td><fmt:formatDate value="${pay.payment_date}" pattern="yyyy-MM-dd"/></td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:if>
                    <c:if test="${empty paymentList}">
                        <div class="alert alert-info text-center">暂无缴费记录</div>
                    </c:if>

                    <div class="mt-3">
                        <a href="javascript:history.back()" class="btn btn-secondary">返回</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>