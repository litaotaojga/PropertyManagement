<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, com.gzsz.util.DBUtil" %>
<%@ include file="public_resident_header.jsp" %>

<%
    // 解决 POST 请求中文乱码问题
    request.setCharacterEncoding("UTF-8");

    // 获取当前登录用户信息（已在 header 中定义 username 和 role）
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    int userId = -1;
    int houseId = -1;
    String buildingNo = "";
    String unitNo = "";
    String roomNo = "";

    try {
        conn = DBUtil.getConnection();

        // 1. 根据 username 获取用户 ID
        String sqlUser = "SELECT id FROM users WHERE username = ? AND status = 1";
        pstmt = conn.prepareStatement(sqlUser);
        pstmt.setString(1, username);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            userId = rs.getInt("id");
        }
        rs.close();
        pstmt.close();

        if (userId == -1) {
            out.println("<script>alert('用户信息异常，请重新登录。'); window.location.href='login.jsp';</script>");
            return;
        }

        // 2. 查询当前用户关联的房屋（假设一个用户只有一个房屋，取第一条）
        String sqlHouse = "SELECT h.id, h.building_no, h.unit_no, h.room_no " +
                "FROM houses h " +
                "JOIN owner o ON h.owner_id = o.id " +
                "WHERE o.user_id = ? LIMIT 1";
        pstmt = conn.prepareStatement(sqlHouse);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            houseId = rs.getInt("id");
            buildingNo = rs.getString("building_no");
            unitNo = rs.getString("unit_no");
            roomNo = rs.getString("room_no");
        }
        rs.close();
        pstmt.close();

        if (houseId == -1) {
            // 未关联房屋，提示并阻止报修
            out.println("<div class='alert alert-warning'>您尚未关联任何房屋，请联系物业管理员。</div>");
            return;
        }

    } catch (SQLException e) {
        e.printStackTrace();
        out.println("<div class='alert alert-danger'>数据库查询失败：" + e.getMessage() + "</div>");
        return;
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    // 处理表单提交
    String action = request.getParameter("action");
    if ("submit".equals(action)) {
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String priority = request.getParameter("priority");
        String images = request.getParameter("images");

        if (title == null || title.trim().isEmpty() || description == null || description.trim().isEmpty()) {
            out.println("<div class='alert alert-danger'>报修标题和问题描述不能为空。</div>");
        } else {
            // 生成报修单号：R + 年月日时分秒 + 3位随机数
            SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMddHHmmss");
            String timePart = sdf.format(new java.util.Date());
            int rand = (int)(Math.random() * 900) + 100; // 100-999
            String repairNo = "R" + timePart + rand;

            // 插入数据
            String insertSql = "INSERT INTO repairs (house_id, repair_no, title, description, images, status, priority, report_by, create_time) " +
                    "VALUES (?, ?, ?, ?, ?, 'pending', ?, ?, NOW())";
            int rows = DBUtil.executeUpdate(insertSql, houseId, repairNo, title, description, images, priority, userId);
            if (rows > 0) {
                // 提交成功后重定向回本页面，并带上 success 参数，用于显示模态框
                response.sendRedirect("resident_repair_request.jsp?success=1");
                return;
            } else {
                out.println("<div class='alert alert-danger'>提交失败，请稍后重试。</div>");
            }
        }
    }

    // 获取 success 参数，用于控制模态框显示
    String success = request.getParameter("success");
%>

<div class="row">
    <div class="col-12">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0">我要报修</h5>
                <div class="ms-auto">
                    <a href="resident_repair_history.jsp" class="btn btn-sm btn-secondary">
                        <i class='bx bx-list-ul'></i> 查看维修记录
                    </a>
                </div>
            </div>
            <div class="card-body">
                <!-- 房屋信息提示 -->
                <div class="alert alert-info d-flex align-items-center mb-3" role="alert">
                    <i class='bx bx-home fs-4 me-2'></i>
                    <div>
                        当前房屋：<strong><%= buildingNo %> <%= unitNo %> <%= roomNo %></strong>
                        （如房屋信息有误，请联系物业）
                    </div>
                </div>

                <!-- 报修表单 -->
                <form method="post" action="resident_repair_request.jsp" class="needs-validation" novalidate>
                    <input type="hidden" name="action" value="submit">

                    <div class="mb-3">
                        <label for="title" class="form-label">报修标题 <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="title" name="title" placeholder="例如：水龙头漏水" required maxlength="100">
                        <div class="invalid-feedback">请输入报修标题。</div>
                    </div>

                    <div class="mb-3">
                        <label for="description" class="form-label">问题描述 <span class="text-danger">*</span></label>
                        <textarea class="form-control" id="description" name="description" rows="4" placeholder="请详细描述故障情况，方便维修人员准备工具" required></textarea>
                        <div class="invalid-feedback">请输入问题描述。</div>
                    </div>

                    <div class="mb-3">
                        <label for="priority" class="form-label">优先级</label>
                        <select class="form-select" id="priority" name="priority">
                            <option value="low">低（不影响日常生活）</option>
                            <option value="normal" selected>普通（一般问题）</option>
                            <option value="urgent">紧急（严重影响生活）</option>
                        </select>
                        <div class="form-text">选择紧急程度，物业会优先处理紧急报修。</div>
                    </div>

                    <div class="mb-3">
                        <label for="images" class="form-label">图片URL（可选）</label>
                        <input type="url" class="form-control" id="images" name="images" placeholder="https://example.com/image.jpg">
                        <div class="form-text">可提供故障照片的在线链接（暂不支持直接上传）。</div>
                    </div>

                    <div class="d-flex justify-content-end">
                        <button type="reset" class="btn btn-secondary me-2">重置</button>
                        <button type="submit" class="btn btn-primary">提交报修</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- 成功提交提示模态框 -->
<div class="modal fade" id="successModal" tabindex="-1" aria-labelledby="successModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="successModalLabel">提交成功</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                已成功提交，等待物业处理。
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" data-bs-dismiss="modal">确定</button>
            </div>
        </div>
    </div>
</div>

<script>
    (function() {
        'use strict';
        // Bootstrap 表单验证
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

        // 检查 URL 参数是否包含 success=1，如果是则显示模态框并移除参数
        var urlParams = new URLSearchParams(window.location.search);
        if (urlParams.has('success') && urlParams.get('success') === '1') {
            var successModal = new bootstrap.Modal(document.getElementById('successModal'));
            successModal.show();
            // 移除 URL 中的 success 参数，防止刷新页面重复弹出
            if (history.replaceState) {
                var newUrl = window.location.protocol + "//" + window.location.host + window.location.pathname;
                history.replaceState(null, '', newUrl);
            }
        }
    })();
</script>

<%@ include file="public_resident_footer.jsp" %>