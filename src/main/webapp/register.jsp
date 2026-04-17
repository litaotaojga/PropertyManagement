<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">

<head>
    <!-- Required meta tags -->
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!--favicon-->
    <link rel="icon" href="./assets/images/favicon-32x32.png" type="image/png" />
    <!--plugins-->
    <link href="./assets/plugins/simplebar/css/simplebar.css" rel="stylesheet" />
    <link href="./assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet" />
    <link href="./assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet" />
    <!-- loader-->
    <link href="./assets/css/pace.min.css" rel="stylesheet" />
    <script src="./assets/js/pace.min.js"></script>
    <!-- Bootstrap CSS -->
    <link href="./assets/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500&display=swap" rel="stylesheet">
    <link href="./assets/css/app.css" rel="stylesheet">
    <link href="./assets/css/icons.css" rel="stylesheet">
    <title>注册理性物业</title>
</head>

<body class="bg-login">
<!--wrapper-->
<div class="wrapper">
    <div class="section-authentication-signin d-flex align-items-center justify-content-center my-5 my-lg-0">
        <div class="container-fluid">
            <div class="row row-cols-1 row-cols-lg-2 row-cols-xl-3">
                <div class="col mx-auto">
                    <div class="mb-4 text-center">
                        <div class="d-inline-flex align-items-center justify-content-center mb-3">
                            <img src="./assets/images/logo-icon.png" width="80" alt="理性物业Logo" class="me-3" />
                            <div class="text-start">
                                <h2 class="text-primary fw-bold mb-0">理性物业</h2>
                                <p class="text-muted mb-0 small">智慧物业管理平台</p>
                            </div>
                        </div>
                    </div>
                    <div class="card">
                        <div class="card-body">
                            <div class="border p-4 rounded">
                                <div class="text-center">
                                    <h3 class="">注册</h3>
                                    <p>已有账号？ <a href="login.jsp">立即登录</a>
                                    </p>
                                </div>

                                <!-- 错误消息显示 -->
                                <% if(request.getAttribute("error") != null) { %>
                                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                    <%= request.getAttribute("error") %>
                                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                </div>
                                <% } %>

                                <!-- 成功消息显示 -->
                                <% if(request.getAttribute("success") != null) { %>
                                <div class="alert alert-success alert-dismissible fade show" role="alert">
                                    <%= request.getAttribute("success") %>
                                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                </div>
                                <% } %>

                                <div class="form-body">
                                    <form action="accuse" method="post" class="row g-3">
                                        <input type="hidden" name="method" value="register">

                                        <!-- 角色选择下拉框 -->
                                        <div class="col-12">
                                            <label for="role" class="form-label">选择角色</label>
                                            <select class="form-select" id="role" name="role" required>
                                                <option value="">请选择您的角色</option>
                                                <option value="2" selected>住户</option>
                                                <option value="0">物业管理人员</option>
                                            </select>
                                            <div class="form-text small">0:物业管理人员, 2:住户</div>
                                            <div class="error-message" id="role-error" style="color: red; font-size: 0.875em; margin-top: 5px;"></div>
                                        </div>

                                        <div class="col-12">
                                            <label for="username" class="form-label">用户名</label>
                                            <input type="text" id="username" name="username" class="form-control"
                                                   placeholder="请输入用户名（1-20个字符）" required
                                                   value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>">
                                            <div class="error-message" id="username-error" style="color: red; font-size: 0.875em; margin-top: 5px;"></div>
                                        </div>

                                        <div class="col-12">
                                            <label for="phone" class="form-label">手机号码</label>
                                            <input type="tel" id="phone" name="phone" class="form-control"
                                                   placeholder="请输入11位手机号码" required
                                                   value="<%= request.getParameter("phone") != null ? request.getParameter("phone") : "" %>">
                                            <div class="error-message" id="phone-error" style="color: red; font-size: 0.875em; margin-top: 5px;"></div>
                                        </div>

                                        <div class="col-12">
                                            <label for="password" class="form-label">密码</label>
                                            <div class="input-group" id="show_hide_password">
                                                <input type="password" id="password" name="userpassword"
                                                       class="form-control border-end-0" placeholder="请输入密码（至少6位）" required>
                                                <button type="button" class="input-group-text bg-transparent border-start-0">
                                                    <i class='bx bx-hide'></i>
                                                </button>
                                            </div>
                                            <div class="error-message" id="password-error" style="color: red; font-size: 0.875em; margin-top: 5px;"></div>
                                        </div>

                                        <div class="col-12">
                                            <label for="confirm_password" class="form-label">确认密码</label>
                                            <div class="input-group" id="show_hide_confirm_password">
                                                <input type="password" id="confirm_password" name="confirm_password"
                                                       class="form-control border-end-0" placeholder="请再次输入密码" required>
                                                <button type="button" class="input-group-text bg-transparent border-start-0">
                                                    <i class='bx bx-hide'></i>
                                                </button>
                                            </div>
                                            <div class="error-message" id="confirm-password-error" style="color: red; font-size: 0.875em; margin-top: 5px;"></div>
                                        </div>

                                        <div class="col-12">
                                            <div class="form-check form-switch">
                                                <input class="form-check-input" type="checkbox" id="agreeTerms" required>
                                                <label class="form-check-label" for="agreeTerms">
                                                    我已阅读并同意 <a href="javascript:void(0);" class="text-primary">服务条款</a> 和 <a href="javascript:void(0);" class="text-primary">隐私政策</a>
                                                </label>
                                                <div class="error-message" id="terms-error" style="color: red; font-size: 0.875em; margin-top: 5px;"></div>
                                            </div>
                                        </div>

                                        <div class="col-12">
                                            <div class="d-grid">
                                                <button type="submit" class="btn btn-primary">
                                                    <i class='bx bx-user-plus'></i>注册
                                                </button>
                                            </div>
                                        </div>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <!--end row-->
        </div>
    </div>
