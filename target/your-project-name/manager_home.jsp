<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gzsz.util.DBUtil, java.util.Map, java.util.List, java.util.ArrayList" %>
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
    if (role == null || role != 0) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 确保 session 中包含 userId（若登录时未存入，则从数据库获取）
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        Map<String, Object> userInfo = DBUtil.getUserInfo(username);
        if (userInfo != null) {
            userId = (Integer) userInfo.get("id");
            session.setAttribute("userId", userId);
            if (phone == null) {
                phone = (String) userInfo.get("phone");
                session.setAttribute("phone", phone);
            }
        }
    }
    // 获取当前物业管理员管辖的小区列表
    List<Integer> communityIds = DBUtil.getAdminCommunities(userId);
    String communityNames = "";
    if (communityIds != null && !communityIds.isEmpty()) {
        List<String> nameList = new ArrayList<>();
        for (int cid : communityIds) {
            String name = DBUtil.getCommunityNameById(cid);
            nameList.add(name);
        }
        communityNames = String.join("、", nameList);
    } else {
        communityNames = "无管辖小区";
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
    <title>物业管理人员 - 理性物业管理系统</title>
    <style>
        .metismenu ul a .bx-right-arrow-alt { display: none; }
        .metismenu ul a { padding-left: 30px !important; }
        .metismenu .has-arrow::after { display: none !important; }
        .stat-card { transition: all 0.3s ease; }
        .stat-card:hover { transform: translateY(-5px); box-shadow: 0 5px 15px rgba(0,0,0,0.1); }
        .quick-action-icon {
            width: 60px; height: 60px; border-radius: 12px; display: flex;
            align-items: center; justify-content: center; margin: 0 auto 15px; font-size: 24px;
        }
        .repair-status { width: 12px; height: 12px; border-radius: 50%; display: inline-block; margin-right: 5px; }
        .status-pending { background-color: #ffc107; }
        .status-processing { background-color: #0dcaf0; }
        .status-completed { background-color: #198754; }
    </style>
</head>

<body>
<!--wrapper-->
<div class="wrapper">
    <!--sidebar wrapper（与公共头部完全一致）-->
    <div class="sidebar-wrapper" data-simplebar="true">
        <div class="sidebar-header">
            <div><img src="./assets/images/logo-icon.png" class="logo-icon" alt="logo icon"></div>
            <div><h4 class="logo-text">物业管理</h4></div>
            <div class="toggle-icon ms-auto"><i class='bx bx-arrow-to-left'></i></div>
        </div>
        <!--navigation-->
        <ul class="metismenu" id="menu">
            <li>
                <a href="manager_home.jsp" class="active">
                    <div class="parent-icon"><i class='bx bx-home-circle'></i></div>
                    <div class="menu-title">工作台</div>
                </a>
            </li>

            <li class="menu-label">住户管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class="bx bx-user"></i></div>
                    <div class="menu-title">住户管理</div>
                </a>
                <ul>
                    <li><a href="manager_resident_add.jsp"><i class='bx bx-right-arrow-alt'></i>入住办理</a></li>
                    <li><a href="manager_visitor_manage.jsp"><i class='bx bx-right-arrow-alt'></i>预定办理</a></li>
                    <li><a href="manager_owner_list.jsp"><i class='bx bx-right-arrow-alt'></i>业主信息</a></li>
                </ul>
            </li>
            <li class="menu-label">系统管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-buildings'></i></div>
                    <div class="menu-title">小区管理</div>
                </a>
                <ul>
                    <li><a href="manager_building_manage.jsp"><i class='bx bx-right-arrow-alt'></i>楼栋管理</a></li>
                    <li><a href="manager_room_manage.jsp"><i class='bx bx-right-arrow-alt'></i>房间管理</a></li>
                    <li><a href="manager_park_manage.jsp"><i class='bx bx-right-arrow-alt'></i>车位管理</a></li>
                </ul>
            </li>

            <li class="menu-label">费用管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-money'></i></div>
                    <div class="menu-title">费用管理</div>
                </a>
                <ul>
                    <li><a href="manager_fee_water.jsp"><i class='bx bx-right-arrow-alt'></i>水费</a></li>
                    <li><a href="manager_fee_electricity.jsp"><i class='bx bx-right-arrow-alt'></i>电费</a></li>
                    <li><a href="manager_fee_park.jsp"><i class='bx bx-right-arrow-alt'></i>停车费</a></li>
                    <li><a href="manager_fee_maintenance.jsp"><i class='bx bx-right-arrow-alt'></i>维修费</a></li>
                </ul>
            </li>

            <li class="menu-label">维修管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-wrench'></i></div>
                    <div class="menu-title">维修管理</div>
                </a>
                <ul>
                    <li><a href="manager_repair_list.jsp"><i class='bx bx-right-arrow-alt'></i>报修列表</a></li>
                    <li><a href="manager_repair_assign.jsp"><i class='bx bx-right-arrow-alt'></i>维修派单</a></li>
                    <li><a href="manager_facility_manage.jsp"><i class='bx bx-right-arrow-alt'></i>设施管理</a></li>
                </ul>
            </li>

            <li>
                <a href="manager_complaint_list.jsp">
                    <div class="parent-icon"><i class='bx bx-message-error'></i></div>
                    <div class="menu-title">投诉建议</div>
                </a>
            </li>

            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-notification'></i></div>
                    <div class="menu-title">公告通知</div>
                </a>
                <ul>
                    <li><a href="manager_notice_list.jsp"><i class='bx bx-right-arrow-alt'></i>公告列表</a></li>
                    <li><a href="manager_notice_add.jsp"><i class='bx bx-right-arrow-alt'></i>发布公告</a></li>
                    <li><a href="manager_notice_send.jsp"><i class='bx bx-right-arrow-alt'></i>发送通知</a></li>
                </ul>
            </li>

            <li class="menu-label">统计报表</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-chart'></i></div>
                    <div class="menu-title">报表统计</div>
                </a>
                <ul>
                    <li><a href="manager_report_export.jsp"><i class='bx bx-right-arrow-alt'></i>报表导出</a></li>
                </ul>
            </li>

            <li>
                <a href="manager_task_list.jsp">
                    <div class="parent-icon"><i class='bx bx-task'></i></div>
                    <div class="menu-title">我的任务</div>
                </a>
            </li>

            <li class="menu-label">个人设置</li>
            <li>
                <a href="manager_profile.jsp">
                    <div class="parent-icon"><i class="bx bx-user-circle"></i></div>
                    <div class="menu-title">个人资料</div>
                </a>
            </li>
        </ul>
        <!--end navigation-->
    </div>
    <!--end sidebar wrapper -->

    <!--start header（与公共头部完全一致）-->
    <header>
        <div class="topbar d-flex align-items-center">
            <nav class="navbar navbar-expand">
                <div class="mobile-toggle-menu"><i class='bx bx-menu'></i></div>
                <div class="search-bar flex-grow-1">
                    <div class="position-relative search-bar-box">
                        <input type="text" class="form-control search-control" placeholder="搜索住户、费用、报修...">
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
                                        <a href="manager_resident_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-cosmic text-white"><i class='bx bx-user'></i></div>
                                            <div class="app-title">住户管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_fee_collect.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-burning text-white"><i class='bx bx-money'></i></div>
                                            <div class="app-title">收费管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_repair_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-lush text-white"><i class='bx bx-wrench'></i></div>
                                            <div class="app-title">维修管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_complaint_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-kyoto text-dark"><i class='bx bx-message-error'></i></div>
                                            <div class="app-title">投诉处理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_notice_add.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-blues text-dark"><i class='bx bx-notification'></i></div>
                                            <div class="app-title">发布公告</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_report_fee.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-moonlit text-white"><i class='bx bx-chart'></i></div>
                                            <div class="app-title">费用报表</div>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        <li class="nav-item dropdown dropdown-large">
                            <a class="nav-link dropdown-toggle dropdown-toggle-nocaret position-relative" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                                <span class="alert-count" id="notification-count">5</span>
                                <i class='bx bx-bell'></i>
                            </a>
                            <div class="dropdown-menu dropdown-menu-end">
                                <a href="javascript:;">
                                    <div class="msg-header">
                                        <p class="msg-header-title">工作通知</p>
                                        <p class="msg-header-clear ms-auto">标记全部已读</p>
                                    </div>
                                </a>
                                <div class="header-notifications-list" id="notification-list">
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-warning text-warning">
                                                <i class="bx bx-wrench"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">新报修申请<span class="msg-time float-end">10分钟前</span></h6>
                                                <p class="msg-info">3栋502室水管漏水</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-danger text-danger">
                                                <i class="bx bx-money"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">费用催缴提醒<span class="msg-time float-end">30分钟前</span></h6>
                                                <p class="msg-info">15户业主费用逾期未缴</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-info text-info">
                                                <i class="bx bx-message-error"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">新投诉建议<span class="msg-time float-end">1小时前</span></h6>
                                                <p class="msg-info">关于小区停车位问题</p>
                                            </div>
                                        </div>
                                    </a>
                                </div>
                                <a href="manager_notification_list.jsp">
                                    <div class="text-center msg-footer">查看所有通知</div>
                                </a>
                            </div>
                        </li>
                    </ul>
                </div>
                <div class="user-box dropdown">
                    <a class="d-flex align-items-center nav-link dropdown-toggle dropdown-toggle-nocaret" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                        <img src="./assets/images/avatars/avatar-3.png" class="user-img" alt="user avatar">
                        <div class="user-info ps-3">
                            <p class="user-name mb-0"><%= username != null ? username : "物业管理员" %></p>
                            <p class="designattion mb-0">物业管理人员
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <br><small class="text-muted"><%= phone %></small>
                                <% } %>
                            </p>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="manager_profile.jsp"><i class="bx bx-user"></i><span>个人资料</span></a></li>
                        <li><a class="dropdown-item" href="manager_task_list.jsp"><i class='bx bx-task'></i><span>我的任务</span></a></li>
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
            <!-- 工作台内容 -->
            <div class="card radius-10 mb-4">
                <div class="card-body">
                    <div class="d-flex align-items-center">
                        <div class="flex-grow-1">
                            <h4 class="mb-1">物业管理中心工作台</h4>
                            <p class="mb-0 text-secondary">物业管理员：<%= username != null ? username : "物业管理员" %> | 管理小区：<%= communityNames %> | 今日待办：8项</p>
                        </div>
                        <div class="widgets-icons-2 rounded-circle bg-gradient-cosmic text-white">
                            <i class='bx bx-home-alt'></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 统计卡片 -->
            <div class="row row-cols-1 row-cols-md-2 row-cols-xl-4">
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-3 border-primary stat-card">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">管理住户</p>
                                    <h4 class="my-1 text-primary" id="resident-count">856</h4>
                                    <p class="mb-0 font-13">已入住 756 户</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-cosmic text-white ms-auto">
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
                                    <p class="mb-0 text-secondary">待处理报修</p>
                                    <h4 class="my-1 text-danger" id="pending-repair">12</h4>
                                    <p class="mb-0 font-13">今日新增 3 条</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-bloody text-white ms-auto">
                                    <i class='bx bx-wrench'></i>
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
                                    <p class="mb-0 text-secondary">本月收费率</p>
                                    <h4 class="my-1 text-success" id="collection-rate">92.5%</h4>
                                    <p class="mb-0 font-13">应收：¥125,800 元</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-ohhappiness text-white ms-auto">
                                    <i class='bx bx-money'></i>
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
                                    <p class="mb-0 text-secondary">待处理投诉</p>
                                    <h4 class="my-1 text-warning" id="pending-complaint">5</h4>
                                    <p class="mb-0 font-13">7天内需处理</p>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-blooker text-white ms-auto">
                                    <i class='bx bx-message-error'></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 费用统计和待办事项 -->
            <div class="row">
                <div class="col-12 col-lg-8">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">本月费用统计</h6>
                                </div>
                                <div class="dropdown ms-auto">
                                    <a class="dropdown-toggle dropdown-toggle-nocaret" href="#" data-bs-toggle="dropdown">
                                        <i class='bx bx-dots-horizontal-rounded font-22 text-option'></i>
                                    </a>
                                    <ul class="dropdown-menu">
                                        <li><a class="dropdown-item" href="manager_report_fee.jsp">详细统计</a></li>
                                        <li><a class="dropdown-item" href="manager_fee_water.jsp">生成账单</a></li>
                                    </ul>
                                </div>
                            </div>
                            <div class="chart-container-1 mt-4">
                                <canvas id="feeChart"></canvas>
                            </div>
                            <div class="row row-cols-1 row-cols-md-3 row-cols-xl-3 g-0 row-group text-center border-top mt-3">
                                <div class="col">
                                    <div class="p-3">
                                        <h5 class="mb-0">¥<span id="total-fee">125,800</span></h5>
                                        <small class="mb-0">本月应收总额</small>
                                    </div>
                                </div>
                                <div class="col">
                                    <div class="p-3">
                                        <h5 class="mb-0">¥<span id="collected-fee">116,400</span></h5>
                                        <small class="mb-0">已收金额</small>
                                    </div>
                                </div>
                                <div class="col">
                                    <div class="p-3">
                                        <h5 class="mb-0"><span id="collection-rate-percent">92.5</span>%</h5>
                                        <small class="mb-0">收费率</small>
                                    </div>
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
                                    <h6 class="mb-0">今日待办</h6>
                                </div>
                                <div class="dropdown ms-auto">
                                    <a class="dropdown-toggle dropdown-toggle-nocaret" href="#" data-bs-toggle="dropdown">
                                        <i class='bx bx-dots-horizontal-rounded font-22 text-option'></i>
                                    </a>
                                    <ul class="dropdown-menu">
                                        <li><a class="dropdown-item" href="manager_task_list.jsp">查看所有</a></li>
                                        <li><a class="dropdown-item" href="javascript:;" onclick="clearCompleted()">清空已完成</a></li>
                                    </ul>
                                </div>
                            </div>
                            <div class="todo-list mt-3">
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-1">
                                        <label class="form-check-label" for="todo-1">
                                            处理3栋502室报修
                                            <br><small class="text-muted">水管漏水 - 紧急</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="manager_repair_detail.jsp?id=1">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">延期</a></li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-2">
                                        <label class="form-check-label" for="todo-2">
                                            催缴15户逾期费用
                                            <br><small class="text-muted">发送催缴通知</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="manager_fee_reminder.jsp">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">延期</a></li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-3">
                                        <label class="form-check-label" for="todo-3">
                                            回复停车位投诉
                                            <br><small class="text-muted">王先生 - 等待回复</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="manager_complaint_detail.jsp?id=3">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">延期</a></li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center border-bottom py-2">
                                    <div class="form-check flex-grow-1">
                                        <input class="form-check-input" type="checkbox" id="todo-4">
                                        <label class="form-check-label" for="todo-4">
                                            审核新住户申请
                                            <br><small class="text-muted">2栋301室 - 新申请</small>
                                        </label>
                                    </div>
                                    <div class="dropdown">
                                        <a href="javascript:;" class="text-dark" data-bs-toggle="dropdown"><i class='bx bx-dots-vertical-rounded'></i></a>
                                        <ul class="dropdown-menu">
                                            <li><a class="dropdown-item" href="manager_resident_detail.jsp?id=4">处理</a></li>
                                            <li><a class="dropdown-item" href="javascript:;">延期</a></li>
                                        </ul>
                                    </div>
                                </div>
                            </div>
                            <div class="text-center mt-3">
                                <a href="manager_task_list.jsp" class="btn btn-outline-primary btn-sm">查看全部待办</a>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 维修进展和快速操作 -->
            <div class="row">
                <div class="col-12 col-lg-6">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">维修进展</h6>
                                </div>
                                <div class="dropdown ms-auto">
                                    <a class="dropdown-toggle dropdown-toggle-nocaret" href="#" data-bs-toggle="dropdown">
                                        <i class='bx bx-dots-horizontal-rounded font-22 text-option'></i>
                                    </a>
                                    <ul class="dropdown-menu">
                                        <li><a class="dropdown-item" href="manager_repair_list.jsp">查看全部</a></li>
                                        <li><a class="dropdown-item" href="manager_repair_assign.jsp">分配维修</a></li>
                                    </ul>
                                </div>
                            </div>
                            <div class="table-responsive mt-3">
                                <table class="table align-middle mb-0">
                                    <thead class="table-light">
                                    实例
                                    <th>房号</th>
                                    <th>问题描述</th>
                                    <th>状态</th>
                                    <th>时间</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <tr>
                                        <td>3栋502</td>
                                        <td>水管漏水</td>
                                        <td><span class="badge bg-light-warning text-warning w-100">待处理</span></td>
                                        <td>今天 10:30</td>
                                    </tr>
                                    <tr>
                                        <td>5栋203</td>
                                        <td>空调不制冷</td>
                                        <td><span class="badge bg-light-info text-info w-100">处理中</span></td>
                                        <td>昨天 14:20</td>
                                    </tr>
                                    <tr>
                                        <td>2栋101</td>
                                        <td>门禁故障</td>
                                        <td><span class="badge bg-light-success text-success w-100">已完成</span></td>
                                        <td>01-25 09:15</td>
                                    </tr>
                                    <tr>
                                        <td>1栋305</td>
                                        <td>电灯不亮</td>
                                        <td><span class="badge bg-light-info text-info w-100">处理中</span></td>
                                        <td>01-25 16:40</td>
                                    </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-12 col-lg-6">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">快速操作</h6>
                                </div>
                            </div>
                            <div class="row row-cols-2 row-cols-lg-3 g-3 mt-3">
                                <div class="col">
                                    <a href="manager_fee_collect.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-primary text-primary">
                                                <i class='bx bx-money'></i>
                                            </div>
                                            <p class="mb-0 mt-2">收费管理</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="manager_repair_assign.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-success text-success">
                                                <i class='bx bx-wrench'></i>
                                            </div>
                                            <p class="mb-0 mt-2">维修派单</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="manager_resident_add.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-warning text-warning">
                                                <i class='bx bx-user-plus'></i>
                                            </div>
                                            <p class="mb-0 mt-2">添加住户</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="manager_notice_add.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-info text-info">
                                                <i class='bx bx-notification'></i>
                                            </div>
                                            <p class="mb-0 mt-2">发布公告</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="manager_complaint_list.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-danger text-danger">
                                                <i class='bx bx-message-error'></i>
                                            </div>
                                            <p class="mb-0 mt-2">投诉处理</p>
                                        </div>
                                    </a>
                                </div>
                                <div class="col">
                                    <a href="manager_report_export.jsp" class="card quick-action-card text-center border">
                                        <div class="card-body">
                                            <div class="quick-action-icon bg-light-dark text-dark">
                                                <i class='bx bx-chart'></i>
                                            </div>
                                            <p class="mb-0 mt-2">生成报表</p>
                                        </div>
                                    </a>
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
        <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 物业管理平台. All right reserved.</p>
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
<script src="./assets/plugins/chartjs/js/Chart.min.js"></script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'manager_home.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 初始化费用图表
        var ctx = document.getElementById('feeChart');
        if (ctx) {
            ctx = ctx.getContext('2d');
            var feeChart = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: ['物业费', '水电费', '停车费', '维修费', '其他费用'],
                    datasets: [{
                        label: '应收金额',
                        data: [65000, 28000, 15000, 12000, 5800],
                        backgroundColor: [
                            'rgba(54, 162, 235, 0.7)',
                            'rgba(75, 192, 192, 0.7)',
                            'rgba(255, 206, 86, 0.7)',
                            'rgba(153, 102, 255, 0.7)',
                            'rgba(255, 159, 64, 0.7)'
                        ],
                        borderColor: [
                            'rgba(54, 162, 235, 1)',
                            'rgba(75, 192, 192, 1)',
                            'rgba(255, 206, 86, 1)',
                            'rgba(153, 102, 255, 1)',
                            'rgba(255, 159, 64, 1)'
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return '¥' + value;
                                }
                            }
                        }
                    }
                }
            });
        }

        // 待办事项操作
        $('.form-check-input').change(function() {
            if ($(this).is(':checked')) {
                $(this).next('label').addClass('text-decoration-line-through text-muted');
            } else {
                $(this).next('label').removeClass('text-decoration-line-through text-muted');
            }
        });

        window.clearCompleted = function() {
            $('.form-check-input:checked').each(function() {
                $(this).closest('.d-flex').remove();
            });
        };
    });
</script>
</body>
</html>