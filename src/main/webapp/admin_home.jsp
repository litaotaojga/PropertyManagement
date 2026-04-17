<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // 检查用户是否已登录
    String username = (String) session.getAttribute("username");
    if (username == null || username.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }
    Integer role = (Integer) session.getAttribute("role");
    String phone = (String) session.getAttribute("phone");

    // 验证角色
    if (role == null || role != 1) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!doctype html>
<html lang="en">

<head>
    <!-- Required meta tags -->
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!--favicon-->
    <link rel="icon" href="./assets/images/favicon-32x32.png" type="image/png"/>
    <!--plugins-->
    <link href="./assets/plugins/vectormap/jquery-jvectormap-2.0.2.css" rel="stylesheet"/>
    <link href="./assets/plugins/simplebar/css/simplebar.css" rel="stylesheet"/>
    <link href="./assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet"/>
    <link href="./assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet"/>
    <!-- loader-->
    <link href="./assets/css/pace.min.css" rel="stylesheet"/>
    <script src="./assets/js/pace.min.js"></script>
    <!-- Bootstrap CSS -->
    <link href="./assets/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500&display=swap" rel="stylesheet">
    <link href="./assets/css/app.css" rel="stylesheet">
    <link href="./assets/css/icons.css" rel="stylesheet">
    <!-- Theme Style CSS -->
    <link rel="stylesheet" href="./assets/css/dark-theme.css"/>
    <link rel="stylesheet" href="./assets/css/semi-dark.css"/>
    <link rel="stylesheet" href="./assets/css/header-colors.css"/>
    <title>系统管理员 - 理性物业管理系统</title>
    <style>
        /* 隐藏所有子菜单项前面的箭头图标 */
        .metismenu ul a .bx-right-arrow-alt {
            display: none;
        }

        /* 调整子菜单项的缩进 */
        .metismenu ul a {
            padding-left: 30px !important;
        }

        /* 隐藏父菜单项的箭头 */
        .metismenu .has-arrow::after {
            display: none !important;
        }

        .stat-card {
            transition: all 0.3s ease;
        }
        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .quick-action-icon {
            width: 60px;
            height: 60px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 24px;
        }
    </style>
</head>

