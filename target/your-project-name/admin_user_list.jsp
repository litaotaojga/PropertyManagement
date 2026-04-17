<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.sql.Timestamp" %>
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

    // 检查是否已有用户列表数据，如果没有则转发到Servlet
    if (request.getAttribute("userList") == null) {
        RequestDispatcher dispatcher = request.getRequestDispatcher("user?action=list");
        dispatcher.forward(request, response);
        return;
    }

    // 获取统计信息
    int totalUsers = 0, activeUsers = 0, inactiveUsers = 0;
    if (request.getAttribute("totalUsers") != null) {
        totalUsers = (Integer) request.getAttribute("totalUsers");
    }
    if (request.getAttribute("activeUsers") != null) {
        activeUsers = (Integer) request.getAttribute("activeUsers");
    }
    if (request.getAttribute("inactiveUsers") != null) {
        inactiveUsers = (Integer) request.getAttribute("inactiveUsers");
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
    <link href="./assets/plugins/simplebar/css/simplebar.css" rel="stylesheet"/>
    <link href="./assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet"/>
    <link href="./assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet"/>
    <link href="./assets/plugins/datatable/css/dataTables.bootstrap5.min.css" rel="stylesheet"/>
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
    <title>用户列表 - 理性物业管理系统</title>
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

        .table-hover tbody tr:hover {
            background-color: rgba(0, 123, 255, 0.05);
        }

        .action-btn-group .btn {
            margin-right: 5px;
            padding: 0.25rem 0.5rem;
            font-size: 0.875rem;
        }

        .action-btn-group .btn:last-child {
            margin-right: 0;
        }

        .status-badge {
            padding: 0.25rem 0.5rem;
            font-size: 0.75rem;
            border-radius: 0.25rem;
        }

        .status-active {
            background-color: #d1e7dd;
            color: #0f5132;
        }

        .status-inactive {
            background-color: #f8d7da;
            color: #842029;
        }

        .title-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }

        .alert-message {
            position: fixed;
            top: 100px;
            right: 20px;
            z-index: 1050;
            min-width: 300px;
        }

        .empty-data {
            text-align: center;
            color: #6c757d;
            padding: 2rem;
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
                <a href="admin_home.jsp">
                    <div class="parent-icon"><i class='bx bx-home-circle'></i></div>
                    <div class="menu-title">系统概览</div>
                </a>
            </li>

            <li class="menu-label">用户管理</li>
            <li>
                <a href="javascript:;" class="has-arrow active">
                    <div class="parent-icon"><i class="bx bx-group"></i></div>
                    <div class="menu-title">用户管理</div>
                </a>
                <ul>
                    <li><a href="user?action=list" class="active"><i class='bx bx-right-arrow-alt'></i>用户列表</a></li>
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
                    <li><a href="admin_community_add.jsp"><i class='bx bx-right-arrow-alt'></i>添加小区</a></li>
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
                    <li><a href="admin_fee_config.jsp"><i class='bx bx-right-arrow-alt'></i>费用设置</a></li>
                    <li><a href="admin_notice_config.jsp"><i class='bx bx-right-arrow-alt'></i>通知设置</a></li>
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
                    <li><a href="admin_stat_user.jsp"><i class='bx bx-right-arrow-alt'></i>用户统计</a></li>
                    <li><a href="admin_stat_fee.jsp"><i class='bx bx-right-arrow-alt'></i>费用统计</a></li>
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
                                        <a href="user?action=list" class="text-dark">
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
            <!--breadcrumb-->
            <div class="page-breadcrumb d-none d-sm-flex align-items-center mb-3">
                <div class="breadcrumb-title pe-3">用户管理</div>
                <div class="ps-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0 p-0">
                            <li class="breadcrumb-item"><a href="admin_home.jsp"><i class="bx bx-home-alt"></i></a>
                            </li>
                            <li class="breadcrumb-item active" aria-current="page">用户列表</li>
                        </ol>
                    </nav>
                </div>
            </div>
            <!--end breadcrumb-->

            <!-- 操作结果提示 -->
            <%
                String message = (String) request.getAttribute("message");
                String messageType = (String) request.getAttribute("messageType");
                if (message != null) {
            %>
            <div class="alert alert-message alert-<%= "success".equals(messageType) ? "success" : "danger" %> alert-dismissible fade show" role="alert">
                <%= message %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% } %>

            <!-- 用户列表标题和新增按钮 -->
            <div class="title-row">
                <h3 class="mb-0 text-uppercase">用户列表</h3>
                <a href="user_add.jsp" class="btn btn-primary">新增用户</a>
            </div>

            <hr/>

            <!-- 用户统计卡片 -->
            <div class="row row-cols-1 row-cols-md-3 row-cols-xl-3 mb-4">
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-info">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">总用户数</p>
                                    <h4 class="my-1 text-info"><%= totalUsers %></h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-scooter text-white ms-auto">
                                    <i class='bx bx-group'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-success">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">活跃用户</p>
                                    <h4 class="my-1 text-success"><%= activeUsers %></h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-ohhappiness text-white ms-auto">
                                    <i class='bx bx-check-circle'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-warning">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">禁用用户</p>
                                    <h4 class="my-1 text-warning"><%= inactiveUsers %></h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-blooker text-white ms-auto">
                                    <i class='bx bx-x-circle'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <div class="card">
                <div class="card-body">
                    <div class="table-responsive">
                        <table id="userTable" class="table table-striped table-bordered" style="width:100%">
                            <thead>
                            <tr>
                                <th>用户ID</th>
                                <th>用户名</th>
                                <th>联系电话</th>
                                <th>角色</th>
                                <th>状态</th>
                                <th>创建时间</th>
                                <th>最后登录</th>
                                <th>登录次数</th>
                                <th>操作</th>
                            </tr>
                            </thead>
                            <tbody>
                            <%
                                // 从request中获取userList而不是ResultSet
                                List<Map<String, Object>> userList = (List<Map<String, Object>>) request.getAttribute("userList");
                                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

                                if (userList != null && !userList.isEmpty()) {
                                    for (Map<String, Object> user : userList) {
                                        int userId = (Integer) user.get("id");
                                        String dbUsername = (String) user.get("username");
                                        String dbPhone = (String) user.get("phone");
                                        int userRole = (Integer) user.get("role");
                                        int userStatus = (Integer) user.get("status");
                                        Timestamp createTime = (Timestamp) user.get("create_time");
                                        Timestamp lastLoginTime = (Timestamp) user.get("last_login_time");
                                        int loginCount = (Integer) user.get("login_count");

                                        // 转换角色为中文并设置颜色
                                        String roleStr = "";
                                        String roleColorClass = "";
                                        switch (userRole) {
                                            case 0:
                                                roleStr = "物业管理人员";
                                                roleColorClass = "text-primary"; // 蓝色文字
                                                break;
                                            case 1:
                                                roleStr = "系统管理员";
                                                roleColorClass = "text-danger"; // 红色文字
                                                break;
                                            case 2:
                                                roleStr = "住户";
                                                roleColorClass = ""; // 保持默认文字颜色
                                                break;
                                            default:
                                                roleStr = "未知";
                                                roleColorClass = "";
                                        }

                                        // 转换状态为中文
                                        String statusStr = userStatus == 1 ? "正常" : "禁用";
                                        String statusClass = userStatus == 1 ? "status-active" : "status-inactive";

                                        // 格式化时间
                                        String createTimeStr = createTime != null ? sdf.format(createTime) : "";
                                        String lastLoginTimeStr = lastLoginTime != null ? sdf.format(lastLoginTime) : "从未登录";
                            %>
                            <tr>
                                <td><%= userId %></td>
                                <td><strong><%= dbUsername %></strong></td>
                                <td><%= dbPhone != null ? dbPhone : "未设置" %></td>
                                <td>
        <span class="fw-bold <%= roleColorClass %>">
            <%= roleStr %>
        </span>
                                </td>
                                <td><span class="status-badge <%= statusClass %>"><%= statusStr %></span></td>
                                <td><%= createTimeStr %></td>
                                <td><%= lastLoginTimeStr %></td>
                                <td><%= loginCount %></td>
                                <td>
                                    <div class="action-btn-group">
                                        <a href="user?action=edit&id=<%= userId %>" class="btn btn-sm btn-outline-primary" title="编辑">
                                            <i class='bx bx-edit'></i>
                                        </a>
                                        <% if (userStatus == 1) { %>
                                        <a href="javascript:disableUser(<%= userId %>)" class="btn btn-sm btn-outline-warning" title="禁用">
                                            <i class='bx bx-lock-alt'></i>
                                        </a>
                                        <% } else { %>
                                        <a href="javascript:enableUser(<%= userId %>)" class="btn btn-sm btn-outline-success" title="启用">
                                            <i class='bx bx-lock-open-alt'></i>
                                        </a>
                                        <% } %>
                                        <a href="javascript:deleteUser(<%= userId %>)" class="btn btn-sm btn-outline-danger" title="删除">
                                            <i class='bx bx-trash'></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                            <%
                                }
                            } else {
                            %>
                            <tr>
                                <td colspan="9" class="empty-data">
                                    <i class='bx bx-inbox' style="font-size: 48px; margin-bottom: 1rem;"></i>
                                    <p>暂无用户数据</p>
                                    <p class="text-muted">数据库中暂无用户数据或查询失败</p>
                                    <a href="user?action=add" class="btn btn-primary">添加第一条用户</a>
                                </td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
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
<script src="./assets/plugins/datatable/js/jquery.dataTables.min.js"></script>
<script src="./assets/plugins/datatable/js/dataTables.bootstrap5.min.js"></script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'user?action=list' ||
                $(this).attr('href') === 'admin_user_list.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 初始化DataTable
        $('#userTable').DataTable({
            "language": {
                "url": "./assets/plugins/datatable/js/chinese.json"
            },
            "order": [[0, "desc"]],
            "pageLength": 10,
            "lengthMenu": [10, 25, 50, 100]
        });

        // 搜索框功能
        $('.search-control').on('keyup', function() {
            var table = $('#userTable').DataTable();
            table.search(this.value).draw();
        });

        // 自动关闭提示消息
        setTimeout(function() {
            $('.alert-message').fadeOut('slow');
        }, 5000);
    });

    // 用户操作函数
    function disableUser(userId) {
        if (confirm('确定要禁用该用户吗？')) {
            window.location.href = 'user?action=disable&id=' + userId;
        }
    }

    function enableUser(userId) {
        if (confirm('确定要启用该用户吗？')) {
            window.location.href = 'user?action=enable&id=' + userId;
        }
    }

    function deleteUser(userId) {
        if (confirm('确定要删除该用户吗？此操作不可恢复！')) {
            window.location.href = 'user?action=delete&id=' + userId;
        }
    }
</script>
</body>
</html>