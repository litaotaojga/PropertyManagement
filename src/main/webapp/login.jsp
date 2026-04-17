<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html>
<html lang="en">
<head>
    <!-- Required meta tags -->
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!--favicon-->
    <link rel="icon" href="./assets/images/favicon-32x32.png" type="image/png" />
    <!--plugins (保持原有引用，但样式已简化，这些文件影响不大)-->
    <link href="./assets/plugins/simplebar/css/simplebar.css" rel="stylesheet" />
    <link href="./assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet" />
    <link href="./assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet" />
    <!-- loader-->
    <link href="./assets/css/pace.min.css" rel="stylesheet" />
    <script src="./assets/js/pace.min.js"></script>
    <!-- Bootstrap CSS -->
    <link href="./assets/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"> <!-- 更现代简洁的字体 Inter -->
    <link href="./assets/css/app.css" rel="stylesheet">
    <link href="./assets/css/icons.css" rel="stylesheet">
    <title>理性物业 · 智慧通行</title>
    <style>
        /* ===== 完全重构样式：简练、大气、留白充足 ===== */
        body.bg-login {
            background: #f0f2f5;  /* 干净的中性灰背景 */
            font-family: 'Inter', sans-serif;
            height: 100vh;
            display: flex;
            align-items: center;
            margin: 0;
        }
        .wrapper {
            width: 100%;
        }
        /* 卡片：纯白，极轻阴影，大圆角 */
        .card {
            border: none;
            border-radius: 32px;
            box-shadow: 0 20px 40px -10px rgba(0,0,0,0.08);
            overflow: hidden;
            background: #ffffff;
            width: 100%;
        }
        .extended-card {
            max-width: 1200px;  /* 稍微收窄，更舒适 */
            margin: 0 auto;
        }
        /* 左侧表单区域：留白增加，去除所有装饰 */
        .split-left {
            padding: 3.5rem 4rem;
            background: #ffffff;
        }
        /* 右侧面板：极简浅灰色，无动画、无噪点 */
        .split-right {
            padding: 3.5rem 3rem;
            background: #f8fafd;  /* 柔和极浅灰蓝 */
            color: #1e293b;
            display: flex;
            flex-direction: column;
            justify-content: center;
            text-align: center;
        }
        /* 完全移除伪元素动画，保持干净 */
        .split-right::after {
            display: none;
        }
        .right-content {
            max-width: 320px;
            margin: 0 auto;
        }
        .right-content h2 {
            font-weight: 600;
            font-size: 2rem;
            margin-bottom: 1rem;
            color: #0f172a;
            letter-spacing: -0.02em;
        }
        .right-content p {
            font-size: 1rem;
            color: #475569;
            margin-bottom: 2.5rem;
            line-height: 1.6;
        }
        /* 切换按钮：细线框，悬停填充，更优雅 */
        .toggle-btn {
            background: transparent;
            border: 1.5px solid #cbd5e1;
            color: #334155;
            border-radius: 60px;
            padding: 0.7rem 2rem;
            font-weight: 600;
            font-size: 0.95rem;
            letter-spacing: 0.3px;
            transition: all 0.2s;
            cursor: pointer;
            display: inline-block;
            width: auto;
            min-width: 160px;
            background: rgba(255,255,255,0.5);
            backdrop-filter: blur(2px);
        }
        .toggle-btn:hover {
            background: #1e293b;
            border-color: #1e293b;
            color: white;
        }
        /* 左侧品牌区 */
        .brand-mini {
            display: flex;
            align-items: center;
            margin-bottom: 2.5rem;
        }
        .brand-mini img {
            width: 40px;
            margin-right: 12px;
            opacity: 0.8;
        }
        .brand-mini span {
            font-weight: 600;
            color: #1e293b;
            font-size: 1.2rem;
            letter-spacing: -0.3px;
        }
        /* 表单标题 */
        .form-title {
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 0.25rem;
            font-size: 2rem;
            letter-spacing: -0.02em;
        }
        .form-sub {
            color: #64748b;
            margin-bottom: 2.2rem;
            font-size: 0.95rem;
        }
        /* 输入框：简约，细边框，大圆角 */
        .form-control, .form-select {
            border: 1.5px solid #e2e8f0;
            border-radius: 16px;
            padding: 0.75rem 1.2rem;
            font-size: 1rem;
            background: #ffffff;
            transition: border 0.15s, box-shadow 0.15s;
        }
        .form-control:focus, .form-select:focus {
            border-color: #94a3b8;
            box-shadow: 0 0 0 3px rgba(148, 163, 184, 0.15);
            outline: none;
        }
        /* 密码显示按钮组 */
        .input-group {
            border-radius: 16px;
        }
        .input-group .form-control {
            border-right: none;
            border-top-right-radius: 0;
            border-bottom-right-radius: 0;
        }
        .input-group .input-group-text {
            background: #ffffff;
            border: 1.5px solid #e2e8f0;
            border-left: none;
            border-radius: 16px;
            border-top-left-radius: 0;
            border-bottom-left-radius: 0;
            color: #64748b;
            padding: 0 1rem;
            cursor: pointer;
        }
        .input-group .input-group-text i {
            font-size: 1.2rem;
        }
        /* 主要按钮：深色，无渐变，悬浮稍浅 */
        .btn-primary {
            background: #1e293b;
            border: none;
            border-radius: 60px;
            padding: 0.85rem;
            font-weight: 600;
            font-size: 1rem;
            letter-spacing: 0.5px;
            transition: background 0.2s, transform 0.1s;
        }
        .btn-primary:hover {
            background: #334155;
            transform: translateY(-1px);
            box-shadow: 0 6px 14px rgba(0,0,0,0.06);
        }
        .btn-primary:active {
            transform: translateY(0);
        }
        /* 忘记密码链接 */
        .forgot-link {
            color: #475569;
            font-weight: 500;
            text-decoration: none;
            font-size: 0.9rem;
            border-bottom: 1px dashed #cbd5e1;
        }
        .forgot-link:hover {
            color: #0f172a;
            border-bottom-color: #0f172a;
        }
        /* 复选框自定义 */
        .form-check-input:checked {
            background-color: #1e293b;
            border-color: #1e293b;
        }
        /* 错误信息 */
        .error-message {
            color: #dc2626;
            font-size: 0.8rem;
            margin-top: 0.3rem;
            min-height: 1.3rem;
            font-weight: 500;
        }
        /* 切换表单隐藏类 */
        .hidden-form {
            display: none;
        }
        /* alert 轻提示简化 */
        .alert {
            border: none;
            border-radius: 16px;
            padding: 0.9rem 1.2rem;
            background: #fef2f2;
            color: #991b1b;
            font-size: 0.9rem;
        }
        .alert-success {
            background: #f0fdf4;
            color: #166534;
        }
        /* 底部额外链接区域 */
        .extra-links {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin: 1.8rem 0 2.2rem;
        }
        /* 移动端：右侧隐藏，左侧全宽，留白减少 */
        @media (max-width: 767px) {
            .split-right {
                display: none;
            }
            .split-left {
                width: 100%;
                padding: 2rem 1.8rem;
            }
            .card {
                border-radius: 24px;
            }
        }
        /* 大屏舒适宽度 */
        @media (min-width: 1400px) {
            .split-left {
                padding: 4rem 5rem;
            }
            .split-right {
                padding: 4rem 3rem;
            }
        }
    </style>
