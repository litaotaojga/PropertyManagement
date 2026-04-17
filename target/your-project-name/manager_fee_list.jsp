<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.gzsz.util.DBUtil, java.sql.*" %>
<%
    Integer communityId = (Integer) session.getAttribute("communityId");
    if (communityId == null) {
        response.sendRedirect("manager_home.jsp");
        return;
    }
    // 查询该小区下所有待缴账单
    List<Map<String, Object>> payments = new ArrayList<>();
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        String sql = "SELECT p.*, h.building_no, h.room_no, o.name as owner_name " +
                "FROM payments p " +
                "JOIN houses h ON p.house_id = h.id " +
                "LEFT JOIN owner o ON h.owner_id = o.id " +
                "WHERE h.community_id = ? AND p.status = 'unpaid' " +
                "ORDER BY p.create_time DESC";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, communityId);
        rs = pstmt.executeQuery();
        while (rs.next()) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", rs.getInt("id"));
            map.put("paymentNo", rs.getString("payment_no"));
            map.put("paymentType", rs.getString("payment_type"));
            map.put("amount", rs.getBigDecimal("amount"));
            map.put("periodStart", rs.getDate("period_start"));
            map.put("periodEnd", rs.getDate("period_end"));
            map.put("buildingNo", rs.getString("building_no"));
            map.put("roomNo", rs.getString("room_no"));
            map.put("ownerName", rs.getString("owner_name"));
            map.put("createTime", rs.getTimestamp("create_time"));
            payments.add(map);
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }
    request.setAttribute("payments", payments);
%>
<%@ include file="public_manager_header_new.jsp" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-6">
            <h4>待缴费账单列表</h4>
        </div>
        <div class="col-md-6 text-end">
            <a href="manager_fee_collect.jsp" class="btn btn-primary">
                <i class="bx bx-plus"></i> 新增账单
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover">
                    <thead class="table-light">
                    <tr>
                        <th>单号</th>
                        <th>房屋</th>
                        <th>业主</th>
                        <th>费用类型</th>
                        <th>金额(元)</th>
                        <th>费用周期</th>
                        <th>生成时间</th>
                    </tr>
                    </thead>
                    <tbody>
                    <%
                        if (payments.isEmpty()) {
                    %>
                    <tr><td colspan="7" class="text-center">暂无待缴费账单</td></tr>
                    <%
                    } else {
                        for (Map<String, Object> p : payments) {
                    %>
                    <tr>
                        <td><%= p.get("paymentNo") %></td>
                        <td><%= p.get("buildingNo") %> <%= p.get("roomNo") %></td>
                        <td><%= p.get("ownerName") != null ? p.get("ownerName") : "未关联业主" %></td>
                        <td>
                            <%
                                String type = (String) p.get("paymentType");
                                if ("property".equals(type)) out.print("物业费");
                                else if ("water".equals(type)) out.print("水费");
                                else if ("electricity".equals(type)) out.print("电费");
                                else if ("maintenance".equals(type)) out.print("维修费");
                                else if ("parking".equals(type)) out.print("停车费");
                                else out.print(type);
                            %>
                        </td>
                        <td>¥<%= p.get("amount") %></td>
                        <td><%= p.get("periodStart") %> 至 <%= p.get("periodEnd") %></td>
                        <td><%= p.get("createTime") %></td>
                    </tr>
                    <%
                            }
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp" %>