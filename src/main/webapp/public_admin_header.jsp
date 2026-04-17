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
        response.sendRedirect("access_denied.jsp");
        return;
    }
%>
<!doctype html>
<html lang="en">

<head>
    <!-- Required meta tags -->
    <meta charset="utf-8">
    <meta charset="UTF-8">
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
            <li>
                <a href="change-password.jsp">
                    <div class="parent-icon"><i class="bx bx-lock-alt"></i></div>
                    <div class="menu-title">修改密码</div>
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
                        <li><a class="dropdown-item" href="change-password.jsp"><i class="bx bx-lock-alt"></i><span>修改密码</span></a></li>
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
    <!--end page wrapper -->
    <!--start overlay-->
