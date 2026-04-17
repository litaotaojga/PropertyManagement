<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, com.gzsz.util.DBUtil" %>
<%
    // 强制设置请求编码
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");
%>
<%@ include file="public_admin_header.jsp" %>

<%
    // 注意：username 已在 header 中定义，直接使用
    // 获取当前登录用户ID（session 中可能已有，若没有则从数据库获取）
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
        String emailParam = request.getParameter("email");
        String addressParam = request.getParameter("address");

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE users SET phone = ?, email = ?, address = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, phoneParam);
            pstmt.setString(2, emailParam);
            pstmt.setString(3, addressParam);
            pstmt.setInt(4, userId);
            int rows = pstmt.executeUpdate();
            if (rows > 0) {
                session.setAttribute("phone", phoneParam);
                // 可选：将 email 和 address 存入 session
                session.setAttribute("email", emailParam);
                session.setAttribute("address", addressParam);
                message = "个人信息更新成功！";
                messageType = "success";
            } else {
                message = "更新失败，请稍后重试。";
                messageType = "danger";
            }
        } catch (SQLException e) {
            e.printStackTrace();
            message = "数据库错误：" + e.getMessage();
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

    // 查询用户详细信息（包括新字段）
    Map<String, Object> user = null;
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        String sqlUser = "SELECT id, username, phone, email, address, role, status, create_time FROM users WHERE id = ?";
        pstmt = conn.prepareStatement(sqlUser);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            user = new HashMap<>();
            user.put("id", rs.getInt("id"));
            user.put("username", rs.getString("username"));
            user.put("phone", rs.getString("phone"));
            user.put("email", rs.getString("email"));
            user.put("address", rs.getString("address"));
            user.put("role", rs.getInt("role"));
            user.put("status", rs.getInt("status"));
            user.put("createTime", rs.getTimestamp("create_time"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    String displayPhone = (user != null && user.get("phone") != null) ? (String) user.get("phone") : "";
    String displayEmail = (user != null && user.get("email") != null) ? (String) user.get("email") : "";
    String displayAddress = (user != null && user.get("address") != null) ? (String) user.get("address") : "";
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
                    <form method="post" action="admin_profile.jsp" class="row g-4" accept-charset="UTF-8">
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
                                    <%= (user != null && user.get("createTime") != null) ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(user.get("createTime")) : "-" %>
                                </p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">角色</small>
                                <p class="mb-0 fw-semibold">系统管理员</p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">电子邮箱</small>
                                <p class="mb-0 fw-semibold"><%= displayEmail.isEmpty() ? "未填写" : displayEmail %></p>
                            </div>
                        </div>
                        <div class="col-12">
                            <div class="border-bottom pb-2 mb-2">
                                <small class="text-muted">家庭地址</small>
                                <p class="mb-0 fw-semibold"><%= displayAddress.isEmpty() ? "未填写" : displayAddress %></p>
                            </div>
                        </div>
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

<!-- 修改密码模态框（与住户端一致） -->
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
                            <input type="password" class="form-control border-start-0 ps-0" id="oldPassword" name="oldPassword" placeholder="请输入当前密码" required>
                        </div>
                    </div>
                    <div class="mb-4">
                        <label for="newPassword" class="form-label fw-semibold">新密码</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class='bx bx-lock-open-alt text-secondary'></i>
                            </span>
                            <input type="password" class="form-control border-start-0 ps-0" id="newPassword" name="newPassword" placeholder="至少6位，字母数字组合" required>
                        </div>
                        <div class="form-text" id="passwordStrength"></div>
                    </div>
                    <div class="mb-4">
                        <label for="confirmPassword" class="form-label fw-semibold">确认新密码</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0">
                                <i class='bx bx-check-circle text-secondary'></i>
                            </span>
                            <input type="password" class="form-control border-start-0 ps-0" id="confirmPassword" placeholder="请再次输入新密码" required>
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

<%@ include file="public_admin_footer.jsp" %>