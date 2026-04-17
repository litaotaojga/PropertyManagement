<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.gzsz.model.House" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%
    // 检查用户是否已登录
    String username = (String) session.getAttribute("username");
    if (username == null || username.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }
    Integer role = (Integer) session.getAttribute("role");
    String phone = (String) session.getAttribute("phone");

    // 验证角色 - 允许系统管理员(1)和物业管理员(0)访问
    if (role == null || (role != 1 && role != 0)) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 根据角色显示不同的标题
    String userRoleTitle = (role == 1) ? "系统管理员" : "物业管理员";

    // ==================== 自包含查询：获取房间数据 ====================
    // 获取请求参数（搜索和分页）
    String houseNoParam = request.getParameter("houseNo");
    String statusParam = request.getParameter("status");
    int pageNo = 1;
    try {
        pageNo = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException ignored) {}
    int pageSize = 10;
    int offset = (pageNo - 1) * pageSize;

    // 构建SQL查询（系统管理员查询所有房间，不加小区过滤）
    StringBuilder sqlBuilder = new StringBuilder("SELECT * FROM houses WHERE 1=1");
    List<Object> params = new ArrayList<>();

    if (houseNoParam != null && !houseNoParam.trim().isEmpty()) {
        sqlBuilder.append(" AND (house_no LIKE ? OR room_no LIKE ?)");
        String like = "%" + houseNoParam.trim() + "%";
        params.add(like);
        params.add(like);
    }
    if (statusParam != null && !statusParam.trim().isEmpty()) {
        sqlBuilder.append(" AND status = ?");
        params.add(statusParam);
    }

    // 查询总数
    String countSql = sqlBuilder.toString().replaceFirst("SELECT \\*", "SELECT COUNT(*)");
    int totalCount = 0;
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(countSql)) {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        ResultSet rs = ps.executeQuery();
        if (rs.next()) totalCount = rs.getInt(1);
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 查询当前页数据
    String dataSql = sqlBuilder.toString() + " ORDER BY id DESC LIMIT ?, ?";
    params.add(offset);
    params.add(pageSize);
    List<House> houseList = new ArrayList<>();
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(dataSql)) {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            House house = new House();
            house.setId(rs.getInt("id"));
            house.setHouseNo(rs.getString("house_no"));
            house.setBuildingNo(rs.getString("building_no"));
            house.setUnitNo(rs.getString("unit_no"));
            house.setRoomNo(rs.getString("room_no"));
            house.setAddress(rs.getString("address"));

            // 处理 BigDecimal -> Double
            java.math.BigDecimal areaBD = rs.getBigDecimal("area");
            if (areaBD != null) {
                house.setArea(areaBD.doubleValue());
            }

            house.setHouseType(rs.getString("house_type"));
            house.setDirection(rs.getString("direction"));
            house.setStatus(rs.getString("status"));

            // 处理 BigDecimal -> Double
            java.math.BigDecimal feeBD = rs.getBigDecimal("monthly_fee");
            if (feeBD != null) {
                house.setMonthlyFee(feeBD.doubleValue());
            }

            // 处理 owner_id 可能为 NULL
            int ownerId = rs.getInt("owner_id");
            if (rs.wasNull()) {
                house.setOwnerId(0);
            } else {
                house.setOwnerId(ownerId);
            }

            house.setCommunityId(rs.getInt("community_id"));
            house.setCreateTime(rs.getTimestamp("create_time"));
            house.setUpdateTime(rs.getTimestamp("update_time"));
            houseList.add(house);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 查询状态统计
    Map<String, Integer> statusCount = new HashMap<>();
    String statusSql = "SELECT status, COUNT(*) as cnt FROM houses GROUP BY status";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(statusSql)) {
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            statusCount.put(rs.getString("status"), rs.getInt("cnt"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 查询最近添加的房间（最近5条）
    List<House> recentHouses = new ArrayList<>();
    String recentSql = "SELECT * FROM houses ORDER BY create_time DESC LIMIT 5";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(recentSql)) {
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            House house = new House();
            house.setId(rs.getInt("id"));
            house.setHouseNo(rs.getString("house_no"));
            house.setBuildingNo(rs.getString("building_no"));
            house.setUnitNo(rs.getString("unit_no"));
            house.setRoomNo(rs.getString("room_no"));
            house.setAddress(rs.getString("address"));
            house.setStatus(rs.getString("status"));
            recentHouses.add(house);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 将数据存入 request 属性，供 JSP 表达式使用（兼容原有代码）
    request.setAttribute("houseList", houseList);
    request.setAttribute("totalCount", totalCount);
    request.setAttribute("statusCount", statusCount);
    request.setAttribute("recentHouses", recentHouses);

    // 错误/成功消息（可保留，但暂时无）
    String errorMsg = (String) request.getAttribute("errorMsg");
    String successMsg = (String) request.getAttribute("successMsg");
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
    <!-- DataTables CSS -->
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">
    <title>房间管理 - 理性物业管理系统</title>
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

        /* 房间管理新增样式 */
        .room-status-vacant { color: #6c757d; }
        .room-status-occupied { color: #198754; }
        .room-status-rented { color: #0d6efd; }
        .room-status-for_sale { color: #dc3545; }
        .action-buttons .btn { margin-right: 5px; margin-bottom: 5px; }
        .room-thumbnail { width: 60px; height: 60px; object-fit: cover; border-radius: 5px; }
        .recent-house-item { border-left: 4px solid #0d6efd; padding-left: 10px; margin-bottom: 10px; }
        .badge-count { font-size: 0.9em; }
        .table-checkbox { width: 20px; }
        .dataTables_empty { text-align: center !important; }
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
                <h4 class="logo-text"><%= userRoleTitle %></h4>
            </div>
            <div class="toggle-icon ms-auto"><i class='bx bx-arrow-to-left'></i></div>
        </div>
        <!--navigation-->
        <ul class="metismenu" id="menu">
            <li>
                <a href="<%= role == 1 ? "admin_home.jsp" : "manager_home.jsp" %>">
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
                    <li><a href="<%= role == 1 ? "admin_user_list.jsp" : "manager_user_list.jsp" %>"><i class='bx bx-right-arrow-alt'></i>用户列表</a></li>
                    <% if (role == 1) { %>
                    <li><a href="admin_permission.jsp"><i class='bx bx-right-arrow-alt'></i>权限设置</a></li>
                    <% } %>
                </ul>
            </li>

            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-check-circle'></i></div>
                    <div class="menu-title">审批管理</div>
                </a>
                <ul>
                    <li><a href="<%= role == 1 ? "admin_approval_list.jsp" : "manager_approval_list.jsp" %>"><i class='bx bx-right-arrow-alt'></i>待审批列表</a></li>
                    <li><a href="<%= role == 1 ? "admin_approval_history.jsp" : "manager_approval_history.jsp" %>"><i class='bx bx-right-arrow-alt'></i>审批历史</a></li>
                    <% if (role == 1) { %>
                    <li><a href="admin_approval_config.jsp"><i class='bx bx-right-arrow-alt'></i>审批设置</a></li>
                    <% } %>
                </ul>
            </li>

            <li class="menu-label">小区管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-buildings'></i></div>
                    <div class="menu-title">小区管理</div>
                </a>
                <ul>
                    <li><a href="<%= role == 1 ? "admin_community_list.jsp" : "manager_community_list.jsp" %>"><i class='bx bx-right-arrow-alt'></i>小区列表</a></li>
                    <li><a href="<%= role == 1 ? "admin_community_add.jsp" : "manager_community_add.jsp" %>"><i class='bx bx-right-arrow-alt'></i>添加小区</a></li>
                    <li><a href="<%= role == 1 ? "admin_building_manage.jsp" : "manager_building_manage.jsp" %>"><i class='bx bx-right-arrow-alt'></i>楼栋管理</a></li>
                    <li><a href="admin_room_manage.jsp" class="active"><i class='bx bx-right-arrow-alt'></i>房间管理</a></li>
                </ul>
            </li>

            <% if (role == 1) { %>
            <li class="menu-label">系统管理</li>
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
            <% } %>

            <li class="menu-label">数据监控</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-stats'></i></div>
                    <div class="menu-title">数据统计</div>
                </a>
                <ul>
                    <li><a href="<%= role == 1 ? "admin_stat_overview.jsp" : "manager_stat_overview.jsp" %>"><i class='bx bx-right-arrow-alt'></i>数据概览</a></li>
                    <li><a href="<%= role == 1 ? "admin_stat_user.jsp" : "manager_stat_user.jsp" %>"><i class='bx bx-right-arrow-alt'></i>用户统计</a></li>
                    <li><a href="<%= role == 1 ? "admin_stat_fee.jsp" : "manager_stat_fee.jsp" %>"><i class='bx bx-right-arrow-alt'></i>费用统计</a></li>
                    <li><a href="<%= role == 1 ? "admin_stat_report.jsp" : "manager_stat_report.jsp" %>"><i class='bx bx-right-arrow-alt'></i>报表导出</a></li>
                </ul>
            </li>

            <li>
                <a href="<%= role == 1 ? "admin_operation_log.jsp" : "manager_operation_log.jsp" %>">
                    <div class="parent-icon"><i class='bx bx-history'></i></div>
                    <div class="menu-title">操作日志</div>
                </a>
            </li>

            <% if (role == 1) { %>
            <li>
                <a href="admin_system_monitor.jsp">
                    <div class="parent-icon"><i class='bx bx-desktop'></i></div>
                    <div class="menu-title">系统监控</div>
                </a>
            </li>
            <% } %>

            <li class="menu-label">个人设置</li>
            <li>
                <a href="<%= role == 1 ? "admin_profile.jsp" : "manager_profile.jsp" %>">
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
                                        <a href="<%= role == 1 ? "admin_user_list.jsp" : "manager_user_list.jsp" %>" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-cosmic text-white"><i class='bx bx-group'></i></div>
                                            <div class="app-title">用户管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="<%= role == 1 ? "admin_approval_list.jsp" : "manager_approval_list.jsp" %>" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-burning text-white"><i class='bx bx-check-circle'></i></div>
                                            <div class="app-title">审批管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="<%= role == 1 ? "admin_community_list.jsp" : "manager_community_list.jsp" %>" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-lush text-white"><i class='bx bx-buildings'></i></div>
                                            <div class="app-title">小区管理</div>
                                        </a>
                                    </div>
                                    <% if (role == 1) { %>
                                    <div class="col text-center">
                                        <a href="admin_system_config.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-kyoto text-dark"><i class='bx bx-cog'></i></div>
                                            <div class="app-title">系统配置</div>
                                        </a>
                                    </div>
                                    <% } %>
                                    <div class="col text-center">
                                        <a href="<%= role == 1 ? "admin_stat_overview.jsp" : "manager_stat_overview.jsp" %>" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-blues text-dark"><i class='bx bx-stats'></i></div>
                                            <div class="app-title">数据统计</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="<%= role == 1 ? "admin_operation_log.jsp" : "manager_operation_log.jsp" %>" class="text-dark">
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
                                <a href="<%= role == 1 ? "admin_notification_list.jsp" : "manager_notification_list.jsp" %>">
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
                            <p class="user-name mb-0"><%= username != null ? username : userRoleTitle %></p>
                            <p class="designattion mb-0"><%= userRoleTitle %>
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <br><small class="text-muted"><%= phone %></small>
                                <% } %>
                            </p>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="<%= role == 1 ? "admin_profile.jsp" : "manager_profile.jsp" %>"><i class="bx bx-user"></i><span>个人资料</span></a></li>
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
                            <li class="breadcrumb-item"><a href="<%= role == 1 ? "admin_home.jsp" : "manager_home.jsp" %>"><i class="bx bx-home-alt"></i></a></li>
                            <li class="breadcrumb-item"><a href="<%= role == 1 ? "admin_community_list.jsp" : "manager_community_list.jsp" %>">小区管理</a></li>
                            <li class="breadcrumb-item active" aria-current="page">房间管理</li>
                        </ol>
                    </nav>
                </div>
                <div class="ms-auto">
                    <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addRoomModal">
                        <i class="bx bx-plus"></i>添加房间
                    </button>
                </div>
            </div>
            <!--end breadcrumb-->

            <!-- 消息提示 -->
            <% if (errorMsg != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <strong>错误!</strong> <%= errorMsg %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% } %>

            <% if (successMsg != null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <strong>成功!</strong> <%= successMsg %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% } %>

            <!-- 统计卡片 -->
            <div class="row row-cols-1 row-cols-md-4 g-3 mb-4">
                <div class="col">
                    <div class="card stat-card">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="text-muted mb-1">房间总数</h6>
                                    <h3 class="mb-0"><%= totalCount %></h3>
                                </div>
                                <div class="bg-light-primary text-primary rounded p-3">
                                    <i class="bx bx-building fs-4"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card stat-card">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="text-muted mb-1">空置房间</h6>
                                    <h3 class="mb-0"><%= statusCount.getOrDefault("vacant", 0) %></h3>
                                </div>
                                <div class="bg-light-secondary text-secondary rounded p-3">
                                    <i class="bx bx-door-open fs-4"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card stat-card">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="text-muted mb-1">已入住</h6>
                                    <h3 class="mb-0"><%= statusCount.getOrDefault("occupied", 0) %></h3>
                                </div>
                                <div class="bg-light-success text-success rounded p-3">
                                    <i class="bx bx-home-circle fs-4"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col">
                    <div class="card stat-card">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h6 class="text-muted mb-1">出租中</h6>
                                    <h3 class="mb-0"><%= statusCount.getOrDefault("rented", 0) %></h3>
                                </div>
                                <div class="bg-light-info text-info rounded p-3">
                                    <i class="bx bx-analyse fs-4"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 主内容区域 -->
            <div class="row">
                <!-- 搜索和列表 -->
                <div class="col-lg-9">
                    <div class="card">
                        <div class="card-body">
                            <!-- 搜索和批量操作 -->
                            <div class="d-flex justify-content-between mb-3">
                                <div>
                                    <button class="btn btn-outline-danger" id="batchDeleteBtn" style="display:none;">
                                        <i class="bx bx-trash"></i>批量删除
                                    </button>
                                </div>
                                <div>
                                    <form id="searchForm" method="get" action="admin_room_manage.jsp" class="d-flex">
                                        <input type="text" class="form-control me-2" name="houseNo"
                                               placeholder="房屋编号/房号" value="<%= houseNoParam != null ? houseNoParam : "" %>">
                                        <select class="form-select me-2" name="status" style="width:120px;">
                                            <option value="">所有状态</option>
                                            <option value="vacant" <%= "vacant".equals(statusParam) ? "selected" : "" %>>空置</option>
                                            <option value="occupied" <%= "occupied".equals(statusParam) ? "selected" : "" %>>已入住</option>
                                            <option value="rented" <%= "rented".equals(statusParam) ? "selected" : "" %>>出租</option>
                                            <option value="for_sale" <%= "for_sale".equals(statusParam) ? "selected" : "" %>>出售中</option>
                                        </select>
                                        <button type="submit" class="btn btn-primary me-2">
                                            <i class="bx bx-search"></i>搜索
                                        </button>
                                        <button type="button" class="btn btn-secondary" onclick="resetSearch()">
                                            <i class="bx bx-reset"></i>
                                        </button>
                                    </form>
                                </div>
                            </div>

                            <!-- 房间列表 -->
                            <div class="table-responsive">
                                <table id="roomTable" class="table table-striped table-bordered">
                                    <thead class="table-dark">
                                    <tr>
                                        <th width="50">
                                            <input type="checkbox" id="selectAll" class="table-checkbox">
                                        </th>
                                        <th>ID</th>
                                        <th>房屋编号</th>
                                        <th>楼栋/单元/房号</th>
                                        <th>地址</th>
                                        <th>面积(㎡)</th>
                                        <th>户型</th>
                                        <th>状态</th>
                                        <th>月管理费</th>
                                        <th>创建时间</th>
                                        <th>操作</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <%
                                        if (houseList != null && !houseList.isEmpty()) {
                                            for (House house : houseList) {
                                    %>
                                    <tr>
                                        <td>
                                            <input type="checkbox" class="room-checkbox table-checkbox" value="<%= house.getId() %>">
                                        </td>
                                        <td><%= house.getId() %></td>
                                        <td>
                                            <a href="admin_room_view.jsp?id=<%= house.getId() %>" class="text-decoration-none">
                                                <%= house.getHouseNo() %>
                                            </a>
                                        </td>
                                        <td>
                                            <%= house.getBuildingNo() != null ? house.getBuildingNo() + "栋" : "" %>
                                            <%= house.getUnitNo() != null ? house.getUnitNo() + "单元" : "" %>
                                            <%= house.getRoomNo() != null ? house.getRoomNo() + "室" : "" %>
                                        </td>
                                        <td><%= house.getAddress() %></td>
                                        <td><%= house.getArea() != null ? house.getArea() : "" %></td>
                                        <td><%= house.getHouseType() != null ? house.getHouseType() : "" %></td>
                                        <td>
                                            <%
                                                String statusText = "";
                                                String statusClass = "";
                                                switch(house.getStatus()) {
                                                    case "vacant":
                                                        statusText = "空置";
                                                        statusClass = "room-status-vacant";
                                                        break;
                                                    case "occupied":
                                                        statusText = "已入住";
                                                        statusClass = "room-status-occupied";
                                                        break;
                                                    case "rented":
                                                        statusText = "出租";
                                                        statusClass = "room-status-rented";
                                                        break;
                                                    case "for_sale":
                                                        statusText = "出售中";
                                                        statusClass = "room-status-for_sale";
                                                        break;
                                                    default:
                                                        statusText = house.getStatus();
                                                        statusClass = "room-status-vacant";
                                                }
                                            %>
                                            <span class="<%= statusClass %>">
                                                <i class="bx bx-circle"></i> <%= statusText %>
                                            </span>
                                        </td>
                                        <td>¥<%= house.getMonthlyFee() != null ? String.format("%.2f", house.getMonthlyFee()) : "0.00" %></td>
                                        <td><%= house.getCreateTime() != null ? house.getCreateTime().toString().substring(0, 16) : "" %></td>
                                        <td class="action-buttons">
                                            <button class="btn btn-sm btn-outline-primary edit-btn"
                                                    data-id="<%= house.getId() %>"
                                                    data-houseno="<%= house.getHouseNo() %>"
                                                    data-buildingno="<%= house.getBuildingNo() %>"
                                                    data-unitno="<%= house.getUnitNo() %>"
                                                    data-roomno="<%= house.getRoomNo() %>"
                                                    data-address="<%= house.getAddress() %>"
                                                    data-area="<%= house.getArea() %>"
                                                    data-housetype="<%= house.getHouseType() %>"
                                                    data-direction="<%= house.getDirection() %>"
                                                    data-status="<%= house.getStatus() %>"
                                                    data-monthlyfee="<%= house.getMonthlyFee() %>"
                                                    data-ownerid="<%= house.getOwnerId() %>">
                                                <i class="bx bx-edit"></i>
                                            </button>
                                            <button class="btn btn-sm btn-outline-danger delete-btn"
                                                    data-id="<%= house.getId() %>"
                                                    data-houseno="<%= house.getHouseNo() %>">
                                                <i class="bx bx-trash"></i>
                                            </button>
                                            <a href="admin_room_view.jsp?id=<%= house.getId() %>"
                                               class="btn btn-sm btn-outline-info">
                                                <i class="bx bx-show"></i>
                                            </a>
                                        </td>
                                    </tr>
                                    <%
                                        }
                                    } else {
                                    %>
                                    <tr>
                                        <td colspan="11" class="text-center">暂无房间数据</td>
                                    </tr>
                                    <% } %>
                                    </tbody>
                                </table>
                            </div>

                            <!-- 分页组件 -->
                            <%
                                int totalPages = (int) Math.ceil((double) totalCount / pageSize);
                                if (totalPages > 1) {
                            %>
                            <nav>
                                <ul class="pagination justify-content-center">
                                    <li class="page-item <%= pageNo == 1 ? "disabled" : "" %>">
                                        <a class="page-link" href="?page=<%= pageNo-1 %>&houseNo=<%= houseNoParam != null ? houseNoParam : "" %>&status=<%= statusParam != null ? statusParam : "" %>">上一页</a>
                                    </li>
                                    <%
                                        for (int i = 1; i <= totalPages; i++) {
                                    %>
                                    <li class="page-item <%= i == pageNo ? "active" : "" %>">
                                        <a class="page-link" href="?page=<%= i %>&houseNo=<%= houseNoParam != null ? houseNoParam : "" %>&status=<%= statusParam != null ? statusParam : "" %>"><%= i %></a>
                                    </li>
                                    <% } %>
                                    <li class="page-item <%= pageNo == totalPages ? "disabled" : "" %>">
                                        <a class="page-link" href="?page=<%= pageNo+1 %>&houseNo=<%= houseNoParam != null ? houseNoParam : "" %>&status=<%= statusParam != null ? statusParam : "" %>">下一页</a>
                                    </li>
                                </ul>
                            </nav>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- 右侧信息栏 -->
                <div class="col-lg-3">
                    <!-- 最近添加的房间 -->
                    <div class="card mb-4">
                        <div class="card-header">
                            <h6 class="mb-0">最近添加的房间</h6>
                        </div>
                        <div class="card-body">
                            <%
                                if (recentHouses != null && !recentHouses.isEmpty()) {
                                    for (House house : recentHouses) {
                            %>
                            <div class="recent-house-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="mb-1"><%= house.getHouseNo() %></h6>
                                        <p class="text-muted mb-0">
                                            <small><%= house.getAddress() %></small>
                                        </p>
                                    </div>
                                    <%
                                        String badgeClass = "";
                                        switch(house.getStatus()) {
                                            case "vacant": badgeClass = "bg-secondary"; break;
                                            case "occupied": badgeClass = "bg-success"; break;
                                            case "rented": badgeClass = "bg-primary"; break;
                                            case "for_sale": badgeClass = "bg-danger"; break;
                                            default: badgeClass = "bg-secondary";
                                        }
                                    %>
                                    <span class="badge <%= badgeClass %>">
                                        <% switch(house.getStatus()) {
                                            case "vacant": out.print("空置"); break;
                                            case "occupied": out.print("已入住"); break;
                                            case "rented": out.print("出租"); break;
                                            case "for_sale": out.print("出售中"); break;
                                        } %>
                                    </span>
                                </div>
                            </div>
                            <%
                                }
                            } else {
                            %>
                            <p class="text-muted text-center">暂无数据</p>
                            <% } %>
                        </div>
                    </div>

                    <!-- 状态统计 -->
                    <div class="card">
                        <div class="card-header">
                            <h6 class="mb-0">房间状态分布</h6>
                        </div>
                        <div class="card-body">
                            <div id="statusChart">
                                <div class="mb-3">
                                    <div class="d-flex justify-content-between mb-1">
                                        <span>空置</span>
                                        <span><%= statusCount.getOrDefault("vacant", 0) %></span>
                                    </div>
                                    <div class="progress" style="height: 6px;">
                                        <div class="progress-bar bg-secondary" style="width: <%= totalCount > 0 ? (statusCount.getOrDefault("vacant", 0) * 100.0 / totalCount) : 0 %>%"></div>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <div class="d-flex justify-content-between mb-1">
                                        <span>已入住</span>
                                        <span><%= statusCount.getOrDefault("occupied", 0) %></span>
                                    </div>
                                    <div class="progress" style="height: 6px;">
                                        <div class="progress-bar bg-success" style="width: <%= totalCount > 0 ? (statusCount.getOrDefault("occupied", 0) * 100.0 / totalCount) : 0 %>%"></div>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <div class="d-flex justify-content-between mb-1">
                                        <span>出租</span>
                                        <span><%= statusCount.getOrDefault("rented", 0) %></span>
                                    </div>
                                    <div class="progress" style="height: 6px;">
                                        <div class="progress-bar bg-primary" style="width: <%= totalCount > 0 ? (statusCount.getOrDefault("rented", 0) * 100.0 / totalCount) : 0 %>%"></div>
                                    </div>
                                </div>
                                <div>
                                    <div class="d-flex justify-content-between mb-1">
                                        <span>出售中</span>
                                        <span><%= statusCount.getOrDefault("for_sale", 0) %></span>
                                    </div>
                                    <div class="progress" style="height: 6px;">
                                        <div class="progress-bar bg-danger" style="width: <%= totalCount > 0 ? (statusCount.getOrDefault("for_sale", 0) * 100.0 / totalCount) : 0 %>%"></div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <!--end row-->
        </div>
    </div>
    <!--end page wrapper -->

    <!-- 添加房间模态框 -->
    <div class="modal fade" id="addRoomModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form id="addRoomForm" action="room" method="post">
                    <input type="hidden" name="method" value="add">
                    <div class="modal-header">
                        <h5 class="modal-title">添加房间</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">房屋编号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="houseNo" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">楼栋号</label>
                                <input type="text" class="form-control" name="buildingNo">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">单元号</label>
                                <input type="text" class="form-control" name="unitNo">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">房间号</label>
                                <input type="text" class="form-control" name="roomNo">
                            </div>
                            <div class="col-12">
                                <label class="form-label">详细地址 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="address" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">面积(平方米)</label>
                                <input type="number" step="0.01" class="form-control" name="area">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">户型</label>
                                <input type="text" class="form-control" name="houseType" placeholder="如：3室2厅1卫">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">朝向</label>
                                <select class="form-select" name="direction">
                                    <option value="">请选择朝向</option>
                                    <option value="东">东</option>
                                    <option value="南">南</option>
                                    <option value="西">西</option>
                                    <option value="北">北</option>
                                    <option value="东南">东南</option>
                                    <option value="西南">西南</option>
                                    <option value="东北">东北</option>
                                    <option value="西北">西北</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">状态</label>
                                <select class="form-select" name="status">
                                    <option value="vacant">空置</option>
                                    <option value="occupied">已入住</option>
                                    <option value="rented">出租</option>
                                    <option value="for_sale">出售中</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">月管理费(元)</label>
                                <input type="number" step="0.01" class="form-control" name="monthlyFee" value="0.00">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">业主ID</label>
                                <input type="number" class="form-control" name="ownerId">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-primary">添加</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- 编辑房间模态框 -->
    <div class="modal fade" id="editRoomModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <form id="editRoomForm" action="room" method="post">
                    <input type="hidden" name="method" value="update">
                    <input type="hidden" name="id" id="editId">
                    <div class="modal-header">
                        <h5 class="modal-title">编辑房间</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">房屋编号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="houseNo" id="editHouseNo" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">楼栋号</label>
                                <input type="text" class="form-control" name="buildingNo" id="editBuildingNo">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">单元号</label>
                                <input type="text" class="form-control" name="unitNo" id="editUnitNo">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">房间号</label>
                                <input type="text" class="form-control" name="roomNo" id="editRoomNo">
                            </div>
                            <div class="col-12">
                                <label class="form-label">详细地址 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="address" id="editAddress" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">面积(平方米)</label>
                                <input type="number" step="0.01" class="form-control" name="area" id="editArea">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">户型</label>
                                <input type="text" class="form-control" name="houseType" id="editHouseType">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">朝向</label>
                                <select class="form-select" name="direction" id="editDirection">
                                    <option value="">请选择朝向</option>
                                    <option value="东">东</option>
                                    <option value="南">南</option>
                                    <option value="西">西</option>
                                    <option value="北">北</option>
                                    <option value="东南">东南</option>
                                    <option value="西南">西南</option>
                                    <option value="东北">东北</option>
                                    <option value="西北">西北</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">状态</label>
                                <select class="form-select" name="status" id="editStatus">
                                    <option value="vacant">空置</option>
                                    <option value="occupied">已入住</option>
                                    <option value="rented">出租</option>
                                    <option value="for_sale">出售中</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">月管理费(元)</label>
                                <input type="number" step="0.01" class="form-control" name="monthlyFee" id="editMonthlyFee">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">业主ID</label>
                                <input type="number" class="form-control" name="ownerId" id="editOwnerId">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-primary">保存</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!--start overlay-->
    <div class="overlay toggle-icon"></div>
    <!--end overlay-->
    <!--Start Back To Top Button-->
    <a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
    <!--End Back To Top Button-->
    <footer class="page-footer">
        <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - <%= userRoleTitle %>平台. All right reserved.</p>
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
<!-- DataTables JS -->
<script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
<!-- SweetAlert2 JS -->
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.js"></script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'admin_room_manage.jsp') {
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

        // 初始化DataTable - 禁用分页，只保留样式和排序
        var table = $('#roomTable').DataTable({
            "language": {
                "url": "//cdn.datatables.net/plug-ins/1.13.6/i18n/zh-HANS.json",
                "emptyTable": "暂无房间数据"
            },
            "order": [[1, "desc"]],
            "paging": false,  // 禁用分页，使用手动分页
            "info": false,     // 禁用信息显示
            "searching": false, // 禁用搜索（已使用自定义搜索）
            "columnDefs": [
                { "orderable": false, "targets": [0, 10] },
                { "searchable": false, "targets": [0, 10] }
            ],
            "destroy": true,
            "retrieve": true
        });

        // 全选/取消全选
        $('#selectAll').change(function() {
            $('.room-checkbox').prop('checked', this.checked);
            toggleBatchDeleteButton();
        });

        // 单个复选框变化
        $(document).on('change', '.room-checkbox', function() {
            toggleBatchDeleteButton();
            if (!this.checked) {
                $('#selectAll').prop('checked', false);
            }
        });

        // 编辑按钮点击事件
        $(document).on('click', '.edit-btn', function() {
            const id = $(this).data('id');
            $('#editId').val(id);
            $('#editHouseNo').val($(this).data('houseno'));
            $('#editBuildingNo').val($(this).data('buildingno'));
            $('#editUnitNo').val($(this).data('unitno'));
            $('#editRoomNo').val($(this).data('roomno'));
            $('#editAddress').val($(this).data('address'));
            $('#editArea').val($(this).data('area'));
            $('#editHouseType').val($(this).data('housetype'));
            $('#editDirection').val($(this).data('direction'));
            $('#editStatus').val($(this).data('status'));
            $('#editMonthlyFee').val($(this).data('monthlyfee'));
            $('#editOwnerId').val($(this).data('ownerid'));

            // 显示模态框
            new bootstrap.Modal(document.getElementById('editRoomModal')).show();
        });

        // 删除按钮点击事件
        $(document).on('click', '.delete-btn', function() {
            const id = $(this).data('id');
            const houseNo = $(this).data('houseno');

            Swal.fire({
                title: '确认删除？',
                text: `确定要删除房间 ${houseNo} 吗？此操作不可恢复！`,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: '确定删除',
                cancelButtonText: '取消',
                confirmButtonColor: '#dc3545'
            }).then((result) => {
                if (result.isConfirmed) {
                    deleteRoom(id);
                }
            });
        });

        // 批量删除按钮点击事件
        $('#batchDeleteBtn').click(function() {
            const selectedIds = [];
            $('.room-checkbox:checked').each(function() {
                selectedIds.push($(this).val());
            });

            if (selectedIds.length === 0) {
                Swal.fire('提示', '请选择要删除的房间', 'info');
                return;
            }

            Swal.fire({
                title: '确认批量删除？',
                text: `确定要删除选中的 ${selectedIds.length} 个房间吗？此操作不可恢复！`,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: '确定删除',
                cancelButtonText: '取消',
                confirmButtonColor: '#dc3545'
            }).then((result) => {
                if (result.isConfirmed) {
                    batchDeleteRooms(selectedIds);
                }
            });
        });

        // 表单提交事件
        $('#addRoomForm, #editRoomForm').submit(function(e) {
            e.preventDefault();
            const form = $(this);
            const formData = form.serialize();

            $.ajax({
                url: form.attr('action'),
                type: 'POST',
                data: formData,
                success: function(response) {
                    if (response.success) {
                        Swal.fire({
                            icon: 'success',
                            title: '操作成功',
                            text: response.message,
                            timer: 1500,
                            showConfirmButton: false
                        }).then(() => {
                            location.reload();
                        });
                    } else {
                        Swal.fire({
                            icon: 'error',
                            title: '操作失败',
                            text: response.message
                        });
                    }
                },
                error: function() {
                    Swal.fire({
                        icon: 'error',
                        title: '请求失败',
                        text: '网络错误，请稍后重试'
                    });
                }
            });
        });
    });

    // 删除单个房间
    function deleteRoom(id) {
        $.ajax({
            url: 'room',
            type: 'POST',
            data: {
                method: 'delete',
                id: id
            },
            success: function(response) {
                if (response.success) {
                    Swal.fire({
                        icon: 'success',
                        title: '删除成功',
                        text: response.message,
                        timer: 1500,
                        showConfirmButton: false
                    }).then(() => {
                        location.reload();
                    });
                } else {
                    Swal.fire({
                        icon: 'error',
                        title: '删除失败',
                        text: response.message
                    });
                }
            },
            error: function() {
                Swal.fire({
                    icon: 'error',
                    title: '请求失败',
                    text: '网络错误，请稍后重试'
                });
            }
        });
    }

    // 批量删除房间
    function batchDeleteRooms(ids) {
        $.ajax({
            url: 'room',
            type: 'POST',
            data: {
                method: 'batchDelete',
                ids: ids
            },
            success: function(response) {
                if (response.success) {
                    Swal.fire({
                        icon: 'success',
                        title: '删除成功',
                        text: response.message,
                        timer: 1500,
                        showConfirmButton: false
                    }).then(() => {
                        location.reload();
                    });
                } else {
                    Swal.fire({
                        icon: 'error',
                        title: '删除失败',
                        text: response.message
                    });
                }
            },
            error: function() {
                Swal.fire({
                    icon: 'error',
                    title: '请求失败',
                    text: '网络错误，请稍后重试'
                });
            }
        });
    }

    // 重置搜索
    function resetSearch() {
        window.location.href = 'admin_room_manage.jsp';
    }

    // 切换批量删除按钮显示
    function toggleBatchDeleteButton() {
        const checkedCount = $('.room-checkbox:checked').length;
        if (checkedCount > 0) {
            $('#batchDeleteBtn').show();
            $('#batchDeleteBtn').html(`<i class="bx bx-trash"></i>批量删除(${checkedCount})`);
        } else {
            $('#batchDeleteBtn').hide();
        }
    }
</script>
</body>
</html>