<body>
<!--wrapper-->
<div class="wrapper">
    <!--sidebar wrapper -->
    <div class="sidebar-wrapper" data-simplebar="true">
        <div class="sidebar-header">
            <div>
                <img src="./assets/images/logo-icon.png" class="logo-icon" alt="logo icon">
            </div>
            <div>
                <h4 class="logo-text">系统管理员</h4>
            </div>
            <div class="toggle-icon ms-auto"><i class='bx bx-arrow-to-left'></i></div>
        </div>
        <!--navigation-->
        <ul class="metismenu" id="menu">
            <li>
                <a href="admin_home.jsp" class="active">
                    <div class="parent-icon"><i class='bx bx-home-circle'></i></div>
                    <div class="menu-title">系统概览</div>
                </a>
            </li>

            <li class="menu-label">用户管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class="bx bx-group"></i></div>
                    <div class="menu-title">用户管理</div>
                </a>
                <ul>
                    <li><a href="admin_user_list.jsp"><i class='bx bx-right-arrow-alt'></i>用户列表</a></li>
                    <li><a href="admin_permission.jsp"><i class='bx bx-right-arrow-alt'></i>权限设置</a></li>
                </ul>
            </li>

            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-check-circle'></i></div>
                    <div class="menu-title">审批管理</div>
                </a>
                <ul>
                    <li><a href="admin_approval_list.jsp"><i class='bx bx-right-arrow-alt'></i>待审批列表</a></li>
                    <li><a href="admin_approval_history.jsp"><i class='bx bx-right-arrow-alt'></i>审批历史</a></li>
                    <li><a href="admin_approval_config.jsp"><i class='bx bx-right-arrow-alt'></i>审批设置</a></li>
                </ul>
            </li>

            <li class="menu-label">系统管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-buildings'></i></div>
                    <div class="menu-title">小区管理</div>
                </a>
                <ul>
                    <li><a href="admin_community_list.jsp"><i class='bx bx-right-arrow-alt'></i>小区列表</a></li>
                    <li><a href="admin_building_manage.jsp"><i class='bx bx-right-arrow-alt'></i>楼栋管理</a></li>
                    <li><a href="admin_room_manage.jsp"><i class='bx bx-right-arrow-alt'></i>房间管理</a></li>
                </ul>
            </li>

            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-cog'></i></div>
                    <div class="menu-title">系统配置</div>
                </a>
                <ul>
                    <li><a href="admin_system_config.jsp"><i class='bx bx-right-arrow-alt'></i>系统参数</a></li>
                    <li><a href="admin_data_clean.jsp"><i class='bx bx-right-arrow-alt'></i>数据清理</a></li>
                </ul>
            </li>

            <li class="menu-label">数据监控</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-stats'></i></div>
                    <div class="menu-title">数据统计</div>
                </a>
                <ul>
                    <li><a href="admin_stat_overview.jsp"><i class='bx bx-right-arrow-alt'></i>数据概览</a></li>
                    <li><a href="admin_stat_report.jsp"><i class='bx bx-right-arrow-alt'></i>报表导出</a></li>
                </ul>
            </li>

            <li>
                <a href="admin_operation_log.jsp">
                    <div class="parent-icon"><i class='bx bx-history'></i></div>
                    <div class="menu-title">操作日志</div>
                </a>
            </li>

            <li>
                <a href="admin_system_monitor.jsp">
                    <div class="parent-icon"><i class='bx bx-desktop'></i></div>
                    <div class="menu-title">系统监控</div>
                </a>
            </li>

            <li class="menu-label">个人设置</li>
            <li>
                <a href="admin_profile.jsp">
                    <div class="parent-icon"><i class="bx bx-user-circle"></i></div>
                    <div class="menu-title">个人资料</div>
                </a>
            </li>
        </ul>
        <!--end navigation-->
    </div>
    <!--end sidebar wrapper -->
    <!--start header -->
    <header>
        <div class="topbar d-flex align-items-center">
            <nav class="navbar navbar-expand">
                <div class="mobile-toggle-menu"><i class='bx bx-menu'></i></div>
                <div class="search-bar flex-grow-1">
                    <div class="position-relative search-bar-box">
                        <input type="text" class="form-control search-control" placeholder="搜索用户、小区、日志...">
                        <span class="position-absolute top-50 search-show translate-middle-y"><i class='bx bx-search'></i></span>
                        <span class="position-absolute top-50 search-close translate-middle-y"><i class='bx bx-x'></i></span>
                    </div>
                </div>
                <div class="top-menu ms-auto">
                    <ul class="navbar-nav align-items-center">
                        <li class="nav-item mobile-search-icon">
                            <a class="nav-link" href="#"> <i class='bx bx-search'></i></a>
                        </li>
                        <li class="nav-item dropdown dropdown-large">
                            <a class="nav-link dropdown-toggle dropdown-toggle-nocaret" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                                <i class='bx bx-category'></i>
                            </a>
                            <div class="dropdown-menu dropdown-menu-end">
                                <div class="row row-cols-3 g-3 p-3">
                                    <div class="col text-center">
                                        <a href="admin_user_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-cosmic text-white"><i class='bx bx-group'></i></div>
                                            <div class="app-title">用户管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="admin_approval_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-burning text-white"><i class='bx bx-check-circle'></i></div>
                                            <div class="app-title">审批管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="admin_community_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-lush text-white"><i class='bx bx-buildings'></i></div>
                                            <div class="app-title">小区管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="admin_system_config.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-kyoto text-dark"><i class='bx bx-cog'></i></div>
                                            <div class="app-title">系统配置</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="admin_stat_overview.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-blues text-dark"><i class='bx bx-stats'></i></div>
                                            <div class="app-title">数据统计</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="admin_operation_log.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-moonlit text-white"><i class='bx bx-history'></i></div>
                                            <div class="app-title">操作日志</div>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        <li class="nav-item dropdown dropdown-large">
                            <a class="nav-link dropdown-toggle dropdown-toggle-nocaret position-relative" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                                <span class="alert-count" id="notification-count">3</span>
                                <i class='bx bx-bell'></i>
                            </a>
                            <div class="dropdown-menu dropdown-menu-end">
                                <a href="javascript:;">
                                    <div class="msg-header">
                                        <p class="msg-header-title">系统通知</p>
                                        <p class="msg-header-clear ms-auto">标记全部已读</p>
                                    </div>
                                </a>
                                <div class="header-notifications-list" id="notification-list">
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-primary text-primary">
                                                <i class="bx bx-user-plus"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">新用户注册<span class="msg-time float-end">5分钟前</span></h6>
                                                <p class="msg-info">有2个新用户等待审核</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-warning text-warning">
                                                <i class="bx bx-error-circle"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">系统警告<span class="msg-time float-end">1小时前</span></h6>
                                                <p class="msg-info">数据库备份即将过期</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-info text-info">
                                                <i class="bx bx-building"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">小区申请<span class="msg-time float-end">2小时前</span></h6>
                                                <p class="msg-info">新小区申请加入系统</p>
                                            </div>
                                        </div>
                                    </a>
                                </div>
                                <a href="admin_notification_list.jsp">
                                    <div class="text-center msg-footer">查看所有通知</div>
                                </a>
                            </div>
                        </li>
                    </ul>
                </div>
                <div class="user-box dropdown">
                    <a class="d-flex align-items-center nav-link dropdown-toggle dropdown-toggle-nocaret" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                        <img src="./assets/images/avatars/avatar-1.png" class="user-img" alt="user avatar">
                        <div class="user-info ps-3">
                            <p class="user-name mb-0"><%= username != null ? username : "系统管理员" %></p>
                            <p class="designattion mb-0">系统管理员
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <br><small class="text-muted"><%= phone %></small>
                                <% } %>
                            </p>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="admin_profile.jsp"><i class="bx bx-user"></i><span>个人资料</span></a></li>
                        <li>
                            <div class="dropdown-divider mb-0"></div>
                        </li>
                        <li><a class="dropdown-item" href="accuse?method=logout"><i class='bx bx-log-out-circle'></i><span>退出登录</span></a></li>
                    </ul>
                </div>
            </nav>
        </div>
    </header>
    <!--end header -->
    <!--start page wrapper -->
    <div class="page-wrapper">
        <div class="page-content">
            <!-- 欢迎区域 -->
            <div class="card radius-10 mb-4">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div class="flex-grow-1">
                            <h4 class="mb-1">欢迎使用系统管理平台！</h4>
                            <p class="mb-0 text-secondary">系统管理员：<%= username != null ? username : "系统管理员" %> | 上次登录时间：2024-01-25 14:30:22</p>
                        </div>
                        <div class="widgets-icons-2 rounded-circle bg-gradient-cosmic text-white">
                            <i class='bx bx-cog'></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 统计卡片 -->
            <div class="row row-cols-1 row-cols-md-2 row-cols-xl-4">
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-info stat-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">系统用户</p>
                                    <h4 class="my-1 text-info" id="user-count">1,248</h4>
                                    <p class="mb-0 font-13"><span class="text-success"><i class='bx bx-up-arrow-alt'></i> +5.2%</span> 较上月</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-scooter text-white ms-auto">
                                    <i class='bx bx-user'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-danger stat-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">管理小区</p>
                                    <h4 class="my-1 text-danger" id="community-count">15</h4>
                                    <p class="mb-0 font-13">共管理 856 栋楼宇</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-bloody text-white ms-auto">
                                    <i class='bx bx-buildings'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-success stat-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">待审事项</p>
                                    <h4 class="my-1 text-success" id="pending-approval">23</h4>
                                    <p class="mb-0 font-13">用户注册：12 | 小区申请：8 | 其他：3</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-ohhappiness text-white ms-auto">
                                    <i class='bx bx-check-circle'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-warning stat-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">系统健康</p>
                                    <h4 class="my-1 text-warning" id="system-health">98.5%</h4>
                                    <p class="mb-0 font-13">正常运行时间</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-blooker text-white ms-auto">
                                    <i class='bx bx-heart'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 系统状态和待办事项 -->
            <div class="row">
                <div class="col-12 col-lg-8">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">系统状态监控</h6>
                                </div>
                                <div class="dropdown ms-auto">
                                    <a class="dropdown-toggle dropdown-toggle-nocaret" href="#" data-bs-toggle="dropdown">
                                        <i class='bx bx-dots-horizontal-rounded font-22 text-option'></i>
                                    </a>
                                    <ul class="dropdown-menu">
                                        <li><a class="dropdown-item" href="admin_system_monitor.jsp">详细监控</a></li>
                                        <li><a class="dropdown-item" href="admin_operation_log.jsp">查看日志</a></li>
                                    </ul>
                                </div>
                            </div>
                            <div class="row mt-4">
                                <div class="col-md-4">
                                    <div class="card border-0 text-center">
                                        <div class="card-body">
                                            <div class="system-status-circle mx-auto mb-3">
                                                <div class="progress-circle" data-value="85">
                                                    <span class="progress-left">
                                                        <span class="progress-bar border-primary"></span>
                                                    </span>
                                                    <span class="progress-right">
                                                        <span class="progress-bar border-primary"></span>
                                                    </span>
                                                    <div class="progress-value">85%</div>
                                                </div>
                                            </div>
                                            <h6 class="mb-0">CPU使用率</h6>
                                            <p class="text-muted mb-0">正常</p>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="card border-0 text-center">
                                        <div class="card-body">
                                            <div class="system-status-circle mx-auto mb-3">
                                                <div class="progress-circle" data-value="62">
                                                    <span class="progress-left">
                                                        <span class="progress-bar border-success"></span>
                                                    </span>
                                                    <span class="progress-right">
                                                        <span class="progress-bar border-success"></span>
                                                    </span>
                                                    <div class="progress-value">62%</div>
                                                </div>
                                            </div>
                                            <h6 class="mb-0">内存使用</h6>
                                            <p class="text-muted mb-0">正常</p>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="card border-0 text-center">
                                        <div class="card-body">
                                            <div class="system-status-circle mx-auto mb-3">
                                                <div class="progress-circle" data-value="45">
                                                    <span class="progress-left">
                                                        <span class="progress-bar border-warning"></span>
                                                    </span>
                                                    <span class="progress-right">
                                                        <span class="progress-bar border-warning"></span>
                                                    </span>
                                                    <div class="progress-value">45%</div>
                                                </div>
                                            </div>
                                            <h6 class="mb-0">数据库</h6>
                                            <p class="text-muted mb-0">正常</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="mt-4">
                                <div class="table-responsive">
                                    <table class="table align-middle mb-0">
                                        <thead class="table-light">
                                        <tr>
                                            <th>服务名称</th>
                                            <th>状态</th>
                                            <th>响应时间</th>
                                            <th>最后检查</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <tr>
                                            <td>数据库服务</td>
                                            <td><span class="badge bg-light-success text-success w-100">运行中</span></td>
                                            <td>25ms</td>
                                            <td>刚刚</td>
                                        </tr>
                                        <tr>
                                            <td>Web服务</td>
                                            <td><span class="badge bg-light-success text-success w-100">运行中</span></td>
                                            <td>42ms</td>
                                            <td>2分钟前</td>
                                        </tr>
                                        <tr>
                                            <td>文件存储</td>
                                            <td><span class="badge bg-light-warning text-warning w-100">警告</span></td>
                                            <td>128ms</td>
                                            <td>5分钟前</td>
                                        </tr>
                                        <tr>
                                            <td>邮件服务</td>
                                            <td><span class="badge bg-light-success text-success w-100">运行中</span></td>
                                            <td>56ms</td>
                                            <td>刚刚</td>
                                        </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-lg-4">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">待办审批</h6>
                                </div>
                                <div class="dropdown ms-auto">
                                    <a class="dropdown-toggle dropdown-toggle-nocaret" href="#" data-bs-toggle="dropdown">
                                        <i class='bx bx-dots-horizontal-rounded font-22 text-option'></i>
                                    </a>
                                    <ul class="dropdown-menu">
                                        <li><a class="dropdown-item" href="admin_approval_list.jsp">查看全部</a></li>
                                        <li><a class="dropdown-item" href="javascript:;">设置提醒</a></li>
                                    </ul>
                                </div>
                            </div>
                            <div class="todo-list mt-3">
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-1">
                                        <label class="form-check-label" for="todo-1">
                                            审核新用户注册申请
                                            <br><small class="text-muted">阳光小区 - 5分钟前</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="admin_approval_detail.jsp?id=1">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">忽略</a></li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-2">
                                        <label class="form-check-label" for="todo-2">
                                            新小区加入申请
                                            <br><small class="text-muted">幸福家园 - 2小时前</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="admin_approval_detail.jsp?id=2">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">忽略</a></li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-3">
                                        <label class="form-check-label" for="todo-3">
                                            权限变更申请
                                            <br><small class="text-muted">李经理 - 昨天</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="admin_approval_detail.jsp?id=3">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">忽略</a></li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-4">
                                        <label class="form-check-label" for="todo-4">
                                            系统配置变更
                                            <br><small class="text-muted">张管理员 - 昨天</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="admin_approval_detail.jsp?id=4">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">忽略</a></li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                            <div class="text-center mt-3">
                                <a href="admin_approval_list.jsp" class="btn btn-outline-primary btn-sm">查看全部待审事项</a>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 快速操作和最近活动 -->
            <div class="row">
                <div class="col-12 col-lg-8">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">快速操作</h6>
                                </div>
                            </div>
                            <div class="row row-cols-2 row-cols-lg-3 g-3 mt-3">
                                <div class="col">
                                    <a href="admin_user_add.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-primary text-primary">
                                                <i class='bx bx-user-plus'></i>
                                            </div>
                                            <p class="mb-0 mt-2">添加用户</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="admin_community_add.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-success text-success">
                                                <i class='bx bx-building-house'></i>
                                            </div>
                                            <p class="mb-0 mt-2">添加小区</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="admin_system_config.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-warning text-warning">
                                                <i class='bx bx-cog'></i>
                                            </div>
                                            <p class="mb-0 mt-2">系统配置</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="admin_role_manage.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-info text-info">
                                                <i class='bx bx-shield-alt-2'></i>
                                            </div>
                                            <p class="mb-0 mt-2">权限管理</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="admin_data_backup.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-danger text-danger">
                                                <i class='bx bx-data'></i>
                                            </div>
                                            <p class="mb-0 mt-2">数据备份</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="admin_stat_report.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-dark text-dark">
                                                <i class='bx bx-line-chart'></i>
                                            </div>
                                            <p class="mb-0 mt-2">生成报表</p>
                                        </div>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-lg-4">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">最近活动</h6>
                                </div>
                            </div>
                            <div class="activity-list mt-3">
                                <div class="d-flex align-items-start border-bottom py-2">
                                    <div class="activity-icon bg-light-primary text-primary">
                                        <i class='bx bx-user-plus'></i>
                                    </div>
                                    <div class="flex-grow-1 ms-3">
                                        <h6 class="mb-0">新用户注册</h6>
                                        <p class="mb-0 text-muted">王先生注册了系统账户</p>
                                        <small class="text-muted">10分钟前</small>
                                    </div>
                                </div>
                                <div class="d-flex align-items-start border-bottom py-2">
                                    <div class="activity-icon bg-light-success text-success">
                                        <i class='bx bx-check-circle'></i>
                                    </div>
                                    <div class="flex-grow-1 ms-3">
                                        <h6 class="mb-0">审批通过</h6>
                                        <p class="mb-0 text-muted">李经理通过了3个申请</p>
                                        <small class="text-muted">1小时前</small>
                                    </div>
                                </div>
                                <div class="d-flex align-items-start border-bottom py-2">
                                    <div class="activity-icon bg-light-warning text-warning">
                                        <i class='bx bx-cog'></i>
                                    </div>
                                    <div class="flex-grow-1 ms-3">
                                        <h6 class="mb-0">系统配置更新</h6>
                                        <p class="mb-0 text-muted">张管理员更新了费用设置</p>
                                        <small class="text-muted">2小时前</small>
                                    </div>
                                </div>
                                <div class="d-flex align-items-start border-bottom py-2">
                                    <div class="activity-icon bg-light-info text-info">
                                        <i class='bx bx-data'></i>
                                    </div>
                                    <div class="flex-grow-1 ms-3">
                                        <h6 class="mb-0">数据备份</h6>
                                        <p class="mb-0 text-muted">系统自动完成每日备份</p>
                                        <small class="text-muted">今天 03:00</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

        </div>
    </div>
    <!--end page wrapper -->
    <!--start overlay-->
    <div class="overlay toggle-icon"></div>
    <!--end overlay-->
    <!--Start Back To Top Button-->
    <a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
    <!--End Back To Top Button-->
    <footer class="page-footer">
        <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 系统管理平台. All right reserved.</p>
    </footer>
