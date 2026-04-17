<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gzsz.bean.Community" %>
<%@ page import="com.gzsz.dao.CommunityDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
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

    // 获取查询参数
    String searchKeyword = request.getParameter("searchKeyword");
    String statusFilter = request.getParameter("statusFilter");
    String cityFilter = request.getParameter("cityFilter");

    // 分页参数
    int pageSize = 10;
    int currentPage = 1;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        try {
            currentPage = Integer.parseInt(pageParam);
            if (currentPage < 1) currentPage = 1;
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
    }

    // 获取小区列表数据
    CommunityDAO communityDAO = new CommunityDAO();
    List<Community> communityList = new ArrayList<>();

    if (searchKeyword != null || statusFilter != null || cityFilter != null) {
        // 如果有查询条件，使用带分页的搜索方法
        communityList = communityDAO.searchCommunities(
                searchKeyword,
                statusFilter,
                cityFilter,
                currentPage,
                pageSize
        );
    } else {
        // 获取所有小区（带分页）
        communityList = communityDAO.searchCommunities(
                null, null, null, currentPage, pageSize
        );
    }

    // 获取总记录数
    int totalRecords = communityDAO.getTotalCount(searchKeyword, statusFilter, cityFilter);
    int totalPages = (int) Math.ceil((double) totalRecords / pageSize);

    // 如果当前页超过总页数，重置为最后一页
    if (currentPage > totalPages && totalPages > 0) {
        currentPage = totalPages;
    }