</div>
<!--end wrapper-->
<!-- Bootstrap JS -->
<script src="./assets/js/bootstrap.bundle.min.js"></script>
<!--plugins-->
<script src="./assets/js/jquery.min.js"></script>
<script src="./assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="./assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="./assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<!-- Password show & hide js -->
<script>
    $(document).ready(function () {
        // 密码显示/隐藏
        $("#show_hide_password button").on('click', function (event) {
            event.preventDefault();
            var passwordInput = $('#password');
            var icon = $(this).find('i');

            if (passwordInput.attr("type") === "text") {
                passwordInput.attr('type', 'password');
                icon.removeClass("bx-show").addClass("bx-hide");
            } else {
                passwordInput.attr('type', 'text');
                icon.removeClass("bx-hide").addClass("bx-show");
            }
        });

        // 确认密码显示/隐藏
        $("#show_hide_confirm_password button").on('click', function (event) {
            event.preventDefault();
            var passwordInput = $('#confirm_password');
            var icon = $(this).find('i');

            if (passwordInput.attr("type") === "text") {
                passwordInput.attr('type', 'password');
                icon.removeClass("bx-show").addClass("bx-hide");
            } else {
                passwordInput.attr('type', 'text');
                icon.removeClass("bx-hide").addClass("bx-show");
            }
        });

        // 表单验证
        $('form').on('submit', function(e) {
            var isValid = true;

            // 角色验证
            var role = $('#role').val();
            if (!role) {
                $('#role-error').text('请选择角色');
                isValid = false;
            } else if (!['0', '2'].includes(role)) {
                $('#role-error').text('请选择有效的角色');
                isValid = false;
            } else {
                $('#role-error').text('');
            }

            // 用户名验证 - 改为1-20个字符
            var username = $('#username').val().trim();
            if (!username) {
                $('#username-error').text('请输入用户名');
                isValid = false;
            } else if (username.length < 1) {  // 改为1个字符
                $('#username-error').text('用户名长度至少1个字符');
                isValid = false;
            } else if (username.length > 20) {
                $('#username-error').text('用户名长度不能超过20个字符');
                isValid = false;
            } else if (!/^[a-zA-Z0-9_\u4e00-\u9fa5]+$/.test(username)) {
                $('#username-error').text('用户名只能包含中文、英文、数字和下划线');
                isValid = false;
            } else {
                $('#username-error').text('');
            }

            // 手机号码验证
            var phone = $('#phone').val().trim();
            var phoneRegex = /^1[3-9]\d{9}$/; // 11位手机号码，以1开头，第二位为3-9
            if (!phone) {
                $('#phone-error').text('请输入手机号码');
                isValid = false;
            } else if (!phoneRegex.test(phone)) {
                $('#phone-error').text('请输入有效的11位手机号码');
                isValid = false;
            } else {
                $('#phone-error').text('');
            }

            // 密码验证
            var password = $('#password').val().trim();
            if (!password) {
                $('#password-error').text('请输入密码');
                isValid = false;
            } else if (password.length < 6) {
                $('#password-error').text('密码长度至少6位');
                isValid = false;
            } else if (password.length > 20) {
                $('#password-error').text('密码长度不能超过20位');
                isValid = false;
            } else {
                $('#password-error').text('');
            }

            // 确认密码验证
            var confirmPassword = $('#confirm_password').val().trim();
            if (!confirmPassword) {
                $('#confirm-password-error').text('请再次输入密码');
                isValid = false;
            } else if (password !== confirmPassword) {
                $('#confirm-password-error').text('两次输入的密码不一致');
                isValid = false;
            } else {
                $('#confirm-password-error').text('');
            }

            // 条款同意验证
            if (!$('#agreeTerms').is(':checked')) {
                $('#terms-error').text('请阅读并同意服务条款和隐私政策');
                isValid = false;
            } else {
                $('#terms-error').text('');
            }

            // 如果验证失败，阻止表单提交
            if (!isValid) {
                e.preventDefault();
            }
            return isValid;
        });

        // 实时验证
        $('#role').on('change', function() {
            var role = $(this).val();
            if (role && ['0', '2'].includes(role)) {
                $('#role-error').text('');
            }
        });

        $('#username').on('input', function() {
            var username = $(this).val().trim();
            if (username && username.length >= 1 && username.length <= 20 && /^[a-zA-Z0-9_\u4e00-\u9fa5]+$/.test(username)) {
                $('#username-error').text('');
            }
        });

        $('#phone').on('input', function() {
            var phone = $(this).val().trim();
            var phoneRegex = /^1[3-9]\d{9}$/;
            if (phone && phoneRegex.test(phone)) {
                $('#phone-error').text('');
            }
        });

        $('#password, #confirm_password').on('input', function() {
            var password = $('#password').val().trim();
            var confirmPassword = $('#confirm_password').val().trim();

            if (password && password.length >= 6 && password.length <= 20) {
                $('#password-error').text('');
            }

            if (confirmPassword && password === confirmPassword) {
                $('#confirm-password-error').text('');
            }
        });

        $('#agreeTerms').change(function() {
            if ($(this).is(':checked')) {
                $('#terms-error').text('');
            }
        });
    });
</script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
</body>
</html>