</div>
<!--end wrapper-->
<!-- Bootstrap JS -->
<script src="./assets/js/bootstrap.bundle.min.js"></script>
<!--plugins-->
<script src="./assets/js/jquery.min.js"></script>
<script src="./assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="./assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="./assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'admin_home.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 更新服务器时间
        function updateServerTime() {
            const now = new Date();
            const timeString = now.getHours().toString().padStart(2, '0') + ':' +
                now.getMinutes().toString().padStart(2, '0') + ':' +
                now.getSeconds().toString().padStart(2, '0');
            $('.server-time').text(timeString);
        }

        setInterval(updateServerTime, 1000);
        updateServerTime();

        // 进度圈样式
        $('.progress-circle').each(function() {
            var value = $(this).data('value');
            var left = $(this).find('.progress-left .progress-bar');
            var right = $(this).find('.progress-right .progress-bar');
            var valueText = $(this).find('.progress-value');

            if (value <= 50) {
                right.css('transform', 'rotate(' + (value * 3.6) + 'deg)');
            } else {
                right.css('transform', 'rotate(180deg)');
                left.css('transform', 'rotate(' + ((value - 50) * 3.6) + 'deg)');
            }
        });
    });
</script>
<style>
    .progress-circle {
        width: 100px;
        height: 100px;
        line-height: 100px;
        background: none;
        margin: 0 auto;
        box-shadow: none;
        position: relative;
    }
    .progress-circle:after {
        content: "";
        width: 100%;
        height: 100%;
        border-radius: 50%;
        border: 10px solid #f2f2f2;
        position: absolute;
        top: 0;
        left: 0;
    }
    .progress-circle > span {
        width: 50%;
        height: 100%;
        overflow: hidden;
        position: absolute;
        top: 0;
        z-index: 1;
    }
    .progress-circle .progress-left {
        left: 0;
    }
    .progress-circle .progress-bar {
        width: 100%;
        height: 100%;
        background: none;
        border-width: 10px;
        border-style: solid;
        position: absolute;
        top: 0;
        border-color: #14abef;
    }
    .progress-circle .progress-left .progress-bar {
        left: 100%;
        border-top-right-radius: 50px;
        border-bottom-right-radius: 50px;
        border-left: 0;
        -webkit-transform-origin: center left;
        transform-origin: center left;
    }
    .progress-circle .progress-right .progress-bar {
        left: -100%;
        border-top-left-radius: 50px;
        border-bottom-left-radius: 50px;
        border-right: 0;
        -webkit-transform-origin: center right;
        transform-origin: center right;
    }
    .progress-circle .progress-value {
        display: flex;
        border-radius: 50%;
        font-size: 24px;
        text-align: center;
        line-height: 20px;
        align-items: center;
        justify-content: center;
        height: 100%;
        font-weight: 600;
        color: #495057;
    }
    .progress-circle .progress-value div {
        margin-top: 10px;
    }
    .progress-circle .progress-value span {
        font-size: 12px;
        text-transform: uppercase;
    }
</style>
</body>
</html>