</head>
<body class="bg-login">
<div class="wrapper">
    <div class="section-authentication-signin d-flex align-items-center justify-content-center my-5 my-lg-0">
        <div class="container-fluid">
            <div class="row justify-content-center">
                <div class="col-12 col-xl-10 col-xxl-8">
                    <div class="card extended-card">
                        <div class="card-body p-0">
                            <div class="row g-0">
                                <!-- 左侧表单区域 (保持不变的结构，样式已简化) -->
                                <div class="col-md-6 split-left">
                                    <div class="brand-mini">
                                        <img src="./assets/images/logo-icon.png" alt="理性物业">
                                        <span>理性物业 · 智管平台</span>
                                    </div>

                                    <!-- 登录表单 -->
                                    <div id="loginFormContainer" class="login-form">
                                        <h3 class="form-title">登入账号</h3>
                                        <div class="form-sub">使用您的账号密码登录</div>

                                        <% if(request.getAttribute("error") != null) { %>
                                        <div class="alert alert-danger alert-dismissible fade show py-2" role="alert">
                                            <%= request.getAttribute("error") %>
                                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                        </div>
                                        <% } %>
                                        <% if(request.getAttribute("success") != null) { %>
                                        <div class="alert alert-success alert-dismissible fade show py-2" role="alert">
                                            <%= request.getAttribute("success") %>
                                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                        </div>
                                        <% } %>

                                        <form action="accuse" method="post" id="loginForm">
                                            <input type="hidden" name="method" value="login">
                                            <div class="mb-3">
                                                <label for="loginUsername" class="form-label">用户名</label>
                                                <input type="text" class="form-control" id="loginUsername" name="username"
                                                       placeholder="请输入用户名" value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>" required>
                                                <div class="error-message" id="loginUsernameError"></div>
                                            </div>
                                            <div class="mb-3">
                                                <label for="loginPassword" class="form-label">密码</label>
                                                <div class="input-group" id="show_hide_login">
                                                    <input type="password" class="form-control" id="loginPassword" name="userpassword" placeholder="请输入密码" required>
                                                    <button class="input-group-text" type="button"><i class='bx bx-hide'></i></button>
                                                </div>
                                                <div class="error-message" id="loginPasswordError"></div>
                                            </div>
                                            <div class="extra-links">
                                                <div class="form-check">
                                                    <input class="form-check-input" type="checkbox" id="rememberMe">
                                                    <label class="form-check-label" for="rememberMe">记住我</label>
                                                </div>
                                                <a href="forgot_password.jsp" class="forgot-link">忘记密码？</a>
                                            </div>
                                            <button type="submit" class="btn btn-primary w-100">登录</button>
                                        </form>
                                    </div>

                                    <!-- 注册表单 -->
                                    <div id="registerFormContainer" class="register-form hidden-form">
                                        <h3 class="form-title">创建账号</h3>
                                        <div class="form-sub">加入理性物业，享受智慧服务</div>

                                        <% if(request.getAttribute("regError") != null) { %>
                                        <div class="alert alert-danger alert-dismissible fade show py-2" role="alert">
                                            <%= request.getAttribute("regError") %>
                                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                                        </div>
                                        <% } %>

                                        <form action="accuse" method="post" id="registerForm">
                                            <input type="hidden" name="method" value="register">
                                            <div class="mb-3">
                                                <label for="regUsername" class="form-label">用户名</label>
                                                <input type="text" class="form-control" id="regUsername" name="username" placeholder="1-20个字符" required>
                                                <div class="error-message" id="regUsernameError"></div>
                                            </div>
                                            <div class="mb-3">
                                                <label for="regPhone" class="form-label">手机号码</label>
                                                <input type="tel" class="form-control" id="regPhone" name="phone" placeholder="11位手机号" required>
                                                <div class="error-message" id="regPhoneError"></div>
                                            </div>
                                            <div class="mb-3">
                                                <label for="regRole" class="form-label">角色</label>
                                                <select class="form-select" id="regRole" name="role" required>
                                                    <option value="" disabled selected>请选择您的角色</option>
                                                    <option value="owner">业主</option>
                                                    <option value="staff">物业人员</option>
                                                </select>
                                                <div class="error-message" id="regRoleError"></div>
                                            </div>
                                            <div class="mb-3">
                                                <label for="regPassword" class="form-label">密码</label>
                                                <div class="input-group" id="show_hide_reg">
                                                    <input type="password" class="form-control" id="regPassword" name="userpassword" placeholder="至少6位" required>
                                                    <button class="input-group-text" type="button"><i class='bx bx-hide'></i></button>
                                                </div>
                                                <div class="error-message" id="regPasswordError"></div>
                                            </div>
                                            <div class="mb-3">
                                                <label for="regConfirmPwd" class="form-label">确认密码</label>
                                                <div class="input-group" id="show_hide_reg_confirm">
                                                    <input type="password" class="form-control" id="regConfirmPwd" name="confirmpassword" placeholder="再次输入密码" required>
                                                    <button class="input-group-text" type="button"><i class='bx bx-hide'></i></button>
                                                </div>
                                                <div class="error-message" id="regConfirmError"></div>
                                            </div>
                                            <div class="form-check mb-4">
                                                <input class="form-check-input" type="checkbox" id="agreeTerms" required>
                                                <label class="form-check-label" for="agreeTerms">
                                                    我已阅读并同意 <a href="#" class="forgot-link">《用户协议》</a>
                                                </label>
                                            </div>
                                            <button type="submit" class="btn btn-primary w-100">注册</button>
                                        </form>
                                    </div>
                                </div>

                                <!-- 右侧欢迎/切换区域 (文案简练，无动画) -->
                                <div class="col-md-6 split-right">
                                    <div class="right-content" id="rightContent">
                                        <!-- 登录状态右侧 (默认) -->
                                        <div id="welcomeLogin">
                                            <h2>新朋友？</h2>
                                            <p>注册成为业主或物业人员，<br>开启智慧物业管理之旅。</p>
                                            <button class="toggle-btn" id="switchToRegisterBtn">立即注册</button>
                                        </div>
                                        <!-- 注册状态右侧 -->
                                        <div id="welcomeRegister" style="display: none;">
                                            <h2>已有账号？</h2>
                                            <p>返回登录，继续使用我们的服务。</p>
                                            <button class="toggle-btn" id="switchToLoginBtn">去登录</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS & 依赖 -->
