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
    if (role == null || role != 0) {
        response.sendRedirect("access_denied.jsp");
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
    <!--sidebar wrapper -->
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
                    <li><a href="manager_repair_progress.jsp"><i class='bx bx-right-arrow-alt'></i>进度跟踪</a></li>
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
    <!--start header -->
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
            <!-- 主体区域 -->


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
        var ctx = document.getElementById('feeChart').getContext('2d');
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

        // 待办事项操作
        $('.form-check-input').change(function() {
            if ($(this).is(':checked')) {
                $(this).next('label').addClass('text-decoration-line-through text-muted');
            } else {
                $(this).next('label').removeClass('text-decoration-line-through text-muted');
            }
        });

        function clearCompleted() {
            $('.form-check-input:checked').each(function() {
                $(this).closest('.d-flex').remove();
            });
        }

        window.clearCompleted = clearCompleted;
    });
</script>
</body>
</html>