%>
<!doctype html>
<html lang="zh-CN">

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
    <title>系统管理员 - 小区列表 | 理性物业管理系统</title>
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

        /* 新增表格样式 */
        .table-actions { white-space: nowrap; }
        .status-badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 500; }
        .status-active { background-color: #d1fae5; color: #065f46; }
        .status-inactive { background-color: #fee2e2; color: #991b1b; }
        .table-hover tbody tr:hover { background-color: rgba(0,0,0,0.02); }
        .search-form .input-group { max-width: 400px; }
        .stats-card { border-radius: 10px; padding: 20px; margin-bottom: 20px; }
        .stats-icon { width: 60px; height: 60px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 24px; }
        .stats-number { font-size: 28px; font-weight: 700; margin-bottom: 5px; }
        .stats-label { font-size: 14px; color: #6c757d; }
        .pagination .page-item.active .page-link {
            background-color: #0d6efd;
            border-color: #0d6efd;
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
                <a href="javascript:;" class="has-arrow active">
                    <div class="parent-icon"><i class='bx bx-buildings'></i></div>
                    <div class="menu-title">小区管理</div>
                </a>
                <ul>
                    <li><a href="admin_community_list.jsp" class="active"><i class='bx bx-right-arrow-alt'></i>小区列表</a></li>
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
            <!--breadcrumb-->
            <div class="page-breadcrumb d-none d-sm-flex align-items-center mb-3">
                <div class="breadcrumb-title pe-3">小区管理</div>
                <div class="ps-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0 p-0">
                            <li class="breadcrumb-item"><a href="admin_home.jsp"><i class="bx bx-home-alt"></i></a></li>
                            <li class="breadcrumb-item"><a href="javascript:;">系统管理</a></li>
                            <li class="breadcrumb-item active" aria-current="page">小区列表</li>
                        </ol>
                    </nav>
                </div>
                <div class="ms-auto">
                    <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#communityModal" onclick="openAddModal()">
                        <i class="bx bx-plus"></i> 添加小区
                    </button>
                </div>
            </div>
            <!--end breadcrumb-->

            <!-- 统计卡片 -->
            <div class="row mb-4">
                <div class="col-xl-3 col-lg-4 col-md-6">
                    <div class="card stats-card bg-gradient-cosmic">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="stats-icon me-3 text-white">
                                    <i class="bx bx-buildings"></i>
                                </div>
                                <div>
                                    <div class="stats-number text-white">
                                        <%= communityDAO.getTotalCommunities() %>
                                    </div>
                                    <div class="stats-label text-white">小区总数</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-xl-3 col-lg-4 col-md-6">
                    <div class="card stats-card bg-gradient-burning">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="stats-icon me-3 text-white">
                                    <i class="bx bx-home"></i>
                                </div>
                                <div>
                                    <div class="stats-number text-white">
                                        <%= communityDAO.getTotalBuildings() %>
                                    </div>
                                    <div class="stats-label text-white">楼栋总数</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-xl-3 col-lg-4 col-md-6">
                    <div class="card stats-card bg-gradient-lush">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="stats-icon me-3 text-white">
                                    <i class="bx bx-user"></i>
                                </div>
                                <div>
                                    <div class="stats-number text-white">
                                        <%= communityDAO.getTotalResidents() %>
                                    </div>
                                    <div class="stats-label text-white">总住户数</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-xl-3 col-lg-4 col-md-6">
                    <div class="card stats-card bg-gradient-kyoto">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div class="stats-icon me-3 text-white">
                                    <i class="bx bx-area"></i>
                                </div>
                                <div>
                                    <div class="stats-number text-white">
                                        <%= String.format("%.0f", communityDAO.getTotalArea()) %>
                                    </div>
                                    <div class="stats-label text-white">总面积(㎡)</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 搜索和筛选区域 -->
            <div class="card mb-4">
                <div class="card-body">
                    <form method="get" action="admin_community_list.jsp" class="row g-3" id="searchForm">
                        <div class="col-md-4">
                            <label for="searchKeyword" class="form-label">关键词搜索</label>
                            <div class="input-group">
                                <input type="text" class="form-control" id="searchKeyword" name="searchKeyword"
                                       placeholder="搜索小区名称、地址、物业公司..."
                                       value="<%= searchKeyword != null ? searchKeyword : "" %>">
                                <button class="btn btn-outline-secondary" type="submit">
                                    <i class="bx bx-search"></i>
                                </button>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <label for="statusFilter" class="form-label">状态筛选</label>
                            <select class="form-select" id="statusFilter" name="statusFilter">
                                <option value="">全部状态</option>
                                <option value="1" <%= "1".equals(statusFilter) ? "selected" : "" %>>启用</option>
                                <option value="0" <%= "0".equals(statusFilter) ? "selected" : "" %>>停用</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label for="cityFilter" class="form-label">所在城市</label>
                            <select class="form-select" id="cityFilter" name="cityFilter">
                                <option value="">全部城市</option>
                                <%
                                    List<String> cities = communityDAO.getCities();
                                    for (String city : cities) {
                                        boolean selected = city.equals(cityFilter);
                                %>
                                <option value="<%= city %>" <%= selected ? "selected" : "" %>><%= city %></option>
                                <%
                                    }
                                %>
                            </select>
                        </div>
                        <div class="col-md-2 d-flex align-items-end">
                            <button type="submit" class="btn btn-primary me-2">
                                <i class="bx bx-filter"></i> 筛选
                            </button>
                            <button type="button" class="btn btn-outline-secondary" onclick="resetSearch()">
                                <i class="bx bx-refresh"></i> 重置
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- 小区列表表格 -->
            <div class="card">
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table mb-0 table-hover align-middle">
                            <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>小区名称</th>
                                <th>所在地区</th>
                                <th>物业公司</th>
                                <th>物业费</th>
                                <th>楼栋/房间/住户</th>
                                <th>总面积</th>
                                <th>状态</th>
                                <th>创建时间</th>
                                <th>操作</th>
                            </tr>
                            </thead>
                            <tbody>
                            <%
                                if (communityList != null && !communityList.isEmpty()) {
                                    for (Community community : communityList) {
                            %>
                            <tr>
                                <td><%= community.getId() %></td>
                                <td>
                                    <strong><%= community.getCommunityName() %></strong><br>
                                    <small class="text-muted"><%= community.getAddress() %></small>
                                </td>
                                <td>
                                    <%= community.getCity() %> <%= community.getDistrict() %>
                                </td>
                                <td><%= community.getPropertyCompany() != null ? community.getPropertyCompany() : "-" %></td>
                                <td>
                                    <span class="fw-bold">¥<%= String.format("%.2f", community.getPropertyFee()) %></span><br>
                                    <small class="text-muted">元/㎡/月</small>
                                </td>
                                <td>
                                    <%= community.getTotalBuildings() %>栋 /
                                    <%= community.getTotalRooms() %>间 /
                                    <%= community.getTotalResidents() %>户
                                </td>
                                <td>
                                    <span class="fw-bold"><%= String.format("%.0f", community.getTotalArea()) %></span> ㎡
                                </td>
                                <td>
                                        <span class="status-badge <%= community.getStatus() == 1 ? "status-active" : "status-inactive" %>">
                                            <%= community.getStatus() == 1 ? "启用" : "停用" %>
                                        </span>
                                </td>
                                <td>
                                    <%
                                        if (community.getCreateTime() != null) {
                                            java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                                            out.print(sdf.format(community.getCreateTime()));
                                        } else {
                                            out.print("-");
                                        }
                                    %>
                                </td>
                                <td class="table-actions">
                                    <div class="btn-group" role="group">
                                        <!-- 编辑按钮（修改为按钮并添加 data 属性） -->
                                        <button type="button"
                                                class="btn btn-outline-primary btn-sm edit-community"
                                                data-id="<%= community.getId() %>"
                                                data-name="<%= community.getCommunityName() %>"
                                                data-property-company="<%= community.getPropertyCompany() != null ? community.getPropertyCompany() : "" %>"
                                                data-city="<%= community.getCity() %>"
                                                data-district="<%= community.getDistrict() %>"
                                                data-address="<%= community.getAddress() %>"
                                                data-property-fee="<%= community.getPropertyFee() %>"
                                                data-contact-person="<%= community.getContactPerson() != null ? community.getContactPerson() : "" %>"
                                                data-contact-phone="<%= community.getContactPhone() != null ? community.getContactPhone() : "" %>"
                                                data-description='<%= community.getDescription() != null ? community.getDescription().replace("\"", "&quot;") : "" %>'
                                                data-status="<%= community.getStatus() %>"
                                                title="编辑"
                                                onclick="openEditModal(this)">
                                            <i class="bx bx-edit"></i>
                                        </button>
                                        <a href="admin_building_manage.jsp?community_id=<%= community.getId() %>"
                                           class="btn btn-outline-info btn-sm"
                                           title="楼栋管理">
                                            <i class="bx bx-building"></i>
                                        </a>
                                        <button type="button"
                                                class="btn btn-outline-<%= community.getStatus() == 1 ? "warning" : "success" %> btn-sm toggle-status"
                                                data-id="<%= community.getId() %>"
                                                data-status="<%= community.getStatus() %>"
                                                title="<%= community.getStatus() == 1 ? "停用" : "启用" %>">
                                            <i class="bx bx-<%= community.getStatus() == 1 ? "power-off" : "check-circle" %>"></i>
                                        </button>
                                        <button type="button"
                                                class="btn btn-outline-danger btn-sm delete-community"
                                                data-id="<%= community.getId() %>"
                                                data-name="<%= community.getCommunityName() %>"
                                                title="删除">
                                            <i class="bx bx-trash"></i>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                            <%
                                }
                            } else {
                            %>
                            <tr>
                                <td colspan="10" class="text-center py-5">
                                    <div class="text-muted">
                                        <i class="bx bx-building-house display-4"></i>
                                        <h5 class="mt-3">暂无小区数据</h5>
                                        <p>点击右上角"添加小区"按钮创建第一个小区</p>
                                    </div>
                                </td>
                            </tr>
                            <%
                                }
                            %>
                            </tbody>
                        </table>
                    </div>

                    <!-- 分页 -->
                    <%
                        if (totalPages > 1) {
                    %>
                    <nav aria-label="Page navigation" class="mt-4">
                        <ul class="pagination justify-content-center">
                            <li class="page-item <%= currentPage == 1 ? "disabled" : "" %>">
                                <a class="page-link" href="admin_community_list.jsp?page=<%= currentPage-1 %>&searchKeyword=<%= searchKeyword != null ? searchKeyword : "" %>&statusFilter=<%= statusFilter != null ? statusFilter : "" %>&cityFilter=<%= cityFilter != null ? cityFilter : "" %>">
                                    <i class="bx bx-chevron-left"></i>
                                </a>
                            </li>
                            <%
                                int startPage = Math.max(1, currentPage - 2);
                                int endPage = Math.min(totalPages, startPage + 4);

                                for (int i = startPage; i <= endPage; i++) {
                            %>
                            <li class="page-item <%= i == currentPage ? "active" : "" %>">
                                <a class="page-link" href="admin_community_list.jsp?page=<%= i %>&searchKeyword=<%= searchKeyword != null ? searchKeyword : "" %>&statusFilter=<%= statusFilter != null ? statusFilter : "" %>&cityFilter=<%= cityFilter != null ? cityFilter : "" %>">
                                    <%= i %>
                                </a>
                            </li>
                            <%
                                }
                            %>
                            <li class="page-item <%= currentPage == totalPages ? "disabled" : "" %>">
                                <a class="page-link" href="admin_community_list.jsp?page=<%= currentPage+1 %>&searchKeyword=<%= searchKeyword != null ? searchKeyword : "" %>&statusFilter=<%= statusFilter != null ? statusFilter : "" %>&cityFilter=<%= cityFilter != null ? cityFilter : "" %>">
                                    <i class="bx bx-chevron-right"></i>
                                </a>
                            </li>
                        </ul>
                    </nav>
                    <%
                        }
                    %>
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

<!-- 添加/编辑小区模态框 -->
<div class="modal fade" id="communityModal" tabindex="-1" aria-labelledby="communityModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="communityModalLabel">添加小区</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="communityForm">
                    <input type="hidden" id="communityId" name="id">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label for="communityName" class="form-label">小区名称 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="communityName" name="communityName" required>
                        </div>
                        <div class="col-md-6">
                            <label for="propertyCompany" class="form-label">物业公司</label>
                            <input type="text" class="form-control" id="propertyCompany" name="propertyCompany">
                        </div>
                        <div class="col-md-6">
                            <label for="city" class="form-label">城市 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="city" name="city" required>
                        </div>
                        <div class="col-md-6">
                            <label for="district" class="form-label">区/县 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="district" name="district" required>
                        </div>
                        <div class="col-12">
                            <label for="address" class="form-label">详细地址 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="address" name="address" required>
                        </div>
                        <div class="col-md-4">
                            <label for="propertyFee" class="form-label">物业费 (元/㎡/月)</label>
                            <input type="number" step="0.01" class="form-control" id="propertyFee" name="propertyFee" value="0.00">
                        </div>
                        <div class="col-md-4">
                            <label for="contactPerson" class="form-label">联系人</label>
                            <input type="text" class="form-control" id="contactPerson" name="contactPerson">
                        </div>
                        <div class="col-md-4">
                            <label for="contactPhone" class="form-label">联系电话</label>
                            <input type="text" class="form-control" id="contactPhone" name="contactPhone">
                        </div>
                        <div class="col-12">
                            <label for="description" class="form-label">小区描述</label>
                            <textarea class="form-control" id="description" name="description" rows="3"></textarea>
                        </div>
                        <div class="col-md-6">
                            <label for="status" class="form-label">状态</label>
                            <select class="form-select" id="status" name="status">
                                <option value="1">启用</option>
                                <option value="0">停用</option>
                            </select>
                        </div>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn btn-primary" id="saveCommunityBtn">保存</button>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS -->
<script src="./assets/js/bootstrap.bundle.min.js"></script>
<!--plugins-->
<script src="./assets/js/jquery.min.js"></script>
<script src="./assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="./assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="./assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<!-- SweetAlert2 for confirm dialogs -->
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'admin_community_list.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
                $(this).parents('.has-arrow').addClass('active');
            }
        });

        // 切换小区状态
        $('.toggle-status').click(function() {
            var communityId = $(this).data('id');
            var currentStatus = $(this).data('status');
            var newStatus = currentStatus == 1 ? 0 : 1;
            var actionText = currentStatus == 1 ? '停用' : '启用';
            var communityName = $(this).closest('tr').find('td:nth-child(2) strong').text();

            Swal.fire({
                title: '确认' + actionText + '小区',
                text: '您确定要' + actionText + '小区"' + communityName + '"吗？',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#3085d6',
                cancelButtonColor: '#d33',
                confirmButtonText: '确认',
                cancelButtonText: '取消'
            }).then((result) => {
                if (result.isConfirmed) {
                    $.ajax({
                        url: 'CommunityServlet',
                        type: 'POST',
                        data: {
                            method: 'toggleStatus',
                            id: communityId,
                            status: newStatus
                        },
                        success: function(response) {
                            // 尝试解析JSON响应
                            try {
                                // 如果是JSON字符串，则解析
                                if (typeof response === 'string') {
                                    response = JSON.parse(response);
                                }

                                if (response.success) {
                                    Swal.fire(
                                        '操作成功',
                                        response.message,
                                        'success'
                                    ).then(() => {
                                        location.reload();
                                    });
                                } else {
                                    Swal.fire(
                                        '操作失败',
                                        response.message || '请稍后重试',
                                        'error'
                                    );
                                }
                            } catch (e) {
                                // 如果不是JSON，直接显示响应内容
                                Swal.fire(
                                    '操作完成',
                                    response,
                                    'info'
                                ).then(() => {
                                    location.reload();
                                });
                            }
                        },
                        error: function(xhr, status, error) {
                            Swal.fire(
                                '操作失败',
                                '网络错误，请稍后重试：' + error,
                                'error'
                            );
                        }
                    });
                }
            });
        });

        // 删除小区
        $('.delete-community').click(function() {
            var communityId = $(this).data('id');
            var communityName = $(this).data('name');

            Swal.fire({
                title: '确认删除小区',
                text: '您确定要删除小区"' + communityName + '"吗？此操作不可恢复！',
                icon: 'error',
                showCancelButton: true,
                confirmButtonColor: '#d33',
                cancelButtonColor: '#3085d6',
                confirmButtonText: '确认删除',
                cancelButtonText: '取消'
            }).then((result) => {
                if (result.isConfirmed) {
                    $.ajax({
                        url: 'CommunityServlet',
                        type: 'POST',
                        data: {
                            method: 'delete',
                            id: communityId
                        },
                        success: function(response) {
                            // 尝试解析JSON响应
                            try {
                                // 如果是JSON字符串，则解析
                                if (typeof response === 'string') {
                                    response = JSON.parse(response);
                                }

                                if (response.success) {
                                    Swal.fire(
                                        '删除成功',
                                        response.message,
                                        'success'
                                    ).then(() => {
                                        location.reload();
                                    });
                                } else {
                                    Swal.fire(
                                        '删除失败',
                                        response.message || '请稍后重试',
                                        'error'
                                    );
                                }
                            } catch (e) {
                                // 如果不是JSON，直接显示响应内容
                                Swal.fire(
                                    '操作完成',
                                    response,
                                    'info'
                                ).then(() => {
                                    location.reload();
                                });
                            }
                        },
                        error: function(xhr, status, error) {
                            Swal.fire(
                                '删除失败',
                                '网络错误，请稍后重试：' + error,
                                'error'
                            );
                        }
                    });
                }
            });
        });

        // 导出功能
        $('#exportBtn').click(function() {
            var searchParams = new URLSearchParams(window.location.search);
            searchParams.set('method', 'export');

            window.location.href = 'CommunityServlet?' + searchParams.toString();
        });

        // 保存小区（新增/编辑）
        $('#saveCommunityBtn').click(function() {
            // 表单验证
            if (!$('#communityForm')[0].checkValidity()) {
                $('#communityForm')[0].reportValidity();
                return;
            }

            var formData = {
                method: $('#communityId').val() ? 'update' : 'add',
                id: $('#communityId').val(),
                communityName: $('#communityName').val(),
                propertyCompany: $('#propertyCompany').val(),
                city: $('#city').val(),
                district: $('#district').val(),
                address: $('#address').val(),
                propertyFee: $('#propertyFee').val(),
                contactPerson: $('#contactPerson').val(),
                contactPhone: $('#contactPhone').val(),
                description: $('#description').val(),
                status: $('#status').val()
            };

            $.ajax({
                url: 'CommunityServlet',
                type: 'POST',
                data: formData,
                dataType: 'json',
                success: function(response) {
                    if (response.success) {
                        Swal.fire({
                            icon: 'success',
                            title: '成功',
                            text: response.message,
                            timer: 1500,
                            showConfirmButton: false
                        }).then(() => {
                            $('#communityModal').modal('hide');
                            location.reload(); // 刷新列表
                        });
                    } else {
                        Swal.fire({
                            icon: 'error',
                            title: '失败',
                            text: response.message
                        });
                    }
                },
                error: function(xhr, status, error) {
                    Swal.fire({
                        icon: 'error',
                        title: '网络错误',
                        text: '保存失败，请稍后重试。'
                    });
                }
            });
        });
    });

    // 重置搜索表单
    function resetSearch() {
        document.getElementById('searchKeyword').value = '';
        document.getElementById('statusFilter').value = '';
        document.getElementById('cityFilter').value = '';
        document.getElementById('searchForm').submit();
    }

    // 导出数据
    function exportData() {
        var params = [];
        var searchKeyword = document.getElementById('searchKeyword').value;
        var statusFilter = document.getElementById('statusFilter').value;
        var cityFilter = document.getElementById('cityFilter').value;

        if (searchKeyword) params.push('searchKeyword=' + encodeURIComponent(searchKeyword));
        if (statusFilter) params.push('statusFilter=' + statusFilter);
        if (cityFilter) params.push('cityFilter=' + encodeURIComponent(cityFilter));

        var url = 'CommunityServlet?method=export';
        if (params.length > 0) {
            url += '&' + params.join('&');
        }

        window.location.href = url;
    }

    // 打开添加模态框
    function openAddModal() {
        $('#communityModalLabel').text('添加小区');
        $('#communityForm')[0].reset();
        $('#communityId').val('');
        $('#status').val('1'); // 默认启用
    }

    // 打开编辑模态框，并填充数据
    function openEditModal(btn) {
        $('#communityModalLabel').text('编辑小区');
        $('#communityForm')[0].reset();
        $('#communityId').val($(btn).data('id'));
        $('#communityName').val($(btn).data('name'));
        $('#propertyCompany').val($(btn).data('property-company'));
        $('#city').val($(btn).data('city'));
        $('#district').val($(btn).data('district'));
        $('#address').val($(btn).data('address'));
        $('#propertyFee').val($(btn).data('property-fee'));
        $('#contactPerson').val($(btn).data('contact-person'));
        $('#contactPhone').val($(btn).data('contact-phone'));
        $('#description').val($(btn).data('description'));
        $('#status').val($(btn).data('status'));
        $('#communityModal').modal('show');
    }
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