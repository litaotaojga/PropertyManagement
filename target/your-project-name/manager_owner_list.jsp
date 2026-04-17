<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    // ==================== 权限检查 ====================
    // 检查用户是否已登录
    String username = (String) session.getAttribute("username");
    if (username == null || username.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }

    Integer role = (Integer) session.getAttribute("role");
    String phone = (String) session.getAttribute("phone");

    // 验证角色（0为管理员，1为普通用户等，根据您的系统设置）
    // 这里假设0是管理员权限，1是业主权限
    if (role == null || role != 0) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 获取请求参数
    String pageParam = request.getParameter("page");
    String keyword = request.getParameter("keyword");
    String searchType = request.getParameter("searchType");

    if (keyword == null) keyword = "";
    if (searchType == null) searchType = "all";

    int currentPage = 1;
    int pageSize = 10;

    try {
        if (pageParam != null && !pageParam.trim().isEmpty()) {
            currentPage = Integer.parseInt(pageParam);
            if (currentPage < 1) currentPage = 1;
        }
    } catch (NumberFormatException e) {
        currentPage = 1;
    }

    // 使用DAO获取真实数据
    try {
        // 检查DAO类是否存在，如果不存在则创建实例
        Object ownerDAO = null;
        try {
            // 尝试使用反射加载DAO类
            Class<?> daoClass = Class.forName("com.gzsz.dao.OwnerDAOImpl");
            ownerDAO = daoClass.newInstance();
        } catch (Exception e) {
            // 如果DAO类不存在，直接使用数据库连接查询
            ownerDAO = null;
        }

        java.util.List<com.gzsz.model.Owner> ownerList = new java.util.ArrayList<>();
        int totalCount = 0;
        int maleCount = 0;
        int femaleCount = 0;
        int newThisMonth = 0;

        if (ownerDAO != null) {
            // 使用DAO获取数据
            com.gzsz.dao.OwnerDAO dao = (com.gzsz.dao.OwnerDAO) ownerDAO;

            if (keyword != null && !keyword.trim().isEmpty()) {
                ownerList = dao.searchOwners(keyword.trim(), searchType, currentPage, pageSize);
            } else {
                ownerList = dao.getAllOwners(currentPage, pageSize);
            }

            totalCount = dao.getTotalCount();
            maleCount = dao.countByGender(1);
            femaleCount = dao.countByGender(2);
            newThisMonth = dao.countNewThisMonth();
        } else {
            // 直接使用DBUtil连接数据库查询
            try {
                com.gzsz.util.DBUtil dbUtil = null;

                // 创建数据库连接并查询
                java.sql.Connection conn = com.gzsz.util.DBUtil.getConnection();
                java.sql.Statement stmt = conn.createStatement();

                // 构建查询条件
                String whereClause = "WHERE status = 1";
                if (keyword != null && !keyword.trim().isEmpty()) {
                    if ("name".equals(searchType)) {
                        whereClause += " AND name LIKE '%" + keyword.trim() + "%'";
                    } else if ("idCard".equals(searchType)) {
                        whereClause += " AND id_card LIKE '%" + keyword.trim() + "%'";
                    } else if ("phone".equals(searchType)) {
                        whereClause += " AND phone LIKE '%" + keyword.trim() + "%'";
                    } else if ("userId".equals(searchType)) {
                        whereClause += " AND user_id LIKE '%" + keyword.trim() + "%'";
                    } else {
                        whereClause += " AND (name LIKE '%" + keyword.trim() + "%' OR id_card LIKE '%" + keyword.trim() + "%' OR phone LIKE '%" + keyword.trim() + "%' OR user_id LIKE '%" + keyword.trim() + "%')";
                    }
                }

                // 计算分页偏移
                int offset = (currentPage - 1) * pageSize;

                // 查询业主列表
                String sql = "SELECT * FROM owner " + whereClause + " ORDER BY id DESC LIMIT " + offset + ", " + pageSize;
                java.sql.ResultSet rs = stmt.executeQuery(sql);

                while (rs.next()) {
                    com.gzsz.model.Owner owner = new com.gzsz.model.Owner();
                    owner.setId(rs.getInt("id"));
                    owner.setUserId(rs.getInt("user_id"));
                    owner.setName(rs.getString("name"));
                    owner.setPhone(rs.getString("phone"));
                    owner.setAddress(rs.getString("address"));
                    owner.setIdCard(rs.getString("id_card"));
                    owner.setEmail(rs.getString("email"));
                    owner.setGender(rs.getInt("gender"));
                    owner.setAge(rs.getInt("age"));
                    owner.setRoomNumber(rs.getString("room_number"));
                    owner.setBuildingNumber(rs.getString("building_number"));
                    owner.setArea(rs.getDouble("area"));
                    owner.setPurchaseDate(rs.getDate("purchase_date"));
                    owner.setStatus(rs.getInt("status"));
                    owner.setCreateTime(rs.getTimestamp("create_time"));
                    owner.setUpdateTime(rs.getTimestamp("update_time"));
                    ownerList.add(owner);
                }
                rs.close();

                // 查询总记录数
                String countSql = "SELECT COUNT(*) as total FROM owner " + whereClause;
                rs = stmt.executeQuery(countSql);
                if (rs.next()) {
                    totalCount = rs.getInt("total");
                }
                rs.close();

                // 查询男性数量
                String maleSql = "SELECT COUNT(*) as count FROM owner WHERE status = 1 AND gender = 1";
                rs = stmt.executeQuery(maleSql);
                if (rs.next()) {
                    maleCount = rs.getInt("count");
                }
                rs.close();

                // 查询女性数量
                String femaleSql = "SELECT COUNT(*) as count FROM owner WHERE status = 1 AND gender = 2";
                rs = stmt.executeQuery(femaleSql);
                if (rs.next()) {
                    femaleCount = rs.getInt("count");
                }
                rs.close();

                // 查询本月新增
                String newSql = "SELECT COUNT(*) as count FROM owner WHERE status = 1 AND MONTH(create_time) = MONTH(CURRENT_DATE()) AND YEAR(create_time) = YEAR(CURRENT_DATE())";
                rs = stmt.executeQuery(newSql);
                if (rs.next()) {
                    newThisMonth = rs.getInt("count");
                }
                rs.close();

                // 关闭连接
                com.gzsz.util.DBUtil.close(null, stmt, conn);

            } catch (Exception dbError) {
                dbError.printStackTrace();
                // 如果数据库查询失败，显示空列表
            }
        }

        // 计算总页数
        int totalPages = (int) Math.ceil((double) totalCount / pageSize);
        if (totalPages == 0) totalPages = 1;

        // 设置请求属性
        request.setAttribute("ownerList", ownerList);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("maleCount", maleCount);
        request.setAttribute("femaleCount", femaleCount);
        request.setAttribute("newThisMonth", newThisMonth);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("keyword", keyword);
        request.setAttribute("searchType", searchType);

    } catch (Exception e) {
        e.printStackTrace();
        // 如果出错，设置空列表
        request.setAttribute("ownerList", new java.util.ArrayList<>());
        request.setAttribute("totalCount", 0);
        request.setAttribute("maleCount", 0);
        request.setAttribute("femaleCount", 0);
        request.setAttribute("newThisMonth", 0);
        request.setAttribute("currentPage", 1);
        request.setAttribute("totalPages", 1);
        request.setAttribute("keyword", "");
        request.setAttribute("searchType", "all");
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
    <title>业主信息管理 - 理性物业管理系统</title>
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
        .owner-avatar {
            width: 40px; height: 40px; border-radius: 50%; background-color: #e9ecef;
            display: flex; align-items: center; justify-content: center; font-weight: bold;
            color: #495057;
        }
        .badge-status { padding: 5px 10px; border-radius: 20px; font-size: 12px; }
        .empty-state {
            padding: 40px;
            text-align: center;
        }
        .empty-state i {
            font-size: 60px;
            margin-bottom: 20px;
            color: #ccc;
        }
        .login-info {
            font-size: 12px;
            color: #6c757d;
        }
        .user-id-badge {
            font-size: 10px;
            padding: 2px 6px;
            background-color: #e3f2fd;
            color: #1976d2;
            border-radius: 10px;
        }
        .table-responsive {
            overflow-x: auto;
        }
        .table th, .table td {
            white-space: nowrap;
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
            <div><h4 class="logo-text">物业管理</h4></div>
            <div class="toggle-icon ms-auto"><i class='bx bx-arrow-to-left'></i></div>
        </div>
        <!--navigation-->
        <ul class="metismenu" id="menu">
            <li>
                <a href="manager_home.jsp">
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
                    <li><a href="manager_owner_list.jsp" class="active"><i class='bx bx-right-arrow-alt'></i>业主信息</a></li>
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
                    <li><a href="manager_report_fee.jsp"><i class='bx bx-right-arrow-alt'></i>费用报表</a></li>
                    <li><a href="manager_report_repair.jsp"><i class='bx bx-right-arrow-alt'></i>维修报表</a></li>
                    <li><a href="manager_report_complaint.jsp"><i class='bx bx-right-arrow-alt'></i>投诉报表</a></li>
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
                        <input type="text" class="form-control search-control" placeholder="搜索业主、手机号..."
                               value="${keyword}" onkeypress="if(event.keyCode==13) searchOwners()">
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
                                        <a href="manager_resident_add.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-cosmic text-white"><i class='bx bx-user-plus'></i></div>
                                            <div class="app-title">入住办理</div>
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
                                <span class="alert-count" id="notification-count">0</span>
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
                                    <div class="text-center p-3">
                                        <p class="text-muted mb-0">暂无新通知</p>
                                    </div>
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
                        <li><a class="dropdown-item" href="change-password.jsp"><i class="bx bx-lock-alt"></i><span>修改密码</span></a></li>
                        <li><a class="dropdown-item" href="manager_task_list.jsp"><i class='bx bx-task'></i><span>我的任务</span></a></li>
                        <li>
                            <div class="dropdown-divider mb-0"></div>
                        </li>
                        <li><a class="dropdown-item" href="logout.jsp"><i class='bx bx-log-out-circle'></i><span>退出登录</span></a></li>
                    </ul>
                </div>
            </nav>
        </div>
    </header>
    <!--end header -->
    <!--start page wrapper -->
    <div class="page-wrapper">
        <div class="page-content">
            <!-- 面包屑导航 -->
            <div class="page-breadcrumb d-none d-sm-flex align-items-center mb-3">
                <div class="breadcrumb-title pe-3">住户管理</div>
                <div class="ps-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0 p-0">
                            <li class="breadcrumb-item"><a href="manager_home.jsp"><i class="bx bx-home-alt"></i></a></li>
                            <li class="breadcrumb-item active" aria-current="page">业主信息</li>
                        </ol>
                    </nav>
                </div>
                <div class="ms-auto">
                    <div class="btn-group">
                        <button type="button" class="btn btn-outline-primary btn-sm" onclick="refreshData()">
                            <i class="bx bx-refresh"></i> 刷新
                        </button>
                    </div>
                </div>
            </div>

            <!-- 统计卡片 -->
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-4 g-3 mb-4">
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-4 border-info">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">业主总数</p>
                                    <h4 class="my-1 text-info">${totalCount}</h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-scooter text-white ms-auto">
                                    <i class="bx bx-user"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-4 border-success">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">男性业主</p>
                                    <h4 class="my-1 text-success">${maleCount}</h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-ohhappiness text-white ms-auto">
                                    <i class="bx bx-male"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-4 border-warning">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">女性业主</p>
                                    <h4 class="my-1 text-warning">${femaleCount}</h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-burning text-white ms-auto">
                                    <i class="bx bx-female"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card radius-10 border-start border-0 border-4 border-danger">
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <div>
                                    <p class="mb-0 text-secondary">本月新增</p>
                                    <h4 class="my-1 text-danger">${newThisMonth}</h4>
                                </div>
                                <div class="widgets-icons-2 rounded-circle bg-gradient-bloody text-white ms-auto">
                                    <i class="bx bx-user-plus"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 搜索和操作区域 -->
            <div class="card">
                <div class="card-body">
                    <form action="manager_owner_list.jsp" method="get" class="row g-3">
                        <div class="col-md-4">
                            <div class="input-group">
                                <input type="text" class="form-control" placeholder="搜索业主..."
                                       name="keyword" value="${keyword}" id="searchKeyword">
                                <button class="btn btn-outline-secondary" type="submit">
                                    <i class="bx bx-search"></i>
                                </button>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <select class="form-select" name="searchType" id="searchType">
                                <option value="all" ${searchType == 'all' ? 'selected' : ''}>全部字段</option>
                                <option value="name" ${searchType == 'name' ? 'selected' : ''}>业主姓名</option>
                                <option value="idCard" ${searchType == 'idCard' ? 'selected' : ''}>身份证号</option>
                                <option value="phone" ${searchType == 'phone' ? 'selected' : ''}>联系电话</option>
                                <option value="userId" ${searchType == 'userId' ? 'selected' : ''}>用户ID</option>
                            </select>
                        </div>
                        <div class="col-md-5 text-end">
                            <button type="button" class="btn btn-primary" onclick="window.location.href='owner_add.jsp'">
                                <i class="bx bx-user-plus"></i>添加业主
                            </button>
                            <button type="button" class="btn btn-success" onclick="exportData()">
                                <i class="bx bx-download"></i>导出数据
                            </button>
                            <button type="button" class="btn btn-outline-info" onclick="refreshData()">
                                <i class="bx bx-refresh"></i>刷新列表
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- 业主列表 -->
            <div class="card">
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-striped table-hover mb-0">
                            <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>业主姓名</th>
                                <th>联系电话</th>
                                <th>地址</th>
                                <th>身份证号</th>
                                <th>邮箱</th>
                                <th>性别</th>
                                <th>房间号</th>
                                <th>楼栋号</th>
                                <th>面积</th>
                                <th>购买日期</th>
                                <th>状态</th>
                                <th>编辑</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:choose>
                                <c:when test="${not empty ownerList && fn:length(ownerList) > 0}">
                                    <c:forEach var="owner" items="${ownerList}" varStatus="status">
                                        <tr>
                                            <td>${owner.id}</td>
                                            <td>
                                                <div class="d-flex align-items-center">
                                                    <div class="owner-avatar me-3">
                                                        <c:choose>
                                                            <c:when test="${not empty owner.name}">
                                                                ${fn:substring(owner.name, 0, 1)}
                                                            </c:when>
                                                            <c:otherwise>
                                                                无
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <div>
                                                        <h6 class="mb-0">${owner.name}</h6>
                                                        <small class="text-muted">用户ID: #${owner.userId}</small>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>${owner.phone}</td>
                                            <td>${owner.address}</td>
                                            <td>
                                                <span class="badge bg-light-secondary">
                                                    <c:choose>
                                                        <c:when test="${fn:length(owner.idCard) > 10}">
                                                            ${fn:substring(owner.idCard, 0, 4)}****${fn:substring(owner.idCard, fn:length(owner.idCard)-4, fn:length(owner.idCard))}
                                                        </c:when>
                                                        <c:otherwise>
                                                            ${owner.idCard}
                                                        </c:otherwise>
                                                    </c:choose>
                                                </span>
                                            </td>
                                            <td>${owner.email}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${owner.gender == 1}">
                                                        <span class="badge bg-light-primary">男</span>
                                                    </c:when>
                                                    <c:when test="${owner.gender == 2}">
                                                        <span class="badge bg-light-danger">女</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-light-secondary">未知</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>${owner.roomNumber}</td>
                                            <td>${owner.buildingNumber}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${owner.area > 0}">
                                                        ${owner.area} m²
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted">未设置</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty owner.purchaseDate}">
                                                        <fmt:formatDate value="${owner.purchaseDate}" pattern="yyyy-MM-dd"/>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted">未设置</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${owner.status == 1}">
                                                        <span class="badge bg-success">正常</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-danger">禁用</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="d-flex">
                                                    <button type="button" class="btn btn-sm btn-outline-info me-2"
                                                            onclick="viewOwner(${owner.id})" title="查看">
                                                        <i class="bx bx-show"></i>
                                                    </button>
                                                    <button type="button" class="btn btn-sm btn-outline-warning me-2"
                                                            onclick="editOwner(${owner.id})" title="编辑">
                                                        <i class="bx bx-edit"></i>
                                                    </button>
                                                    <button type="button" class="btn btn-sm btn-outline-danger"
                                                            onclick="deleteOwner(${owner.id}, '${owner.name}')" title="删除">
                                                        <i class="bx bx-trash"></i>
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="13" class="text-center py-4">
                                            <div class="empty-state">
                                                <i class="bx bx-user-x display-4 text-muted mb-3"></i>
                                                <h5>暂无业主信息</h5>
                                                <p class="text-muted">点击"添加业主"按钮创建新的业主信息</p>
                                            </div>
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                            </tbody>
                        </table>
                    </div>

                    <!-- 分页 -->
                    <c:if test="${totalPages > 1}">
                        <div class="d-flex justify-content-between align-items-center mt-3">
                            <div class="text-muted">
                                显示第 ${(currentPage-1)*10+1} 到
                                    ${currentPage*10 > totalCount ? totalCount : currentPage*10} 条，
                                共 ${totalCount} 条记录
                            </div>
                            <nav aria-label="Page navigation">
                                <ul class="pagination mb-0">
                                    <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                        <a class="page-link" href="?page=${currentPage-1}&keyword=${keyword}&searchType=${searchType}">
                                            <i class="bx bx-chevron-left"></i>
                                        </a>
                                    </li>

                                    <c:forEach begin="1" end="${totalPages}" var="i">
                                        <c:choose>
                                            <c:when test="${i == currentPage}">
                                                <li class="page-item active">
                                                    <span class="page-link">${i}</span>
                                                </li>
                                            </c:when>
                                            <c:otherwise>
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${i}&keyword=${keyword}&searchType=${searchType}">
                                                            ${i}
                                                    </a>
                                                </li>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:forEach>

                                    <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                        <a class="page-link" href="?page=${currentPage+1}&keyword=${keyword}&searchType=${searchType}">
                                            <i class="bx bx-chevron-right"></i>
                                        </a>
                                    </li>
                                </ul>
                            </nav>
                        </div>
                    </c:if>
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
<!-- 消息提示框 -->
<div class="toast-container position-fixed top-0 end-0 p-3">
    <div id="liveToast" class="toast" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="toast-header">
            <i class="bx bx-check-circle toast-icon me-2"></i>
            <strong class="me-auto toast-title">提示</strong>
            <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
        </div>
        <div class="toast-body"></div>
    </div>
</div>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'manager_owner_list.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
                $(this).parents('ul').parent('li').addClass('mm-active');
            }
        });

        // 设置搜索框的值
        var keyword = '${keyword}';
        if (keyword) {
            $('.search-control').val(keyword);
        }

        // 搜索框回车事件
        $('.search-control').keypress(function(e) {
            if (e.which == 13) {
                searchOwners();
            }
        });

        // 检查URL参数显示消息
        var urlParams = new URLSearchParams(window.location.search);
        if (urlParams.has('success')) {
            showToast('success', '操作成功', urlParams.get('success'));
        }
        if (urlParams.has('error')) {
            showToast('error', '操作失败', urlParams.get('error'));
        }
    });

    function refreshData() {
        window.location.reload();
    }

    function viewOwner(ownerId) {
        window.location.href = 'manager_owner_view.jsp?id=' + ownerId;
    }

    function editOwner(ownerId) {
        window.location.href = 'manager_owner_edit.jsp?id=' + ownerId;
    }

    function deleteOwner(ownerId, name) {
        if (confirm('确定要删除业主 "' + name + '" 吗？')) {
            // 显示加载状态
            showToast('info', '正在处理', '正在删除业主信息...');

            // 显示等待效果
            var originalText = $('button[onclick="deleteOwner(' + ownerId + ', \'' + name + '\')"]').html();
            $('button[onclick="deleteOwner(' + ownerId + ', \'' + name + '\')"]')
                .prop('disabled', true)
                .html('<i class="bx bx-loader bx-spin"></i> 删除中');

            $.ajax({
                url: 'manager_owner_delete.jsp',
                type: 'POST',
                data: {
                    id: ownerId
                },
                dataType: 'json', // 明确指定期望的响应类型
                contentType: 'application/x-www-form-urlencoded; charset=UTF-8',
                success: function(result) {
                    console.log("删除操作结果:", result);
                    if (result.success) {
                        showToast('success', '删除成功', result.message);
                        // 1秒后刷新页面
                        setTimeout(function() {
                        window.location.reload();
                    }, 1000);
                    } else {
                        showToast('error', '删除失败', result.message);
                        // 恢复按钮状态
                        $('button[onclick="deleteOwner(' + ownerId + ', \'' + name + '\')"]')
                            .prop('disabled', false)
                            .html(originalText);
                    }
                },
                error: function(xhr, status, error) {
                    console.error("AJAX错误详情:", {
                        status: xhr.status,
                        statusText: xhr.statusText,
                        responseText: xhr.responseText,
                        error: error
                    });

                    // 尝试解析可能的错误响应
                    var errorMsg = "网络错误";
                    try {
                        var errorResponse = JSON.parse(xhr.responseText);
                        if (errorResponse && errorResponse.message) {
                            errorMsg = errorResponse.message;
                        }
                    } catch (e) {
                        // 如果不是JSON，显示原始响应
                        errorMsg = xhr.responseText || "服务器响应格式错误";
                    }

                    showToast('error', '操作失败', errorMsg);

                    // 恢复按钮状态
                    $('button[onclick="deleteOwner(' + ownerId + ', \'' + name + '\')"]')
                        .prop('disabled', false)
                        .html(originalText);
                }
            });
        }
    }

    function exportData() {
        var keyword = '${keyword}';
        var searchType = '${searchType}';
        var url = 'owner_export.jsp?keyword=' + encodeURIComponent(keyword) + '&searchType=' + encodeURIComponent(searchType);
        window.open(url, '_blank');
        showToast('info', '导出开始', '数据导出已开始，请稍候...');
    }

    function searchOwners() {
        var keyword = $('.search-control').val();
        var searchType = $('#searchType').val();
        var url = 'manager_owner_list.jsp?keyword=' + encodeURIComponent(keyword) + '&searchType=' + encodeURIComponent(searchType);
        window.location.href = url;
    }

    function showToast(type, title, message) {
        var toast = $('#liveToast');
        toast.find('.toast-header').removeClass('bg-success bg-danger bg-warning bg-info');
        toast.find('.toast-icon').removeClass('bx-check-circle bx-x-circle bx-info-circle');

        var iconClass = 'bx-info-circle';
        var headerClass = 'bg-info';

        if (type === 'success') {
            headerClass = 'bg-success';
            iconClass = 'bx-check-circle';
        } else if (type === 'error') {
            headerClass = 'bg-danger';
            iconClass = 'bx-x-circle';
        } else if (type === 'warning') {
            headerClass = 'bg-warning';
            iconClass = 'bx-info-circle';
        }

        toast.find('.toast-header').addClass(headerClass);
        toast.find('.toast-icon').addClass(iconClass);
        toast.find('.toast-title').text(title);
        toast.find('.toast-body').text(message);

        var bsToast = new bootstrap.Toast(toast[0]);
        bsToast.show();
    }
</script>
</body>
</html>