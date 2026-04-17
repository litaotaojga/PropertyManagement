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
    String residentName = (String) session.getAttribute("residentName");
    String roomNumber = (String) session.getAttribute("roomNumber");
    String communityName = (String) session.getAttribute("communityName");

    // 验证角色
    if (role == null || role != 2) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 仅设置默认的居民姓名，房号和小区保留 null（未入住状态）
    if (residentName == null) residentName = username;
    // 不再设置默认房号和小区，保持原始值（可能为 null）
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
    <title>住户中心 - 理性物业管理系统</title>
    <style>
        .metismenu ul a .bx-right-arrow-alt { display: none; }
        .metismenu ul a { padding-left: 30px !important; }
        .metismenu .has-arrow::after { display: none !important; }
        .stat-card { transition: all 0.3s ease; }
        .stat-card:hover { transform: translateY(-5px); box-shadow: 0 5px 15px rgba(0,0,0,0.1); }
        .service-card {
            text-decoration: none;
            color: inherit;
            display: block;
            padding: 15px;
            border-radius: 8px;
            transition: all 0.3s;
        }
        .service-card:hover {
            background-color: #f8f9fa;
            transform: translateY(-5px);
        }
        .service-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            color: white;
            font-size: 24px;
        }
        .info-box {
            display: flex;
            align-items: center;
        }
        .timeline {
            position: relative;
            padding-left: 30px;
            list-style: none;
        }
        .timeline-item {
            position: relative;
            padding-bottom: 20px;
            border-left: 2px solid #dee2e6;
        }
        .timeline-item:last-child {
            padding-bottom: 0;
        }
        .timeline-marker {
            position: absolute;
            left: -8px;
            top: 0;
            width: 14px;
            height: 14px;
            border-radius: 50%;
            background-color: #14abef;
            border: 2px solid white;
        }
        .timeline-content {
            padding-left: 15px;
        }
        .timeline-item:nth-child(2) .timeline-marker {
            background-color: #ffc107;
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
        .alert-warning-custom {
            background-color: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 4px;
        }
        .alert-warning-custom i {
            color: #ffc107;
            margin-right: 8px;
        }
    </style>
</head>

<body>
<!--wrapper-->
<div class="wrapper">
    <!--sidebar wrapper -->
    <div class="sidebar-wrapper" data-simplebar="true">
        <div class="sidebar-header">
            <div><img src="./assets/images/logo-icon.png" class="logo-icon" alt="logo icon"></div>
            <div><h4 class="logo-text">住户中心</h4></div>
            <div class="toggle-icon ms-auto"><i class='bx bx-arrow-to-left'></i></div>
        </div>
        <!--navigation-->
        <ul class="metismenu" id="menu">
            <li>
                <a href="resident_home.jsp" class="active">
                    <div class="parent-icon"><i class='bx bx-home-circle'></i></div>
                    <div class="menu-title">个人首页</div>
                </a>
            </li>

            <li class="menu-label">费用服务</li>
            <li>
                <a href="resident_fee_payment.jsp">
                    <div class="parent-icon"><i class='bx bx-credit-card'></i></div>
                    <div class="menu-title">在线缴费</div>
                </a>
            </li>

            <li class="menu-label">维修服务</li>
            <li>
                <a href="resident_repair_request.jsp">
                    <div class="parent-icon"><i class='bx bx-wrench'></i></div>
                    <div class="menu-title">我要报修</div>
                </a>
            </li>
            <li>
                <a href="resident_repair_history.jsp">
                    <div class="parent-icon"><i class='bx bx-list-check'></i></div>
                    <div class="menu-title">维修记录</div>
                </a>
            </li>

            <li class="menu-label">社区互动</li>
            <li>
                <a href="resident_complaint.jsp">
                    <div class="parent-icon"><i class='bx bx-message-error'></i></div>
                    <div class="menu-title">投诉建议</div>
                </a>
            </li>
            <li>
                <a href="resident_notice_list.jsp">
                    <div class="parent-icon"><i class='bx bx-notification'></i></div>
                    <div class="menu-title">小区公告</div>
                </a>
            </li>
            <li>
                <a href="resident_visitor.jsp">
                    <div class="parent-icon"><i class='bx bx-user-plus'></i></div>
                    <div class="menu-title">访客预约</div>
                </a>
            </li>

            <li class="menu-label">个人设置</li>
            <li>
                <a href="resident_profile.jsp">
                    <div class="parent-icon"><i class="bx bx-user-circle"></i></div>
                    <div class="menu-title">个人资料</div>
                </a>
            </li>
            <li>
                <a href="resident_settings.jsp">
                    <div class="parent-icon"><i class='bx bx-cog'></i></div>
                    <div class="menu-title">系统设置</div>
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
                <div class="mobile-toggleMenu"><i class='bx bx-menu'></i></div>
                <div class="search-bar flex-grow-1">
                    <div class="position-relative search-bar-box">
                        <input type="text" class="form-control search-control" placeholder="搜索公告、费用...">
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
                                        <a href="resident_fee_payment.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-cosmic text-white"><i class='bx bx-credit-card'></i></div>
                                            <div class="app-title">在线缴费</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="resident_repair_request.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-burning text-white"><i class='bx bx-wrench'></i></div>
                                            <div class="app-title">我要报修</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="resident_complaint.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-lush text-white"><i class='bx bx-message-error'></i></div>
                                            <div class="app-title">投诉建议</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="resident_fee_history.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-kyoto text-dark"><i class='bx bx-history'></i></div>
                                            <div class="app-title">费用记录</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="resident_notice_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-blues text-dark"><i class='bx bx-notification'></i></div>
                                            <div class="app-title">小区公告</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="resident_visitor.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-moonlit text-white"><i class='bx bx-user-plus'></i></div>
                                            <div class="app-title">访客预约</div>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </li>
                        <li class="nav-item dropdown dropdown-large">
                            <a class="nav-link dropdown-toggle dropdown-toggle-nocaret position-relative" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                                <span class="alert-count" id="notification-count">2</span>
                                <i class='bx bx-bell'></i>
                            </a>
                            <div class="dropdown-menu dropdown-menu-end">
                                <a href="javascript:;">
                                    <div class="msg-header">
                                        <p class="msg-header-title">我的通知</p>
                                        <p class="msg-header-clear ms-auto">标记全部已读</p>
                                    </div>
                                </a>
                                <div class="header-notifications-list" id="notification-list">
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-warning text-warning">
                                                <i class="bx bx-money"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">费用提醒<span class="msg-time float-end">昨天</span></h6>
                                                <p class="msg-info">本月物业费缴纳截止：01-31</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-success text-success">
                                                <i class="bx bx-wrench"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">维修通知<span class="msg-time float-end">前天</span></h6>
                                                <p class="msg-info">您的报修申请已安排维修</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-info text-info">
                                                <i class="bx bx-notification"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">小区通知<span class="msg-time float-end">3天前</span></h6>
                                                <p class="msg-info">春节期间物业服务时间调整</p>
                                            </div>
                                        </div>
                                    </a>
                                </div>
                                <a href="resident_notification_list.jsp">
                                    <div class="text-center msg-footer">查看所有通知</div>
                                </a>
                            </div>
                        </li>
                    </ul>
                </div>
                <div class="user-box dropdown">
                    <a class="d-flex align-items-center nav-link dropdown-toggle dropdown-toggle-nocaret" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                        <img src="./assets/images/avatars/avatar-4.png" class="user-img" alt="user avatar">
                        <div class="user-info ps-3">
                            <p class="user-name mb-0"><%= residentName %></p>
                            <p class="designattion mb-0">住户
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <br><small class="text-muted"><%= phone %></small>
                                <% } %>
                            </p>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="resident_profile.jsp"><i class="bx bx-user"></i><span>个人资料</span></a></li>
                        <li><a class="dropdown-item" href="resident_settings.jsp"><i class='bx bx-cog'></i><span>系统设置</span></a></li>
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
                            <h3 class="mb-1">欢迎回来，<%= residentName %>！</h3>
                            <p class="mb-0 text-secondary">
                                您的房号：
                                <%
                                    if (roomNumber != null && !roomNumber.trim().isEmpty() && !"null".equals(roomNumber)) {
                                %>
                                <%= roomNumber %>
                                <%
                                } else {
                                %>
                                <span class="text-warning">你还未办理入住登记，请前往物业办事处办理</span>
                                <%
                                    }
                                %>
                                | 小区：
                                <%
                                    if (communityName != null && !communityName.trim().isEmpty() && !"null".equals(communityName)) {
                                %>
                                <%= communityName %>
                                <%
                                } else {
                                %>
                                <span class="text-warning">未知</span>
                                <%
                                    }
                                %>
                            </p>
                        </div>
                        <div class="widgets-icons-2 rounded-circle bg-gradient-cosmic text-white">
                            <i class='bx bx-home-alt'></i>
                        </div>
                    </div>
                    <div class="row mt-4">
                        <div class="col-md-4">
                            <div class="info-box">
                                <i class="bx bx-home text-primary fs-1"></i>
                                <div class="ms-3">
                                    <h6 class="mb-0">房屋状态</h6>
                                    <p class="mb-0">
                                        <%
                                            if (roomNumber != null && !roomNumber.trim().isEmpty()) {
                                                out.print("正常居住");
                                            } else {
                                                out.print("<span class='text-warning'>未入住</span>");
                                            }
                                        %>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="info-box">
                                <i class="bx bx-calendar-check text-success fs-1"></i>
                                <div class="ms-3">
                                    <h6 class="mb-0">物业费</h6>
                                    <p class="mb-0">
                                        <%
                                            if (roomNumber != null && !roomNumber.trim().isEmpty()) {
                                                out.print("¥350/月");
                                            } else {
                                                out.print("--");
                                            }
                                        %>
                                    </p>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="info-box">
                                <i class="bx bx-phone text-info fs-1"></i>
                                <div class="ms-3">
                                    <h6 class="mb-0">物业电话</h6>
                                    <p class="mb-0">400-123-4567</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 重要提醒和费用状态 -->
            <div class="row">
                <div class="col-lg-4">
                    <div class="card bg-primary text-white">
                        <div class="card-body">
                            <h5 class="card-title">重要提醒</h5>
                            <div class="mt-3">
                                <p>
                                    <i class="bx bx-bell me-2"></i>
                                    本月物业费缴纳截止：<span id="feeDeadline">01-31</span>
                                </p>
                                <p>
                                    <i class="bx bx-info-circle me-2"></i>
                                    小区停水通知：<span id="waterCutNotice">明天 09:00-17:00</span>
                                </p>
                                <p>
                                    <i class="bx bx-calendar-event me-2"></i>
                                    春节活动：<span id="activityNotice">社区联欢会 02-10</span>
                                </p>
                                <a href="resident_notice_list.jsp" class="btn btn-light mt-2">查看所有通知</a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-8">
                    <div class="card radius-10">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <h6 class="mb-0">我的费用状态</h6>
                                </div>
                                <div class="dropdown ms-auto">
                                    <a class="dropdown-toggle dropdown-toggle-nocaret" href="#" data-bs-toggle="dropdown">
                                        <i class='bx bx-dots-horizontal-rounded font-22 text-option'></i>
                                    </a>
                                    <ul class="dropdown-menu">
                                        <li><a class="dropdown-item" href="resident_fee_payment.jsp">立即缴费</a></li>
                                        <li><a class="dropdown-item" href="resident_fee_history.jsp">查看历史</a></li>
                                    </ul>
                                </div>
                            </div>
                            <div class="table-responsive mt-3">
                                <%
                                    if (roomNumber != null && !roomNumber.trim().isEmpty()) {
                                %>
                                <table class="table align-middle mb-0">
                                    <thead class="table-light">
                                    <tr>
                                        <th>费用类型</th>
                                        <th>本期金额</th>
                                        <th>缴费状态</th>
                                        <th>截止日期</th>
                                        <th>操作</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <tr>
                                        <td>物业费</td>
                                        <td>¥350.00</td>
                                        <td><span class="badge bg-light-success text-success w-100">已缴</span></td>
                                        <td>01-31</td>
                                        <td><a href="resident_fee_detail.jsp?id=1" class="btn btn-sm btn-outline-primary">详情</a></td>
                                    </tr>
                                    <tr>
                                        <td>水费</td>
                                        <td>¥85.50</td>
                                        <td><span class="badge bg-light-warning text-warning w-100">待缴</span></td>
                                        <td>01-25</td>
                                        <td><a href="resident_fee_payment.jsp?type=water" class="btn btn-sm btn-outline-primary">缴费</a></td>
                                    </tr>
                                    <tr>
                                        <td>电费</td>
                                        <td>¥120.80</td>
                                        <td><span class="badge bg-light-success text-success w-100">已缴</span></td>
                                        <td>01-20</td>
                                        <td><a href="resident_fee_detail.jsp?id=3" class="btn btn-sm btn-outline-primary">详情</a></td>
                                    </tr>
                                    <tr>
                                        <td>停车费</td>
                                        <td>¥200.00</td>
                                        <td><span class="badge bg-light-danger text-danger w-100">逾期</span></td>
                                        <td>01-15</td>
                                        <td><a href="resident_fee_payment.jsp?type=parking" class="btn btn-sm btn-outline-primary">缴费</a></td>
                                    </tr>
                                    </tbody>
                                </table>
                                <%
                                } else {
                                %>
                                <div class="alert-warning-custom">
                                    <i class='bx bx-info-circle'></i>
                                    您尚未办理入住登记，暂无法查看费用详情。请携带相关证件到物业服务中心办理入住。
                                </div>
                                <%
                                    }
                                %>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 快捷服务 -->
            <div class="row mt-4">
                <div class="col-12">
                    <div class="card radius-10">
                        <div class="card-header">
                            <h5>快捷服务</h5>
                        </div>
                        <div class="card-body">
                            <div class="row g-3">
                                <div class="col-md-2">
                                    <a href="resident_fee_payment.jsp" class="service-card text-center">
                                        <div class="service-icon bg-primary">
                                            <i class='bx bx-credit-card'></i>
                                        </div>
                                        <h6 class="mt-2">在线缴费</h6>
                                    </a>
                                </div>
                                <div class="col-md-2">
                                    <a href="resident_repair_request.jsp" class="service-card text-center">
                                        <div class="service-icon bg-warning">
                                            <i class='bx bx-wrench'></i>
                                        </div>
                                        <h6 class="mt-2">我要报修</h6>
                                    </a>
                                </div>
                                <div class="col-md-2">
                                    <a href="resident_complaint.jsp" class="service-card text-center">
                                        <div class="service-icon bg-danger">
                                            <i class='bx bx-message-error'></i>
                                        </div>
                                        <h6 class="mt-2">投诉建议</h6>
                                    </a>
                                </div>
                                <div class="col-md-2">
                                    <a href="resident_visitor.jsp" class="service-card text-center">
                                        <div class="service-icon bg-info">
                                            <i class='bx bx-user-plus'></i>
                                        </div>
                                        <h6 class="mt-2">访客预约</h6>
                                    </a>
                                </div>
                                <div class="col-md-2">
                                    <a href="resident_fee_history.jsp" class="service-card text-center">
                                        <div class="service-icon bg-success">
                                            <i class='bx bx-history'></i>
                                        </div>
                                        <h6 class="mt-2">费用记录</h6>
                                    </a>
                                </div>
                                <div class="col-md-2">
                                    <a href="resident_profile.jsp" class="service-card text-center">
                                        <div class="service-icon bg-secondary">
                                            <i class='bx bx-user-circle'></i>
                                        </div>
                                        <h6 class="mt-2">个人资料</h6>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 维修进展和最新公告 -->
            <div class="row mt-4">
                <div class="col-lg-6">
                    <div class="card radius-10">
                        <div class="card-header">
                            <h5>我的报修进度</h5>
                        </div>
                        <div class="card-body">
                            <ul class="timeline">
                                <li class="timeline-item">
                                    <div class="timeline-marker"></div>
                                    <div class="timeline-content">
                                        <h6>卫生间漏水维修</h6>
                                        <p class="text-muted small">提交时间：2024-01-25 10:30</p>
                                        <span class="badge bg-success">已完成</span>
                                    </div>
                                </li>
                                <li class="timeline-item">
                                    <div class="timeline-marker"></div>
                                    <div class="timeline-content">
                                        <h6>空调不制冷</h6>
                                        <p class="text-muted small">提交时间：2024-01-26 14:20</p>
                                        <span class="badge bg-warning">处理中</span>
                                    </div>
                                </li>
                                <li class="timeline-item">
                                    <div class="timeline-marker" style="background-color: #ffc107;"></div>
                                    <div class="timeline-content">
                                        <h6>门锁故障</h6>
                                        <p class="text-muted small">提交时间：2024-01-28 09:15</p>
                                        <span class="badge bg-primary">已受理</span>
                                    </div>
                                </li>
                            </ul>
                            <a href="resident_repair_history.jsp" class="btn btn-outline-primary w-100 mt-3">查看所有报修记录</a>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="card radius-10">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <h5>最新小区公告</h5>
                            <a href="resident_notice_list.jsp" class="btn btn-sm btn-outline-primary">更多</a>
                        </div>
                        <div class="card-body">
                            <div class="list-group list-group-flush">
                                <a href="resident_notice_detail.jsp?id=1" class="list-group-item list-group-item-action border-0">
                                    <div class="d-flex w-100 justify-content-between">
                                        <h6 class="mb-1">春节期间物业服务时间调整通知</h6>
                                        <small class="text-muted">01-25</small>
                                    </div>
                                    <p class="mb-1">春节期间（2月9日-2月15日）物业服务中心工作时间调整为...</p>
                                </a>
                                <a href="resident_notice_detail.jsp?id=2" class="list-group-item list-group-item-action border-0">
                                    <div class="d-flex w-100 justify-content-between">
                                        <h6 class="mb-1">小区停水通知</h6>
                                        <small class="text-muted">01-24</small>
                                    </div>
                                    <p class="mb-1">因管道维修，明天上午9:00-17:00小区将暂停供水，请提前做好准备...</p>
                                </a>
                                <a href="resident_notice_detail.jsp?id=3" class="list-group-item list-group-item-action border-0">
                                    <div class="d-flex w-100 justify-content-between">
                                        <h6 class="mb-1">社区春节联欢会活动预告</h6>
                                        <small class="text-muted">01-23</small>
                                    </div>
                                    <p class="mb-1">为庆祝春节，社区将于2月10日下午在小区广场举办联欢会...</p>
                                </a>
                                <a href="resident_notice_detail.jsp?id=4" class="list-group-item list-group-item-action border-0">
                                    <div class="d-flex w-100 justify-content-between">
                                        <h6 class="mb-1">关于规范小区停车管理的通知</h6>
                                        <small class="text-muted">01-22</small>
                                    </div>
                                    <p class="mb-1">为进一步规范小区停车秩序，即日起将加强停车管理...</p>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div><!--end row-->

            <!-- 投诉反馈和社区活动 -->
            <div class="row mt-4">
                <div class="col-lg-6">
                    <div class="card radius-10">
                        <div class="card-header">
                            <h5>我的投诉反馈</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table align-middle mb-0">
                                    <thead class="table-light">
                                    <tr>
                                        <th>类型</th>
                                        <th>内容</th>
                                        <th>状态</th>
                                        <th>时间</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <tr>
                                        <td>投诉</td>
                                        <td>小区停车位管理问题</td>
                                        <td><span class="badge bg-light-info text-info w-100">处理中</span></td>
                                        <td>01-26</td>
                                    </tr>
                                    <tr>
                                        <td>建议</td>
                                        <td>增加儿童游乐设施</td>
                                        <td><span class="badge bg-light-success text-success w-100">已采纳</span></td>
                                        <td>01-20</td>
                                    </tr>
                                    <tr>
                                        <td>投诉</td>
                                        <td>电梯经常故障</td>
                                        <td><span class="badge bg-light-success text-success w-100">已解决</span></td>
                                        <td>01-15</td>
                                    </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="text-center mt-3">
                                <a href="resident_complaint.jsp" class="btn btn-outline-primary btn-sm">我要投诉建议</a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="card radius-10">
                        <div class="card-header">
                            <h5>社区活动</h5>
                        </div>
                        <div class="card-body">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <div class="card border-0 bg-light">
                                        <div class="card-body text-center">
                                            <div class="rounded-circle bg-primary text-white d-inline-flex align-items-center justify-content-center mb-3" style="width: 80px; height: 80px;">
                                                <i class='bx bx-party fs-1'></i>
                                            </div>
                                            <h6>春节联欢会</h6>
                                            <p class="text-muted small">2024-02-10 下午</p>
                                            <a href="resident_activity_detail.jsp?id=1" class="btn btn-sm btn-outline-primary">查看详情</a>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="card border-0 bg-light">
                                        <div class="card-body text-center">
                                            <div class="rounded-circle bg-success text-white d-inline-flex align-items-center justify-content-center mb-3" style="width: 80px; height: 80px;">
                                                <i class='bx bx-recycle fs-1'></i>
                                            </div>
                                            <h6>垃圾分类宣传</h6>
                                            <p class="text-muted small">2024-02-15 全天</p>
                                            <a href="resident_activity_detail.jsp?id=2" class="btn btn-sm btn-outline-primary">查看详情</a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="text-center mt-3">
                                <a href="resident_activity_list.jsp" class="btn btn-outline-primary btn-sm">查看所有活动</a>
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
        <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 住户服务平台. All right reserved.</p>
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
            if ($(this).attr('href') === 'resident_home.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 更新通知数量
        function updateNotificationCount() {
            const unreadCount = 2; // 这里应该从服务器获取
            const notificationCountEl = document.getElementById('notification-count');
            notificationCountEl.textContent = unreadCount;
            if (unreadCount === 0) {
                notificationCountEl.style.display = 'none';
            } else {
                notificationCountEl.style.display = 'inline';
            }
        }

        // 模拟实时数据更新
        function updateRealTimeData() {
            // 这里应该是从服务器获取实时数据的AJAX请求
            // 暂时使用模拟数据
            const now = new Date();
            const timeString = now.getHours().toString().padStart(2, '0') + ':' +
                now.getMinutes().toString().padStart(2, '0') + ':' +
                now.getSeconds().toString().padStart(2, '0');

            // 更新重要提醒
            const feeDeadline = new Date();
            feeDeadline.setDate(feeDeadline.getDate() + 3); // 3天后截止
            document.getElementById('feeDeadline').textContent =
                (feeDeadline.getMonth() + 1).toString().padStart(2, '0') + '-' +
                feeDeadline.getDate().toString().padStart(2, '0');
        }

        // 初始化
        updateNotificationCount();
        updateRealTimeData();

        // 每30秒更新一次数据
        setInterval(updateRealTimeData, 30000);

        // 服务卡片悬停效果
        $('.service-card').hover(
            function() {
                $(this).css('transform', 'translateY(-5px)');
            },
            function() {
                $(this).css('transform', 'translateY(0)');
            }
        );

        // 快速操作卡片悬停效果
        $('.quick-action-card').hover(
            function() {
                $(this).css('transform', 'translateY(-5px)');
            },
            function() {
                $(this).css('transform', 'translateY(0)');
            }
        );
    });
</script>
</body>
</html>