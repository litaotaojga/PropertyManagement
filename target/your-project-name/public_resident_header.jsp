<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // 强制设置响应编码（确保输出为 UTF-8）
    response.setCharacterEncoding("UTF-8");
    response.setContentType("text/html;charset=UTF-8");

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

    // 设置默认值
    if (residentName == null) residentName = username;
    if (roomNumber == null) roomNumber = "1栋1单元101室";
    if (communityName == null) communityName = "阳光小区";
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