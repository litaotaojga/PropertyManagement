<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, com.gzsz.util.DBUtil" %>
<%
    // 强制设置请求编码
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");
%>
<%@ include file="public_resident_header.jsp" %>

<%
    // 注意：username 已在 header 中定义，这里不再重复定义
    // 获取当前登录用户ID
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        Map<String, Object> userInfo = DBUtil.getUserInfo(username);
        if (userInfo != null && userInfo.get("id") != null) {
            userId = (Integer) userInfo.get("id");
            session.setAttribute("userId", userId);
        }
    }
    if (userId == null) {
        out.println("<script>alert('无法获取用户信息，请重新登录'); location.href='login.jsp';</script>");
        return;
    }

    // 处理个人信息更新
    String action = request.getParameter("action");
    String message = null;
    String messageType = null;
    if ("update".equals(action) && "POST".equalsIgnoreCase(request.getMethod())) {
        String phoneParam = request.getParameter("phone");
        String nameParam = request.getParameter("name");
        String addressParam = request.getParameter("address");
        String emailParam = request.getParameter("email");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 更新 users 表手机号
            String sqlUser = "UPDATE users SET phone = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sqlUser);
            pstmt.setString(1, phoneParam);
            pstmt.setInt(2, userId);
            pstmt.executeUpdate();
            pstmt.close();

            // 更新 owner 表
            String sqlOwner = "UPDATE owner SET name = ?, phone = ?, address = ?, email = ? WHERE user_id = ?";
            pstmt = conn.prepareStatement(sqlOwner);
            pstmt.setString(1, nameParam);
            pstmt.setString(2, phoneParam);
            pstmt.setString(3, addressParam);
            pstmt.setString(4, emailParam);
            pstmt.setInt(5, userId);
            pstmt.executeUpdate();

            conn.commit();

            // 更新 session 中的手机号
            session.setAttribute("phone", phoneParam);
            if (session.getAttribute("residentName") != null) {
                session.setAttribute("residentName", nameParam);
            }

            message = "个人信息更新成功！";
            messageType = "success";
        } catch (SQLException e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            message = "更新失败：" + e.getMessage();
            messageType = "danger";
        } finally {
            DBUtil.close(null, pstmt, conn);
        }
    }

    // 处理密码修改（从 ChangePasswordServlet 重定向回来）
    String pwdSuccess = request.getParameter("pwd_success");
    if ("1".equals(pwdSuccess)) {
        message = "密码修改成功，下次登录请使用新密码。";
        messageType = "success";
    } else if ("0".equals(pwdSuccess)) {
        String errorMsg = request.getParameter("error_msg");
        if (errorMsg != null && !errorMsg.isEmpty()) {
            message = "密码修改失败：" + java.net.URLDecoder.decode(errorMsg, "UTF-8");
        } else {
            message = "密码修改失败，请重试。";
        }
        messageType = "danger";
    }

    // 查询用户详细信息
    Map<String, Object> user = null;
    Map<String, Object> owner = null;
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();

        // 查询 users
        String sqlUser = "SELECT id, username, phone, role, status, create_time FROM users WHERE id = ?";
        pstmt = conn.prepareStatement(sqlUser);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            user = new HashMap<>();
            user.put("id", rs.getInt("id"));
            user.put("username", rs.getString("username"));
            user.put("phone", rs.getString("phone"));
            user.put("role", rs.getInt("role"));
            user.put("status", rs.getInt("status"));
            user.put("createTime", rs.getTimestamp("create_time"));
        }
        rs.close();
        pstmt.close();

        // 查询 owner
        String sqlOwner = "SELECT * FROM owner WHERE user_id = ?";
        pstmt = conn.prepareStatement(sqlOwner);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            owner = new HashMap<>();
            owner.put("id", rs.getInt("id"));
            owner.put("name", rs.getString("name"));
            owner.put("phone", rs.getString("phone"));
            owner.put("address", rs.getString("address"));
            owner.put("email", rs.getString("email"));
            owner.put("id_card", rs.getString("id_card"));
            owner.put("gender", rs.getInt("gender"));
            owner.put("age", rs.getInt("age"));
            owner.put("room_number", rs.getString("room_number"));
            owner.put("building_number", rs.getString("building_number"));
            owner.put("area", rs.getDouble("area"));
            owner.put("purchase_date", rs.getDate("purchase_date"));
            owner.put("status", rs.getInt("status"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    // 设置默认值
    String displayName = (owner != null && owner.get("name") != null) ? (String) owner.get("name") : username;
    String displayPhone = (user != null && user.get("phone") != null) ? (String) user.get("phone") : "";
    String displayAddress = (owner != null && owner.get("address") != null) ? (String) owner.get("address") : "";
    String displayEmail = (owner != null && owner.get("email") != null) ? (String) owner.get("email") : "";
%>

<div class="container-fluid">
    <!-- 页面标题 -->
    <div class="row mb-4">
        <div class="col-12">
            <div class="d-flex align-items-center">
                <div class="me-3">
                    <i class='bx bx-user-circle' style="font-size: 2.5rem; color: #0d6efd;"></i>
                </div>
                <div>
                    <h3 class="mb-1">个人资料</h3>
                    <p class="text-muted mb-0">查看和修改您的个人信息</p>
                </div>
            </div>
        </div>
    </div>

    <!-- 消息提示 -->
    <% if (message != null) { %>
    <div class="alert alert-<%= messageType %> alert-dismissible fade show" role="alert">
        <i class='bx <%= messageType.equals("success") ? "bx-check-circle" : "bx-error-circle" %> me-2'></i>
        <%= message %>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
    <% } %>

    <div class="row">
        <!-- 左侧：基本信息表单 -->
        <div class="col-lg-6">
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3">
                    <h5 class="mb-0">
                        <i class='bx bx-edit-alt me-2 text-primary'></i>编辑资料
                    </h5>
                </div>
                <div class="card-body">
                    <form method="post" action="resident_profile.jsp" class="row g-4" accept-charset="UTF-8">
                        <input type="hidden" name="action" value="update">

                        <div class="col-md-12">
                            <label for="username" class="form-label fw-semibold">用户名</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-user'></i></span>
                                <input type="text" class="form-control" id="username" value="<%= username %>" disabled>
                            </div>
                            <div class="form-text">用户名不可修改</div>
                        </div>

                        <div class="col-md-12">
                            <label for="name" class="form-label fw-semibold">真实姓名</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-id-card'></i></span>
                                <input type="text" class="form-control" id="name" name="name" value="<%= displayName %>">
                            </div>
                        </div>

                        <div class="col-md-12">
                            <label for="phone" class="form-label fw-semibold">手机号码</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-phone'></i></span>
                                <input type="tel" class="form-control" id="phone" name="phone" value="<%= displayPhone %>" required>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <label for="email" class="form-label fw-semibold">电子邮箱</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-envelope'></i></span>
                                <input type="email" class="form-control" id="email" name="email" value="<%= displayEmail %>">
                            </div>
                        </div>

                        <div class="col-md-12">
                            <label for="address" class="form-label fw-semibold">家庭地址</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-map'></i></span>
                                <input type="text" class="form-control" id="address" name="address" value="<%= displayAddress %>">
                            </div>
                        </div>

                        <div class="col-12">
                            <button type="submit" class="btn btn-primary px-4">
                                <i class='bx bx-save me-2'></i>保存修改
                            </button>
                            <button type="reset" class="btn btn-outline-secondary px-4 ms-2">
                                <i class='bx bx-reset me-2'></i>重置
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <!-- 右侧：详细信息卡片（只读） -->
        <div class="col-lg-6">
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3">
                    <h5 class="mb-0">
                        <i class='bx bx-info-circle me-2 text-primary'></i>详细信息
                    </h5>
                </div>
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">账号状态</small>
                                <p class="mb-0 fw-semibold">
                                    <%= (user != null && (Integer)user.get("status") == 1) ? "正常" : "禁用" %>
                                </p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">注册时间</small>
                                <p class="mb-0 fw-semibold">
                                    <%= (user != null && user.get("createTime") != null) ? new java.text.SimpleDateFormat("yyyy-MM-dd").format(user.get("createTime")) : "-" %>
                                </p>
                            </div>
                        </div>
                        <% if (owner != null) { %>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">身份证号</small>
                                <p class="mb-0 fw-semibold"><%= owner.get("id_card") != null ? owner.get("id_card") : "未填写" %></p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">性别</small>
                                <p class="mb-0 fw-semibold">
                                    <%
                                        Integer gender = (Integer) owner.get("gender");
                                        if (gender != null) {
                                            if (gender == 1) out.print("男");
                                            else if (gender == 2) out.print("女");
                                            else out.print("未知");
                                        } else {
                                            out.print("未填写");
                                        }
                                    %>
                                </p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">楼栋号</small>
                                <p class="mb-0 fw-semibold"><%= owner.get("building_number") != null ? owner.get("building_number") : "未填写" %></p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">房间号</small>
                                <p class="mb-0 fw-semibold"><%= owner.get("room_number") != null ? owner.get("room_number") : "未填写" %></p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">房屋面积</small>
                                <p class="mb-0 fw-semibold"><%= owner.get("area") != null ? String.format("%.2f", owner.get("area")) + " ㎡" : "未填写" %></p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">购买日期</small>
                                <p class="mb-0 fw-semibold"><%= owner.get("purchase_date") != null ? owner.get("purchase_date") : "未填写" %></p>
                            </div>
                        </div>
                        <% } else { %>
                        <div class="col-12">
                            <div class="alert alert-info">
                                <i class='bx bx-info-circle me-2'></i> 您尚未完善业主信息，请与物业联系补充。
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>
                <div class="card-footer bg-white text-end py-3">
                    <button type="button" class="btn btn-outline-warning" data-bs-toggle="modal" data-bs-target="#changePasswordModal">
                        <i class='bx bx-lock-alt me-2'></i>修改密码
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 修改密码模态框（美化版） -->
<div class="modal fade" id="changePasswordModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-gradient-primary text-white" style="background: linear-gradient(135deg, #0d6efd, #0b5ed7);">
                <div class="d-flex align-items-center">
                    <i class='bx bx-lock-alt fs-4 me-2'></i>
                    <h5 class="modal-title">修改密码</h5>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/ChangePasswordServlet" accept-charset="UTF-8">
                <div class="modal-body p-4">
                    <div class="mb-4">
                        <label for="oldPassword" class="form-label fw-semibold">当前密码</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class='bx bx-key text-secondary'></i>
                            </span>
                            <input type="password" class="form-control border-start-0 ps-0" id="oldPassword" name="oldPassword"
                                   placeholder="请输入当前密码" required>
                        </div>
                    </div>
                    <div class="mb-4">
                        <label for="newPassword" class="form-label fw-semibold">新密码</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class='bx bx-lock-open-alt text-secondary'></i>
                            </span>
                            <input type="password" class="form-control border-start-0 ps-0" id="newPassword" name="newPassword"
                                   placeholder="至少6位，字母数字组合" required>
                        </div>
                        <div class="form-text" id="passwordStrength"></div>
                    </div>
                    <div class="mb-4">
                        <label for="confirmPassword" class="form-label fw-semibold">确认新密码</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class='bx bx-check-circle text-secondary'></i>
                            </span>
                            <input type="password" class="form-control border-start-0 ps-0" id="confirmPassword"
                                   placeholder="请再次输入新密码" required>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light justify-content-between p-3">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
                        <i class='bx bx-x-circle me-1'></i>取消
                    </button>
                    <button type="submit" class="btn btn-primary" onclick="return validatePasswords()">
                        <i class='bx bx-save me-1'></i>保存
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function validatePasswords() {
        var oldPwd = document.getElementById('oldPassword').value;
        var newPwd = document.getElementById('newPassword').value;
        var confirmPwd = document.getElementById('confirmPassword').value;

        if (!oldPwd || !newPwd || !confirmPwd) {
            alert('请填写完整信息');
            return false;
        }
        if (newPwd !== confirmPwd) {
            alert('两次输入的新密码不一致');
            return false;
        }
        if (newPwd.length < 6) {
            alert('新密码长度至少6位');
            return false;
        }
        return true;
    }

    // 密码强度提示
    document.getElementById('newPassword').addEventListener('input', function() {
        var pwd = this.value;
        var strengthDiv = document.getElementById('passwordStrength');
        if (pwd.length === 0) {
            strengthDiv.innerHTML = '';
            return;
        }
        var hasNumber = /\d/.test(pwd);
        var hasLetter = /[a-zA-Z]/.test(pwd);
        var hasSpecial = /[!@#$%^&*]/.test(pwd);
        var lengthOk = pwd.length >= 6;
        var score = (lengthOk ? 1 : 0) + (hasNumber ? 1 : 0) + (hasLetter ? 1 : 0) + (hasSpecial ? 1 : 0);
        if (score >= 3 && pwd.length >= 8) {
            strengthDiv.innerHTML = '<span class="text-success"><i class="bx bx-check-circle"></i> 强密码</span>';
        } else if (score >= 2 && pwd.length >= 6) {
            strengthDiv.innerHTML = '<span class="text-warning"><i class="bx bx-info-circle"></i> 中等强度</span>';
        } else {
            strengthDiv.innerHTML = '<span class="text-danger"><i class="bx bx-error-circle"></i> 弱密码（建议包含数字和字母）</span>';
        }
    });
</script>

<%@ include file="public_resident_footer.jsp" %>