<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, java.math.BigDecimal" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // ========== 处理 AJAX 支付请求 ==========
    String action = request.getParameter("action");
    if ("pay".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        response.setContentType("application/json");
        Map<String, Object> jsonResult = new HashMap<>();

        Integer userId = (Integer) session.getAttribute("userId");
        String username = (String) session.getAttribute("username");
        if (userId == null && username != null) {
            Map<String, Object> userInfo = DBUtil.getUserInfo(username);
            if (userInfo != null) {
                userId = (Integer) userInfo.get("id");
                session.setAttribute("userId", userId);
            }
        }
        if (userId == null) {
            jsonResult.put("success", false);
            jsonResult.put("message", "请先登录");
            out.print(new Gson().toJson(jsonResult));
            return;
        }

        String billType = request.getParameter("bill_type");
        String billIdStr = request.getParameter("bill_id");
        String paymentMethod = request.getParameter("payment_method");
        if (billType == null || billIdStr == null || paymentMethod == null) {
            jsonResult.put("success", false);
            jsonResult.put("message", "参数不完整");
            out.print(new Gson().toJson(jsonResult));
            return;
        }
        int billId = Integer.parseInt(billIdStr);

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        boolean success = false;
        String errorMsg = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            String paymentNo = "P" + new SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date()) + (int)(Math.random()*1000);

            // 统一处理所有类型账单：直接更新 payments 表状态
            ps = conn.prepareStatement("UPDATE payments SET status='paid', actual_amount=amount, payment_date=CURDATE(), payment_method=? WHERE id=? AND status='unpaid'");
            ps.setString(1, paymentMethod);
            ps.setInt(2, billId);
            int updated = ps.executeUpdate();
            success = (updated > 0);
            if (!success) errorMsg = "账单不存在或已支付";

            if (success) {
                conn.commit();
                jsonResult.put("success", true);
                jsonResult.put("message", "支付成功");
            } else {
                conn.rollback();
                jsonResult.put("success", false);
                jsonResult.put("message", errorMsg != null ? errorMsg : "支付失败");
            }
        } catch (Exception e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
            jsonResult.put("success", false);
            jsonResult.put("message", "系统错误");
        } finally {
            if (conn != null) try { conn.setAutoCommit(true); } catch (SQLException e) {}
            DBUtil.close(rs, ps, conn);
        }
        out.print(new Gson().toJson(jsonResult));
        return;
    }
%>
<jsp:include page="public_resident_header.jsp" />