<script src="./assets/js/bootstrap.bundle.min.js"></script>
<script src="./assets/js/jquery.min.js"></script>
<script src="./assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="./assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="./assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<!-- 自定义脚本 (保留原有功能，仅调整切换文案) -->
<script>
    $(document).ready(function () {
        // 切换逻辑
        const $loginForm = $('#loginFormContainer');
        const $registerForm = $('#registerFormContainer');
        const $welcomeLogin = $('#welcomeLogin');
        const $welcomeRegister = $('#welcomeRegister');

        function showLogin() {
            $loginForm.removeClass('hidden-form');
            $registerForm.addClass('hidden-form');
            $welcomeLogin.show();
            $welcomeRegister.hide();
            $registerForm.find('.error-message').text('');
        }

        function showRegister() {
            $registerForm.removeClass('hidden-form');
            $loginForm.addClass('hidden-form');
            $welcomeRegister.show();
            $welcomeLogin.hide();
            $loginForm.find('.error-message').text('');
        }

        $('#switchToRegisterBtn').on('click', showRegister);
        $('#switchToLoginBtn').on('click', showLogin);

        // 密码显示切换
        function togglePassword(button, inputField) {
            let $input = $(inputField);
            let $icon = $(button).find('i');
            if ($input.attr('type') === 'password') {
                $input.attr('type', 'text');
                $icon.removeClass('bx-hide').addClass('bx-show');
            } else {
                $input.attr('type', 'password');
                $icon.removeClass('bx-show').addClass('bx-hide');
            }
        }

        $('#show_hide_login button').on('click', function (e) {
            e.preventDefault();
            togglePassword(this, '#loginPassword');
        });
        $('#show_hide_reg button').on('click', function (e) {
            e.preventDefault();
            togglePassword(this, '#regPassword');
        });
        $('#show_hide_reg_confirm button').on('click', function (e) {
            e.preventDefault();
            togglePassword(this, '#regConfirmPwd');
        });

        // 登录验证
        $('#loginForm').on('submit', function (e) {
            let valid = true;
            let username = $('#loginUsername').val().trim();
            let password = $('#loginPassword').val().trim();

            if (!username) {
                $('#loginUsernameError').text('请输入用户名');
                valid = false;
            } else if (username.length > 20) {
                $('#loginUsernameError').text('用户名不能超过20个字符');
                valid = false;
            } else {
                $('#loginUsernameError').text('');
            }

            if (!password) {
                $('#loginPasswordError').text('请输入密码');
                valid = false;
            } else if (password.length < 6) {
                $('#loginPasswordError').text('密码长度至少6位');
                valid = false;
            } else {
                $('#loginPasswordError').text('');
            }

            if (!valid) e.preventDefault();
            return valid;
        });

        // 注册验证
        $('#registerForm').on('submit', function (e) {
            let valid = true;
            let username = $('#regUsername').val().trim();
            let phone = $('#regPhone').val().trim();
            let role = $('#regRole').val();
            let password = $('#regPassword').val().trim();
            let confirm = $('#regConfirmPwd').val().trim();
            let agree = $('#agreeTerms').is(':checked');

            if (!username) {
                $('#regUsernameError').text('请输入用户名');
                valid = false;
            } else if (username.length > 20) {
                $('#regUsernameError').text('用户名不能超过20个字符');
                valid = false;
            } else {
                $('#regUsernameError').text('');
            }

            const phoneRegex = /^1[3-9]\d{9}$/;
            if (!phone) {
                $('#regPhoneError').text('请输入手机号码');
                valid = false;
            } else if (!phoneRegex.test(phone)) {
                $('#regPhoneError').text('请输入正确的11位手机号');
                valid = false;
            } else {
                $('#regPhoneError').text('');
            }

            if (!role) {
                $('#regRoleError').text('请选择您的角色');
                valid = false;
            } else {
                $('#regRoleError').text('');
            }

            if (!password) {
                $('#regPasswordError').text('请输入密码');
                valid = false;
            } else if (password.length < 6) {
                $('#regPasswordError').text('密码至少6位');
                valid = false;
            } else {
                $('#regPasswordError').text('');
            }

            if (!confirm) {
                $('#regConfirmError').text('请再次输入密码');
                valid = false;
            } else if (confirm !== password) {
                $('#regConfirmError').text('两次密码不一致');
                valid = false;
            } else {
                $('#regConfirmError').text('');
            }

            if (!agree) {
                alert('请同意用户协议');
                valid = false;
            }

            if (!valid) e.preventDefault();
            return valid;
        });

        // 实时限制用户名长度
        $('#loginUsername, #regUsername').on('input', function () {
            let $this = $(this);
            let errorField = $this.attr('id') === 'loginUsername' ? '#loginUsernameError' : '#regUsernameError';
            if ($this.val().length > 20) {
                $(errorField).text('用户名不能超过20个字符');
            } else {
                $(errorField).text('');
            }
        });

        $('#regPhone').on('input', function () {
            let phone = $(this).val().trim();
            if (phone && !/^1[3-9]\d{9}$/.test(phone)) {
                $('#regPhoneError').text('手机号格式应为11位数字，以1开头');
            } else {
                $('#regPhoneError').text('');
            }
        });

        // 记住我功能
        if (localStorage.getItem('rememberMe') === 'true') {
            $('#rememberMe').prop('checked', true);
            $('#loginUsername').val(localStorage.getItem('username') || '');
        }

        $('#rememberMe').change(function () {
            if ($(this).is(':checked')) {
                localStorage.setItem('rememberMe', 'true');
                localStorage.setItem('username', $('#loginUsername').val());
            } else {
                localStorage.removeItem('rememberMe');
                localStorage.removeItem('username');
            }
        });

        $('#loginUsername').on('change', function () {
            if ($('#rememberMe').is(':checked')) {
                localStorage.setItem('username', $(this).val());
            }
        });

        // 初始化显示登录
        showLogin();
    });
</script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
</body>
</html>