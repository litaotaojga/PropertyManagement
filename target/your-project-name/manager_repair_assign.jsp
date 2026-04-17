<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, java.math.BigDecimal, com.gzsz.util.DBUtil" %>
<%@ include file="public_manager_header_new.jsp" %>

<%
    // 获取当前登录用户信息（已在 header 中定义 username 和 role）
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取报修ID参数
    String repairIdStr = request.getParameter("repairId");
    if (repairIdStr == null || repairIdStr.isEmpty()) {
        response.sendRedirect("manager_repair_list.jsp");
        return;
    }
    int repairId = Integer.parseInt(repairIdStr);

    // 处理表单提交
    String action = request.getParameter("action");
    if ("process".equals(action)) {
        String costStr = request.getParameter("cost");
        String feedback = request.getParameter("feedback");
        if (costStr != null && !costStr.isEmpty()) {
            try {
                BigDecimal cost = new BigDecimal(costStr);
                // 更新报修单状态为已完成
                String updateSql = "UPDATE repairs SET status = 'completed', completion_date = CURDATE(), cost = ?, feedback = ? WHERE id = ?";
                int rows = DBUtil.executeUpdate(updateSql, cost, feedback, repairId);
                if (rows > 0) {
                    response.sendRedirect("manager_repair_list.jsp?status=completed");
                    return;
                } else {
                    out.println("<div class='alert alert-danger'>处理失败，请重试。</div>");
                }
            } catch (NumberFormatException e) {
                out.println("<div class='alert alert-danger'>维修费用格式不正确。</div>");
            }
        } else {
            out.println("<div class='alert alert-danger'>维修费用不能为空。</div>");
        }
    }

    // 查询报修单详细信息
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    Map<String, Object> repair = null;

    try {
        conn = DBUtil.getConnection();
        String sql = "SELECT r.repair_no, r.title, r.description, r.status, " +
                "h.building_no, h.unit_no, h.room_no, u.phone " +
                "FROM repairs r " +
                "LEFT JOIN houses h ON r.house_id = h.id " +
                "LEFT JOIN users u ON r.report_by = u.id " +
                "WHERE r.id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, repairId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            repair = new HashMap<>();
            repair.put("repair_no", rs.getString("repair_no"));
            repair.put("title", rs.getString("title"));
            repair.put("description", rs.getString("description"));
            repair.put("status", rs.getString("status"));
            repair.put("building_no", rs.getString("building_no"));
            repair.put("unit_no", rs.getString("unit_no"));
            repair.put("room_no", rs.getString("room_no"));
            repair.put("phone", rs.getString("phone"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
        out.println("<div class='alert alert-danger'>数据库查询失败：" + e.getMessage() + "</div>");
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    if (repair == null) {
        out.println("<div class='alert alert-warning'>报修单不存在或已被删除。</div>");
        return;
    }

    // 如果报修单已经是已完成状态，提示并返回
    if ("completed".equals(repair.get("status"))) {
        out.println("<script>alert('该报修单已处理完成，不能重复处理。'); window.location.href='manager_repair_list.jsp';</script>");
        return;
    }
%>

<div class="row">
    <div class="col-12">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">处理报修</h5>
                <div class="ms-auto">
                    <a href="manager_repair_list.jsp" class="btn btn-sm btn-secondary">
                        <i class='bx bx-arrow-back'></i> 返回列表
                    </a>
                </div>
            </div>
            <div class="card-body">
                <!-- 处理表单 -->
                <form method="post" action="manager_repair_assign.jsp" class="needs-validation" novalidate>
                    <input type="hidden" name="action" value="process">
                    <input type="hidden" name="repairId" value="<%= repairId %>">

                    <div class="row">
                        <div class="col-md-6">
                            <table class="table table-bordered">
                                <tr>
                                    <th style="width: 40%;">报修单号</th>
                                    <td><%= repair.get("repair_no") %></td>
                                </tr>
                                <tr>
                                    <th>楼宇号</th>
                                    <td><%= repair.get("building_no") %></td>
                                </tr>
                                <tr>
                                    <th>单元号</th>
                                    <td><%= repair.get("unit_no") %></td>
                                </tr>
                                <tr>
                                    <th>房间号</th>
                                    <td><%= repair.get("room_no") %></td>
                                </tr>
                                <tr>
                                    <th>联系手机</th>
                                    <td><%= repair.get("phone") != null ? repair.get("phone") : "无" %></td>
                                </tr>
                                <tr>
                                    <th>维修类型</th>
                                    <td><%= repair.get("title") %></td>
                                </tr>
                                <tr>
                                    <th>问题描述</th>
                                    <td><%= repair.get("description") != null ? repair.get("description") : "无" %></td>
                                </tr>
                            </table>
                        </div>
                        <div class="col-md-6">
                            <div class="alert alert-warning d-flex align-items-center" role="alert">
                                <i class='bx bx-error-circle fs-4 me-2'></i>
                                <div>
                                    <strong>提示：</strong> 请确认维修已完成，并填写维修费用。确认后将标记为“已完成”。
                                </div>
                            </div>
                            <div class="mb-3">
                                <label for="cost" class="form-label">维修费用 <span class="text-danger">*</span></label>
                                <div class="input-group">
                                    <span class="input-group-text">¥</span>
                                    <input type="number" step="0.01" min="0" class="form-control" id="cost" name="cost" required placeholder="请输入维修费用">
                                    <div class="invalid-feedback">请输入维修费用。</div>
                                </div>
                            </div>
                            <div class="mb-3">
                                <label for="feedback" class="form-label">处理反馈（可选）</label>
                                <textarea class="form-control" id="feedback" name="feedback" rows="3" placeholder="请输入处理情况或备注"></textarea>
                            </div>
                            <div class="d-flex justify-content-end">
                                <button type="button" class="btn btn-secondary me-2" onclick="window.location.href='manager_repair_list.jsp'">取消</button>
                                <button type="submit" class="btn btn-primary" onclick="return confirm('是否确认处理此单？此操作不可撤销。')">
                                    <i class='bx bx-check-circle'></i> 确认处理
                                </button>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    // 前端表单验证（Bootstrap 风格）
    (function() {
        'use strict';
        var forms = document.querySelectorAll('.needs-validation');
        Array.prototype.slice.call(forms).forEach(function(form) {
            form.addEventListener('submit', function(event) {
                if (!form.checkValidity()) {
                    event.preventDefault();
                    event.stopPropagation();
                }
                form.classList.add('was-validated');
            }, false);
        });
    })();
</script>

<%@ include file="public_manager_footer.jsp" %>