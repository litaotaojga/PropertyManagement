<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // 检查用户是否已登录
    String username = (String) session.getAttribute("username");
    if (username == null || username.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }
    Integer role = (Integer) session.getAttribute("role");
    if (role == null || role != 1) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 获取操作结果消息
    String message = (String) request.getAttribute("message");
    String messageType = (String) request.getAttribute("messageType");
%>

<!-- 直接包含完整的public_header.jsp -->
<jsp:include page="public_admin_header.jsp" />

<!-- 页面内容部分 -->
<div class="page-wrapper">
    <div class="page-content">
        <!-- 操作结果提示 -->
        <% if (message != null) { %>
        <div class="alert alert-<%= "success".equals(messageType) ? "success" : "danger" %> alert-dismissible fade show" role="alert">
            <%= message %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
        <% } %>

        <!--breadcrumb-->
        <div class="page-breadcrumb d-none d-sm-flex align-items-center mb-3">
            <div class="breadcrumb-title pe-3">用户管理</div>
            <div class="ps-3">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-0 p-0">
                        <li class="breadcrumb-item"><a href="admin_home.jsp"><i class="bx bx-home-alt"></i></a>
                        </li>
                        <li class="breadcrumb-item"><a href="UserServlet?action=list">用户列表</a></li>
                        <li class="breadcrumb-item active" aria-current="page">添加用户</li>
                    </ol>
                </nav>
            </div>
        </div>
        <!--end breadcrumb-->

        <div class="row">
            <div class="col-xl-7 mx-auto">
                <h3 class="mb-0 text-uppercase">添加用户</h3>
                <hr/>
                <div class="card border-top border-0 border-4 border-primary">
                    <div class="card-body p-5">
                        <div class="card-title d-flex align-items-center">
                            <div><i class="bx bxs-user me-1 font-22 text-primary"></i>
                            </div>
                            <h5 class="mb-0 text-primary">用户注册</h5>
                        </div>
                        <hr>
                        <form class="row g-3" action="user" method="post" onsubmit="return validateForm()">
                            <input type="hidden" name="action" value="add">

                            <div class="col-md-12">
                                <label for="inputRole" class="form-label">选择角色</label>
                                <select id="inputRole" class="form-select" name="role" required>
                                    <option value="">请选择角色</option>
                                    <option value="0">物业管理人员</option>
                                    <option value="2">住户</option>
                                </select>
                            </div>

                            <div class="col-md-6">
                                <label for="inputUsername" class="form-label">用户名</label>
                                <input type="text" class="form-control" id="inputUsername" name="username"
                                       placeholder="请输入用户名" required>
                                <small class="text-muted">用户名将用于登录系统</small>
                            </div>

                            <div class="col-md-6">
                                <label for="inputPhone" class="form-label">联系电话</label>
                                <input type="tel" class="form-control" id="inputPhone" name="phone"
                                       placeholder="请输入联系电话">
                            </div>

                            <div class="col-md-12">
                                <label for="inputPassword" class="form-label">密码</label>
                                <input type="password" class="form-control" id="inputPassword" name="password"
                                       placeholder="请输入密码" required minlength="6">
                                <small class="text-muted">密码长度至少6位</small>
                            </div>

                            <div class="col-md-12">
                                <label for="inputConfirmPassword" class="form-label">确认密码</label>
                                <input type="password" class="form-control" id="inputConfirmPassword"
                                       placeholder="请再次输入密码" required minlength="6">
                                <div id="passwordError" class="text-danger" style="display:none;">两次输入的密码不一致</div>
                            </div>

                            <div class="col-md-12">
                                <label for="inputStatus" class="form-label">用户状态</label>
                                <select id="inputStatus" class="form-select" name="status">
                                    <option value="1" selected>正常</option>
                                    <option value="0">禁用</option>
                                </select>
                            </div>

                            <div class="col-12">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" id="gridCheck" required>
                                    <label class="form-check-label" for="gridCheck">确认添加用户</label>
                                </div>
                            </div>
                            <div class="col-12">
                                <button type="submit" class="btn btn-primary px-5">提交</button>
                                <a href="UserServlet?action=list" class="btn btn-secondary px-5 ms-2">取消</a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function validateForm() {
        var password = document.getElementById("inputPassword").value;
        var confirmPassword = document.getElementById("inputConfirmPassword").value;
        var errorDiv = document.getElementById("passwordError");

        if (password !== confirmPassword) {
            errorDiv.style.display = 'block';
            document.getElementById("inputConfirmPassword").focus();
            return false;
        } else {
            errorDiv.style.display = 'none';
            return true;
        }
    }

    // 自动关闭提示消息
    setTimeout(function() {
        var alerts = document.querySelectorAll('.alert');
        alerts.forEach(function(alert) {
            var bsAlert = new bootstrap.Alert(alert);
            setTimeout(function() {
                bsAlert.close();
            }, 5000);
        });
    }, 5000);
</script>