<%
    // ========== 获取当前登录用户 ==========
    Integer userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    if (userId == null && username != null) {
        Map<String, Object> userInfo = DBUtil.getUserInfo(username);
        if (userInfo != null) {
            userId = (Integer) userInfo.get("id");
            session.setAttribute("userId", userId);
        }
    }
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // ========== 查询当前业主的所有房屋ID ==========
    List<Integer> houseIds = new ArrayList<>();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        String sql = "SELECT h.id FROM owner o INNER JOIN houses h ON o.id = h.owner_id WHERE o.user_id = ?";
        ps = conn.prepareStatement(sql);
        ps.setInt(1, userId);
        rs = ps.executeQuery();
        while (rs.next()) {
            houseIds.add(rs.getInt(1));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, ps, conn);
    }

    // ========== 查询待缴费项目（统一从 payments 表读取，并关联子表获取用量） ==========
    List<Map<String, Object>> unpaidList = new ArrayList<>();
    if (!houseIds.isEmpty()) {
        String placeholders = String.join(",", Collections.nCopies(houseIds.size(), "?"));
        conn = null;
        ps = null;
        rs = null;
        try {
            conn = DBUtil.getConnection();
            // 左连接 water_bill 和 electricity_bill 子表，获取用量
            String sql = "SELECT p.id, p.payment_type, p.amount, p.period_start, p.period_end, " +
                    "h.building_no, h.unit_no, h.room_no, " +
                    "w.water_usage, e.electricity_usage " +
                    "FROM payments p " +
                    "JOIN houses h ON p.house_id = h.id " +
                    "LEFT JOIN water_bill w ON p.water_bill_id = w.id " +
                    "LEFT JOIN electricity_bill e ON p.electricity_bill_id = e.id " +
                    "WHERE p.house_id IN (" + placeholders + ") AND p.status='unpaid'";
            ps = conn.prepareStatement(sql);
            for (int i = 0; i < houseIds.size(); i++) {
                ps.setInt(i + 1, houseIds.get(i));
            }
            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                item.put("bill_id", rs.getInt("id"));
                String payType = rs.getString("payment_type");
                item.put("bill_type", payType);

                // 费用类型中文名
                String typeName = "";
                if ("property".equals(payType)) typeName = "物业费";
                else if ("water".equals(payType)) typeName = "水费";
                else if ("electricity".equals(payType)) typeName = "电费";
                else if ("maintenance".equals(payType)) typeName = "维修费";
                else if ("parking".equals(payType)) typeName = "停车费";
                else typeName = payType;
                item.put("type_name", typeName);

                item.put("amount", rs.getDouble("amount"));
                item.put("period_start", rs.getDate("period_start"));
                item.put("period_end", rs.getDate("period_end"));

                // 房屋地址拼接
                String building = rs.getString("building_no");
                String unit = rs.getString("unit_no");
                String room = rs.getString("room_no");
                String fullRoom = building + (unit != null && !unit.isEmpty() ? unit + "单元" : "") + room + "室";
                item.put("address", fullRoom);

                // 处理用量：水费显示用水量（吨），电费显示用电量（度），其他显示 "-"
                String usageDisplay = "-";
                if ("water".equals(payType)) {
                    Object usageObj = rs.getObject("water_usage");
                    if (usageObj != null) {
                        usageDisplay = new BigDecimal(usageObj.toString()).toPlainString() + " 吨";
                    }
                } else if ("electricity".equals(payType)) {
                    Object usageObj = rs.getObject("electricity_usage");
                    if (usageObj != null) {
                        usageDisplay = new BigDecimal(usageObj.toString()).toPlainString() + " 度";
                    }
                }
                item.put("usage_display", usageDisplay);
                unpaidList.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
    }

    // ========== 查询缴费历史（已支付的 payments 记录，用量不显示，保持原样） ==========
    List<Map<String, Object>> paidList = new ArrayList<>();
    if (!houseIds.isEmpty()) {
        String placeholders = String.join(",", Collections.nCopies(houseIds.size(), "?"));
        conn = null;
        ps = null;
        rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT p.payment_no, p.payment_type, p.amount, p.payment_date, p.period_start, p.period_end, " +
                    "h.building_no, h.unit_no, h.room_no " +
                    "FROM payments p JOIN houses h ON p.house_id = h.id " +
                    "WHERE p.house_id IN (" + placeholders + ") AND p.status='paid' " +
                    "ORDER BY p.payment_date DESC";
            ps = conn.prepareStatement(sql);
            for (int i = 0; i < houseIds.size(); i++) {
                ps.setInt(i + 1, houseIds.get(i));
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                item.put("payment_no", rs.getString("payment_no"));
                String type = rs.getString("payment_type");
                String typeName = "物业费";
                if ("water".equals(type)) typeName = "水费";
                else if ("electricity".equals(type)) typeName = "电费";
                else if ("maintenance".equals(type)) typeName = "维修费";
                else if ("parking".equals(type)) typeName = "停车费";
                else typeName = type;
                item.put("type_name", typeName);
                item.put("amount", rs.getDouble("amount"));
                item.put("payment_date", rs.getDate("payment_date"));
                item.put("period_start", rs.getDate("period_start"));
                item.put("period_end", rs.getDate("period_end"));
                String building = rs.getString("building_no");
                String unit = rs.getString("unit_no");
                String room = rs.getString("room_no");
                String fullRoom = building + (unit != null && !unit.isEmpty() ? unit + "单元" : "") + room + "室";
                item.put("address", fullRoom);
                paidList.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>在线缴费</title>
</head>
<body>
<div class="container-fluid">
    <div class="row">
        <div class="col-12">
            <div class="page-title-box d-flex align-items-center justify-content-between">
                <h4 class="mb-0">在线缴费</h4>
                <div class="page-title-right">
                    <ol class="breadcrumb m-0">
                        <li class="breadcrumb-item"><a href="resident_home.jsp">首页</a></li>
                        <li class="breadcrumb-item active">在线缴费</li>
                    </ol>
                </div>
            </div>
        </div>
    </div>

    <!-- 待缴费项目卡片 -->
    <div class="row">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h5>待缴费用</h5>
                </div>
                <div class="card-body">
                    <% if (houseIds.isEmpty()) { %>
                    <div class="alert alert-warning">您尚未绑定房屋，请联系物业办理入住登记。</div>
                    <% } else if (unpaidList.isEmpty()) { %>
                    <div class="alert alert-info">暂无待缴费项目</div>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover mb-0">
                            <thead>
                            <tr>
                                <th>房屋地址</th>
                                <th>费用类型</th>
                                <th>账单周期</th>
                                <th>用量</th>
                                <th>金额(元)</th>
                                <th>状态</th>
                                <th>操作</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% for (Map<String, Object> bill : unpaidList) { %>
                            <tr>
                                <td><%= bill.get("address") %></td>
                                <td><%= bill.get("type_name") %></td>
                                <td><%= bill.get("period_start") %> 至 <%= bill.get("period_end") %></td>
                                <td><%= bill.get("usage_display") %></td>
                                <td>¥ <%= String.format("%.2f", bill.get("amount")) %></td>
                                <td><span class="badge bg-warning">未缴费</span></td>
                                <td>
                                    <button type="button" class="btn btn-sm btn-primary pay-btn"
                                            data-bill-id="<%= bill.get("bill_id") %>"
                                            data-bill-type="<%= bill.get("bill_type") %>"
                                            data-bs-toggle="modal" data-bs-target="#payModal">立即缴费</button>
                                </td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <!-- 缴费历史卡片 -->
    <div class="row">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h5>缴费历史</h5>
                </div>
                <div class="card-body">
                    <% if (paidList.isEmpty()) { %>
                    <div class="alert alert-info">暂无缴费记录</div>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover mb-0">
                            <thead>
                            <tr>
                                <th>支付单号</th>
                                <th>房屋地址</th>
                                <th>费用类型</th>
                                <th>账单周期</th>
                                <th>金额(元)</th>
                                <th>支付日期</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% for (Map<String, Object> record : paidList) { %>
                            <tr>
                                <td><%= record.get("payment_no") %></td>
                                <td><%= record.get("address") %></td>
                                <td><%= record.get("type_name") %></td>
                                <td><%= record.get("period_start") %> 至 <%= record.get("period_end") %></td>
                                <td>¥ <%= String.format("%.2f", record.get("amount")) %></td>
                                <td><%= record.get("payment_date") %></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 缴费确认模态框 -->
<div class="modal fade" id="payModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">确认缴费</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" id="modal_bill_id">
                <input type="hidden" id="modal_bill_type">
                <p>请选择支付方式：</p>
                <div class="form-check">
                    <input class="form-check-input" type="radio" name="payment_method" id="payWechat" value="微信支付" checked>
                    <label class="form-check-label" for="payWechat">微信支付</label>
                </div>
                <div class="form-check">
                    <input class="form-check-input" type="radio" name="payment_method" id="payAlipay" value="支付宝">
                    <label class="form-check-label" for="payAlipay">支付宝</label>
                </div>
                <div class="form-check">
                    <input class="form-check-input" type="radio" name="payment_method" id="payCard" value="银行卡">
                    <label class="form-check-label" for="payCard">银行卡</label>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn btn-primary" id="confirmPayBtn">确认支付</button>
            </div>
        </div>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    $(document).ready(function() {
        $('.pay-btn').click(function() {
            $('#modal_bill_id').val($(this).data('bill-id'));
            $('#modal_bill_type').val($(this).data('bill-type'));
        });

        $('#confirmPayBtn').click(function() {
            var billId = $('#modal_bill_id').val();
            var billType = $('#modal_bill_type').val();
            var paymentMethod = $('input[name="payment_method"]:checked').val();
            if (!billId || !billType || !paymentMethod) {
                alert('请选择支付方式');
                return;
            }
            $(this).prop('disabled', true).text('支付中...');
            $.ajax({
                url: 'resident_fee_payment.jsp',
                type: 'POST',
                data: {
                    action: 'pay',
                    bill_id: billId,
                    bill_type: billType,
                    payment_method: paymentMethod
                },
                dataType: 'json',
                success: function(response) {
                    alert(response.message);
                    if (response.success) {
                        $('#payModal').modal('hide');
                        location.reload();
                    }
                },
                error: function() {
                    alert('请求失败，请检查网络');
                },
                complete: function() {
                    $('#confirmPayBtn').prop('disabled', false).text('确认支付');
                }
            });
        });
    });
</script>

<jsp:include page="public_resident_footer.jsp" />