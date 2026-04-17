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

    // 验证角色 - 物业管理员角色为0
    if (role == null || role != 0) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 获取当前物业管理员管理的小区ID
    Integer communityId = (Integer) session.getAttribute("communityId");
    String communityName = (String) session.getAttribute("communityName");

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

    // 构建SQL查询
    StringBuilder sqlBuilder = new StringBuilder("SELECT * FROM houses WHERE community_id = ?");
    List<Object> params = new ArrayList<>();
    params.add(communityId);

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

            // 处理 BigDecimal -> Double（因为 House 类的 setArea 接受 Double）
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
                house.setOwnerId(0); // 或者使用 null，但实体类为 int，所以用 0 表示无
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
    String statusSql = "SELECT status, COUNT(*) as cnt FROM houses WHERE community_id = ? GROUP BY status";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(statusSql)) {
        ps.setInt(1, communityId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            statusCount.put(rs.getString("status"), rs.getInt("cnt"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 查询最近添加的房间（最近5条）
    List<House> recentHouses = new ArrayList<>();
    String recentSql = "SELECT * FROM houses WHERE community_id = ? ORDER BY create_time DESC LIMIT 5";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(recentSql)) {
        ps.setInt(1, communityId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            House house = new House();
            house.setId(rs.getInt("id"));
            house.setHouseNo(rs.getString("house_no"));
            house.setBuildingNo(rs.getString("building_no"));
            house.setUnitNo(rs.getString("unit_no"));
            house.setRoomNo(rs.getString("room_no"));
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

        /* 物业管理员特定样式 */
        .property-tag {
            background-color: #e7f1ff;
            color: #0d6efd;
            padding: 3px 8px;
            border-radius: 12px;
            font-size: 0.85em;
            margin-left: 5px;
        }
        .resident-info {
            font-size: 0.85em;
            color: #6c757d;
        }
        .community-badge {
            background-color: #0d6efd;
            color: white;
            padding: 3px 8px;
            border-radius: 12px;
            font-size: 0.8em;
            margin-left: 5px;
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
                <h4 class="logo-text">物业管理员</h4>
                <% if (communityName != null) { %>
                <small class="text-muted"><%= communityName %></small>
                <% } %>
            </div>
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

            <li class="menu-label">房屋管理</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-building-house'></i></div>
                    <div class="menu-title">房屋管理</div>
                </a>
                <ul>
                    <li><a href="manager_room_manage.jsp" class="active"><i class='bx bx-right-arrow-alt'></i>房间管理</a></li>
                    <li><a href="manager_owner_list.jsp"><i class='bx bx-right-arrow-alt'></i>业主列表</a></li>
                    <li><a href="manager_tenant_list.jsp"><i class='bx bx-right-arrow-alt'></i>租客列表</a></li>
                    <li><a href="manager_move_in_out.jsp"><i class='bx bx-right-arrow-alt'></i>入住/退房管理</a></li>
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

            <li class="menu-label">物业服务</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-wrench'></i></div>
                    <div class="menu-title">报修管理</div>
                </a>
                <ul>
                    <li><a href="manager_repair_list.jsp"><i class='bx bx-right-arrow-alt'></i>报修列表</a></li>
                    <li><a href="manager_repair_accept.jsp"><i class='bx bx-right-arrow-alt'></i>接单处理</a></li>
                    <li><a href="manager_repair_feedback.jsp"><i class='bx bx-right-arrow-alt'></i>处理反馈</a></li>
                </ul>
            </li>

            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-comment-detail'></i></div>
                    <div class="menu-title">投诉建议</div>
                </a>
                <ul>
                    <li><a href="manager_complaint_list.jsp"><i class='bx bx-right-arrow-alt'></i>投诉列表</a></li>
                    <li><a href="manager_suggestion_list.jsp"><i class='bx bx-right-arrow-alt'></i>建议列表</a></li>
                    <li><a href="manager_feedback.jsp"><i class='bx bx-right-arrow-alt'></i>处理反馈</a></li>
                </ul>
            </li>

            <li class="menu-label">公告通知</li>
            <li>
                <a href="javascript:;" class="has-arrow">
                    <div class="parent-icon"><i class='bx bx-megaphone'></i></div>
                    <div class="menu-title">公告通知</div>
                </a>
                <ul>
                    <li><a href="manager_notice_list.jsp"><i class='bx bx-right-arrow-alt'></i>通知列表</a></li>
                    <li><a href="manager_notice_send.jsp"><i class='bx bx-right-arrow-alt'></i>发送通知</a></li>
                    <li><a href="manager_bulletin_list.jsp"><i class='bx bx-right-arrow-alt'></i>公告管理</a></li>
                </ul>
            </li>

            <li class="menu-label">数据统计</li>
            <li>
                <a href="manager_stat_overview.jsp">
                    <div class="parent-icon"><i class='bx bx-stats'></i></div>
                    <div class="menu-title">数据概览</div>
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
                        <input type="text" class="form-control search-control" placeholder="搜索房间、业主、费用...">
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
                                        <a href="manager_room_manage.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-cosmic text-white"><i class='bx bx-home'></i></div>
                                            <div class="app-title">房间管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_fee_collect.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-burning text-white"><i class='bx bx-money'></i></div>
                                            <div class="app-title">费用收缴</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_repair_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-lush text-white"><i class='bx bx-wrench'></i></div>
                                            <div class="app-title">报修管理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_complaint_list.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-kyoto text-dark"><i class='bx bx-comment'></i></div>
                                            <div class="app-title">投诉处理</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_notice_send.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-blues text-dark"><i class='bx bx-megaphone'></i></div>
                                            <div class="app-title">发送通知</div>
                                        </a>
                                    </div>
                                    <div class="col text-center">
                                        <a href="manager_stat_overview.jsp" class="text-dark">
                                            <div class="app-box mx-auto bg-gradient-moonlit text-white"><i class='bx bx-stats'></i></div>
                                            <div class="app-title">数据统计</div>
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
                                        <p class="msg-header-title">物业通知</p>
                                        <p class="msg-header-clear ms-auto">标记全部已读</p>
                                    </div>
                                </a>
                                <div class="header-notifications-list" id="notification-list">
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-primary text-primary">
                                                <i class="bx bx-wrench"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">新报修单<span class="msg-time float-end">5分钟前</span></h6>
                                                <p class="msg-info">3单元402室有报修待处理</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-warning text-warning">
                                                <i class="bx bx-money"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">费用催缴<span class="msg-time float-end">1小时前</span></h6>
                                                <p class="msg-info">5户业主物业费逾期未交</p>
                                            </div>
                                        </div>
                                    </a>
                                    <a href="javascript:;" class="dropdown-item">
                                        <div class="d-flex align-items-center">
                                            <div class="notify bg-light-info text-info">
                                                <i class="bx bx-comment"></i>
                                            </div>
                                            <div class="flex-grow-1">
                                                <h6 class="msg-name">新投诉<span class="msg-time float-end">2小时前</span></h6>
                                                <p class="msg-info">有业主投诉小区卫生问题</p>
                                            </div>
                                        </div>
                                    </a>
                                </div>
                                <a href="manager_notice_list.jsp">
                                    <div class="text-center msg-footer">查看所有通知</div>
                                </a>
                            </div>
                        </li>
                    </ul>
                </div>
                <div class="user-box dropdown">
                    <a class="d-flex align-items-center nav-link dropdown-toggle dropdown-toggle-nocaret" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                        <img src="./assets/images/avatars/avatar-2.png" class="user-img" alt="user avatar">
                        <div class="user-info ps-3">
                            <p class="user-name mb-0"><%= username != null ? username : "物业管理员" %></p>
                            <p class="designattion mb-0">物业管理员
                                <% if (communityName != null) { %>
                                <br><small class="text-muted"><%= communityName %></small>
                                <% } %>
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <br><small class="text-muted"><%= phone %></small>
                                <% } %>
                            </p>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="manager_profile.jsp"><i class="bx bx-user"></i><span>个人资料</span></a></li>
                        <li><a class="dropdown-item" href="change-password.jsp"><i class="bx bx-lock-alt"></i><span>修改密码</span></a></li>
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
            <!--breadcrumb-->
            <div class="page-breadcrumb d-none d-sm-flex align-items-center mb-3">
                <div class="breadcrumb-title pe-3">房屋管理</div>
                <div class="ps-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0 p-0">
                            <li class="breadcrumb-item"><a href="manager_home.jsp"><i class="bx bx-home-alt"></i></a></li>
                            <li class="breadcrumb-item"><a href="manager_room_manage.jsp">房间管理</a></li>
                            <li class="breadcrumb-item active" aria-current="page">房间列表</li>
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
                                    <h6 class="text-muted mb-1">管理房间总数</h6>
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
                                    <button class="btn btn-outline-primary" id="exportBtn">
                                        <i class="bx bx-download"></i>导出列表
                                    </button>
                                </div>
                                <div>
                                    <form id="searchForm" method="get" action="manager_room_manage.jsp" class="d-flex">
                                        <input type="hidden" name="method" value="managerList">
                                        <% if (communityId != null) { %>
                                        <input type="hidden" name="communityId" value="<%= communityId %>">
                                        <% } %>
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
                                        <th>ID</th>
                                        <th>房屋编号</th>
                                        <th>楼栋/单元/房号</th>
                                        <th>面积(㎡)</th>
                                        <th>户型</th>
                                        <th>状态</th>
                                        <th>月管理费</th>
                                        <th>业主/租客</th>
                                        <th>操作</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <%
                                        if (houseList != null && !houseList.isEmpty()) {
                                            for (House house : houseList) {
                                                // 模拟获取业主/租客信息（实际应从数据库关联查询）
                                                String residentInfo = "暂无";
                                                if ("occupied".equals(house.getStatus())) {
                                                    residentInfo = "张先生<br><small class='resident-info'>138****1234</small>";
                                                } else if ("rented".equals(house.getStatus())) {
                                                    residentInfo = "李先生(租)<br><small class='resident-info'>租期至2024-12-31</small>";
                                                }
                                    %>
                                    <tr>
                                        <td><%= house.getId() %></td>
                                        <td>
                                            <a href="manager_room_view.jsp?id=<%= house.getId() %>" class="text-decoration-none">
                                                <%= house.getHouseNo() %>
                                            </a>
                                            <% if ("vacant".equals(house.getStatus())) { %>
                                            <span class="property-tag">可出租</span>
                                            <% } %>
                                        </td>
                                        <td>
                                            <%= house.getBuildingNo() != null ? house.getBuildingNo() + "栋" : "" %>
                                            <%= house.getUnitNo() != null ? house.getUnitNo() + "单元" : "" %>
                                            <%= house.getRoomNo() != null ? house.getRoomNo() + "室" : "" %>
                                        </td>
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
                                        <td><%= residentInfo %></td>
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
                                            <a href="manager_room_view.jsp?id=<%= house.getId() %>"
                                               class="btn btn-sm btn-outline-info">
                                                <i class="bx bx-show"></i>
                                            </a>
                                            <% if ("vacant".equals(house.getStatus())) { %>
                                            <a href="manager_move_in.jsp?roomId=<%= house.getId() %>"
                                               class="btn btn-sm btn-outline-success">
                                                <i class="bx bx-user-plus"></i>
                                            </a>
                                            <% } %>
                                        </td>
                                    </tr>
                                    <%
                                        }
                                    } else {
                                    %>
                                    <tr>
                                        <td colspan="9" class="text-center">暂无房间数据</td>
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
                    <!-- 快速操作 -->
                    <div class="card mb-4">
                        <div class="card-header">
                            <h6 class="mb-0">快速操作</h6>
                        </div>
                        <div class="card-body">
                            <div class="row g-2">
                                <div class="col-6">
                                    <a href="manager_fee_water.jsp" class="btn btn-outline-primary w-100">
                                        <i class="bx bx-money"></i> 费用生成
                                    </a>
                                </div>
                                <div class="col-6">
                                    <a href="manager_move_in_out.jsp" class="btn btn-outline-success w-100">
                                        <i class="bx bx-user-plus"></i> 入住登记
                                    </a>
                                </div>
                                <div class="col-6">
                                    <a href="manager_repair_accept.jsp" class="btn btn-outline-warning w-100">
                                        <i class="bx bx-wrench"></i> 处理报修
                                    </a>
                                </div>
                                <div class="col-6">
                                    <a href="manager_notice_send.jsp" class="btn btn-outline-info w-100">
                                        <i class="bx bx-megaphone"></i> 发送通知
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>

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
                                            <small><%= house.getBuildingNo() %>栋<%= house.getRoomNo() %>室</small>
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
                <form id="addRoomForm" action="HouseServlet" method="post">
                    <input type="hidden" name="method" value="managerAdd">
                    <% if (communityId != null) { %>
                    <input type="hidden" name="communityId" value="<%= communityId %>">
                    <% } %>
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
                                <label class="form-label">楼栋号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="buildingNo" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">单元号</label>
                                <input type="text" class="form-control" name="unitNo">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">房间号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="roomNo" required>
                            </div>
                            <div class="col-12">
                                <label class="form-label">详细地址</label>
                                <input type="text" class="form-control" name="address" placeholder="自动生成，可修改">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">面积(平方米) <span class="text-danger">*</span></label>
                                <input type="number" step="0.01" class="form-control" name="area" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">户型 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="houseType" placeholder="如：3室2厅1卫" required>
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
                                <label class="form-label">月管理费(元) <span class="text-danger">*</span></label>
                                <input type="number" step="0.01" class="form-control" name="monthlyFee" value="0.00" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">业主ID（如有）</label>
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
                <form id="editRoomForm" action="HouseServlet" method="post">
                    <input type="hidden" name="method" value="managerUpdate">
                    <input type="hidden" name="id" id="editId">
                    <div class="modal-header">
                        <h5 class="modal-title">编辑房间信息</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">房屋编号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="houseNo" id="editHouseNo" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">楼栋号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="buildingNo" id="editBuildingNo" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">单元号</label>
                                <input type="text" class="form-control" name="unitNo" id="editUnitNo">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">房间号 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="roomNo" id="editRoomNo" required>
                            </div>
                            <div class="col-12">
                                <label class="form-label">详细地址</label>
                                <input type="text" class="form-control" name="address" id="editAddress">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">面积(平方米) <span class="text-danger">*</span></label>
                                <input type="number" step="0.01" class="form-control" name="area" id="editArea" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">户型 <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" name="houseType" id="editHouseType" required>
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
                                <label class="form-label">月管理费(元) <span class="text-danger">*</span></label>
                                <input type="number" step="0.01" class="form-control" name="monthlyFee" id="editMonthlyFee" required>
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
            if ($(this).attr('href') === 'manager_room_manage.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 初始化DataTable
        var table = $('#roomTable').DataTable({
            "language": {
                "url": "//cdn.datatables.net/plug-ins/1.13.6/i18n/zh-HANS.json",
                "emptyTable": "暂无房间数据"
            },
            "order": [[1, "asc"]],
            "pageLength": 10,
            "columnDefs": [
                { "orderable": false, "targets": [8] },
                { "searchable": false, "targets": [8] }
            ],
            "destroy": true,
            "retrieve": true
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

        // 导出按钮点击事件
        $('#exportBtn').click(function() {
            Swal.fire({
                title: '导出房间列表',
                text: '确定要导出当前房间列表吗？',
                icon: 'question',
                showCancelButton: true,
                confirmButtonText: '确定导出',
                cancelButtonText: '取消'
            }).then((result) => {
                if (result.isConfirmed) {
                    // 构建导出URL，包含当前搜索条件
                    let exportUrl = 'HouseServlet?method=export';
                    const searchParams = new URLSearchParams(window.location.search);

                    const houseNo = searchParams.get('houseNo');
                    const status = searchParams.get('status');

                    if (houseNo) exportUrl += '&houseNo=' + encodeURIComponent(houseNo);
                    if (status) exportUrl += '&status=' + encodeURIComponent(status);

                    const communityId = '<%= communityId %>';
                    if (communityId) exportUrl += '&communityId=' + communityId;

                    window.location.href = exportUrl;

                    Swal.fire({
                        icon: 'success',
                        title: '导出开始',
                        text: '数据正在导出，请稍候...',
                        timer: 1500,
                        showConfirmButton: false
                    });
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

        // 自动生成地址
        $('input[name="buildingNo"], input[name="unitNo"], input[name="roomNo"]').on('blur', function() {
            const buildingNo = $('input[name="buildingNo"]').val();
            const unitNo = $('input[name="unitNo"]').val();
            const roomNo = $('input[name="roomNo"]').val();

            if (buildingNo && roomNo) {
                let address = buildingNo + '栋';
                if (unitNo) {
                    address += unitNo + '单元';
                }
                address += roomNo + '室';

                const addressInput = $('input[name="address"]');
                if (!addressInput.val() || addressInput.val().includes(buildingNo)) {
                    addressInput.val(address);
                }
            }
        });
    });

    // 重置搜索
    function resetSearch() {
        const communityId = '<%= communityId %>';
        let url = 'manager_room_manage.jsp';
        if (communityId) {
            url += '?communityId=' + communityId;
        }
        window.location.href = url;
    }
</script>
</body>
</html>