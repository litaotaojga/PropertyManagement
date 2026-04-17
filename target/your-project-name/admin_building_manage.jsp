<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gzsz.bean.Building" %>
<%@ page import="com.gzsz.bean.Community" %>
<%@ page import="com.gzsz.dao.BuildingDAO" %>
<%@ page import="com.gzsz.dao.CommunityDAO" %>
<%@ page import="java.util.List" %>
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

    // 获取小区ID
    int communityId = 1; // 默认小区
    String communityIdParam = request.getParameter("community_id");
    if (communityIdParam != null && !communityIdParam.isEmpty()) {
        try {
            communityId = Integer.parseInt(communityIdParam);
        } catch (NumberFormatException e) {
            communityId = 1;
        }
    }

    // 获取小区信息
    CommunityDAO communityDAO = new CommunityDAO();
    Community community = communityDAO.getCommunityById(communityId);

    // 获取楼栋列表
    BuildingDAO buildingDAO = new BuildingDAO();
    List<Building> buildingList = buildingDAO.getBuildingsByCommunityId(communityId);
%>
<!doctype html>
<html lang="zh-CN">

<head>
    <!-- Required meta tags -->
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!--favicon-->
    <link rel="icon" href="assets/images/favicon-32x32.png" type="image/png" />
    <!--plugins-->
    <link href="assets/plugins/simplebar/css/simplebar.css" rel="stylesheet" />
    <link href="assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet" />
    <link href="assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet" />
    <!-- loader-->
    <link href="assets/css/pace.min.css" rel="stylesheet" />
    <script src="assets/js/pace.min.js"></script>
    <!-- Bootstrap CSS -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500&display=swap" rel="stylesheet">
    <link href="assets/css/app.css" rel="stylesheet">
    <link href="assets/css/icons.css" rel="stylesheet">
    <!-- Theme Style CSS -->
    <link rel="stylesheet" href="assets/css/dark-theme.css" />
    <link rel="stylesheet" href="assets/css/semi-dark.css" />
    <link rel="stylesheet" href="assets/css/header-colors.css" />

    <!-- Leaflet CSS -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
          integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY="
          crossorigin=""/>

    <!-- Leaflet Draw CSS -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/leaflet.draw/1.0.4/leaflet.draw.css"/>

    <title>系统管理员 - 楼栋管理 | 理性物业管理系统</title>
    <style>
        /* 自定义样式 */
        .metismenu ul a .bx-right-arrow-alt {
            display: none;
        }
        .metismenu ul a {
            padding-left: 30px !important;
        }
        .metismenu .has-arrow::after {
            display: none !important;
        }

        /* 矢量地图样式 */
        .building-map-container {
            border: 2px solid #dee2e6;
            border-radius: 10px;
            background-color: #f8f9fa;
            height: 500px;
            margin-bottom: 20px;
            position: relative;
            overflow: hidden;
        }

        .leaflet-container {
            border-radius: 8px;
            height: 100%;
            width: 100%;
            font-family: 'Roboto', sans-serif;
        }

        /* 楼栋多边形样式 */
        .building-polygon {
            stroke: #ffffff;
            stroke-width: 2;
            stroke-opacity: 1;
            fill-opacity: 0.7;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .building-polygon:hover {
            stroke-width: 3;
            fill-opacity: 0.9;
        }

        .building-polygon.selected {
            stroke: #ffc107;
            stroke-width: 4;
            fill-opacity: 1;
            animation: pulse 1.5s infinite;
        }

        @keyframes pulse {
            0% { stroke-width: 4; }
            50% { stroke-width: 5; }
            100% { stroke-width: 4; }
        }

        /* 楼栋标签样式 */
        .building-label {
            font-size: 12px;
            font-weight: bold;
            color: #2c3e50;
            text-shadow: 1px 1px 2px white, -1px -1px 2px white, 1px -1px 2px white, -1px 1px 2px white;
            pointer-events: none;
        }

        /* 地图控制面板 */
        .map-control-panel {
            position: absolute;
            top: 10px;
            right: 10px;
            z-index: 1000;
            background: white;
            padding: 10px;
            border-radius: 5px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .map-control-panel .btn-group-vertical .btn {
            margin-bottom: 5px;
        }

        .map-control-panel .btn:last-child {
            margin-bottom: 0;
        }

        /* 图例样式 */
        .map-legend {
            position: absolute;
            bottom: 20px;
            right: 10px;
            z-index: 1000;
            background: white;
            padding: 10px 15px;
            border-radius: 5px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            font-size: 12px;
        }

        .legend-item {
            display: flex;
            align-items: center;
            margin-bottom: 5px;
        }

        .legend-color {
            width: 15px;
            height: 15px;
            border-radius: 3px;
            margin-right: 8px;
            border: 1px solid #ddd;
        }

        /* 楼栋信息卡片样式 */
        .building-info-card {
            transition: all 0.3s ease;
        }

        .status-badge {
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
        }

        .status-active {
            background-color: #d1fae5;
            color: #065f46;
        }

        .status-inactive {
            background-color: #fee2e2;
            color: #991b1b;
        }

        .stats-card {
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
        }

        .stats-icon {
            width: 60px;
            height: 60px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .stats-number {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 5px;
        }

        .stats-label {
            font-size: 14px;
            color: #6c757d;
        }

        /* 楼栋类型颜色指示器 */
        .type-indicator {
            display: inline-block;
            width: 12px;
            height: 12px;
            border-radius: 50%;
            margin-right: 5px;
        }

        /* 表格样式 */
        .table-actions {
            white-space: nowrap;
        }

        /* 颜色选择器 */
        .color-picker {
            width: 30px;
            height: 30px;
            border-radius: 4px;
            border: 2px solid #dee2e6;
            cursor: pointer;
            display: inline-block;
            margin-right: 5px;
        }

        .color-picker.selected {
            border-color: #0d6efd;
            transform: scale(1.1);
        }

        /* 地图控件 */
        .map-controls {
            background-color: white;
            border-radius: 8px;
            padding: 15px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }

        /* 编辑器地图样式 */
        #polygonEditorMap {
            height: 400px;
            border-radius: 5px;
            border: 1px solid #dee2e6;
        }

        /* 加载指示器 */
        .map-loading {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            z-index: 1000;
            background: rgba(255,255,255,0.9);
            padding: 20px;
            border-radius: 10px;
            text-align: center;
        }

        /* 楼栋弹出框样式 */
        .building-popup {
            font-family: 'Roboto', sans-serif;
            min-width: 200px;
        }

        .building-popup .popup-title {
            font-size: 16px;
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 10px;
            border-bottom: 2px solid #3498db;
            padding-bottom: 5px;
        }

        .building-popup .popup-stats {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 10px;
            margin-bottom: 10px;
        }

        .building-popup .popup-stat {
            text-align: center;
        }

        .building-popup .popup-stat-value {
            font-size: 14px;
            font-weight: bold;
            color: #2c3e50;
        }

        .building-popup .popup-stat-label {
            font-size: 10px;
            color: #7f8c8d;
        }

        .building-popup .popup-status {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 10px;
            font-size: 11px;
            font-weight: 500;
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
                    <li><a href="admin_community_list.jsp"><i class='bx bx-right-arrow-alt'></i>小区列表</a></li>
                    <li><a href="admin_community_add.jsp"><i class='bx bx-right-arrow-alt'></i>添加小区</a></li>
                    <li><a href="admin_building_manage.jsp" class="active"><i class='bx bx-right-arrow-alt'></i>楼栋管理</a></li>
                    <li><a href="admin_room_manage.jsp"><i class='bx bx-right-arrow-alt'></i>房间管理</a></li>
                </ul>
            </li>

            <!-- 其他菜单项保持不变 -->
            <!-- ... -->
        </ul>
        <!--end navigation-->
    </div>
    <!--end sidebar wrapper -->
    <!--start header -->
    <header>
        <div class="topbar d-flex align-items-center">
            <nav class="navbar navbar-expand">
                <div class="mobile-toggle-menu"><i class='bx bx-menu'></i>
                </div>
                <div class="search-bar flex-grow-1">
                    <div class="position-relative search-bar-box">
                        <input type="text" class="form-control search-control" placeholder="搜索楼栋、房间...">
                        <span class="position-absolute top-50 search-show translate-middle-y"><i class='bx bx-search'></i></span>
                        <span class="position-absolute top-50 search-close translate-middle-y"><i class='bx bx-x'></i></span>
                    </div>
                </div>
                <div class="top-menu ms-auto">
                    <ul class="navbar-nav align-items-center">
                        <!-- 通知和消息部分保持不变 -->
                        <!-- ... -->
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
                <div class="breadcrumb-title pe-3">楼栋管理</div>
                <div class="ps-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0 p-0">
                            <li class="breadcrumb-item"><a href="admin_home.jsp"><i class="bx bx-home-alt"></i></a></li>
                            <li class="breadcrumb-item"><a href="admin_community_list.jsp">小区管理</a></li>
                            <li class="breadcrumb-item active" aria-current="page">
                                <% if (community != null) { %>
                                <%= community.getCommunityName() %> - 楼栋管理
                                <% } else { %>
                                楼栋管理
                                <% } %>
                            </li>
                        </ol>
                    </nav>
                </div>
                <div class="ms-auto">
                    <div class="btn-group">
                        <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addBuildingModal">
                            <i class="bx bx-plus"></i> 添加楼栋
                        </button>
                        <button type="button" class="btn btn-primary split-bg-primary dropdown-toggle dropdown-toggle-split" data-bs-toggle="dropdown">
                            <span class="visually-hidden">Toggle Dropdown</span>
                        </button>
                        <div class="dropdown-menu dropdown-menu-right dropdown-menu-lg-end">
                            <a class="dropdown-item" href="javascript:void(0)" onclick="exportData()">
                                <i class="bx bx-download"></i> 导出数据
                            </a>
                            <a class="dropdown-item" href="javascript:void(0)" onclick="refreshPage()">
                                <i class="bx bx-refresh"></i> 刷新数据
                            </a>
                            <div class="dropdown-divider"></div>
                            <a class="dropdown-item" href="admin_community_list.jsp">
                                <i class="bx bx-buildings"></i> 返回小区列表
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <!--end breadcrumb-->

            <!-- 小区信息卡片 -->
            <% if (community != null) { %>
            <div class="row mb-4">
                <div class="col-12">
                    <div class="card">
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-3">
                                    <h5 class="card-title"><%= community.getCommunityName() %></h5>
                                    <p class="text-muted mb-0"><i class="bx bx-map"></i> <%= community.getCity() %> <%= community.getDistrict() %></p>
                                    <p class="text-muted"><i class="bx bx-location-plus"></i> <%= community.getAddress() %></p>
                                </div>
                                <div class="col-md-9">
                                    <div class="row">
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-cosmic text-white">
                                                    <i class="bx bx-building"></i>
                                                </div>
                                                <div>
                                                    <div class="stats-number"><%= buildingDAO.getBuildingCount(communityId) %></div>
                                                    <div class="stats-label">楼栋总数</div>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-burning text-white">
                                                    <i class="bx bx-home"></i>
                                                </div>
                                                <div>
                                                    <div class="stats-number"><%= buildingDAO.getTotalRooms(communityId) %></div>
                                                    <div class="stats-label">房间总数</div>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-lush text-white">
                                                    <i class="bx bx-layer"></i>
                                                </div>
                                                <div>
                                                    <div class="stats-number"><%= buildingDAO.getTotalFloors(communityId) %></div>
                                                    <div class="stats-label">总楼层数</div>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-kyoto text-white">
                                                    <i class="bx bx-check-circle"></i>
                                                </div>
                                                <div>
                                                    <%
                                                        int activeCount = 0;
                                                        for (Building building : buildingList) {
                                                            if (building.getStatus() == 1) {
                                                                activeCount++;
                                                            }
                                                        }
                                                    %>
                                                    <div class="stats-number"><%= activeCount %></div>
                                                    <div class="stats-label">启用楼栋</div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>

            <!-- 矢量地图和详细信息 -->
            <div class="row">
                <div class="col-lg-8">
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">小区矢量地图</h5>
                            <div class="map-controls">
                                <div class="row">
                                    <div class="col-md-6">
                                        <label class="form-label">小区选择</label>
                                        <select class="form-select" id="communitySelect" onchange="changeCommunity(this.value)">
                                            <%
                                                List<Community> allCommunities = communityDAO.getAllCommunities();
                                                for (Community comm : allCommunities) {
                                                    boolean selected = comm.getId() == communityId;
                                            %>
                                            <option value="<%= comm.getId() %>" <%= selected ? "selected" : "" %>>
                                                <%= comm.getCommunityName() %>
                                            </option>
                                            <% } %>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">地图操作</label>
                                        <div class="btn-group w-100" role="group">
                                            <button type="button" class="btn btn-outline-primary" onclick="zoomIn()">
                                                <i class="bx bx-zoom-in"></i> 放大
                                            </button>
                                            <button type="button" class="btn btn-outline-primary" onclick="zoomOut()">
                                                <i class="bx bx-zoom-out"></i> 缩小
                                            </button>
                                            <button type="button" class="btn btn-outline-primary" onclick="resetView()">
                                                <i class="bx bx-reset"></i> 重置
                                            </button>
                                            <button type="button" class="btn btn-outline-primary" onclick="editPolygon()" id="editPolygonBtn">
                                                <i class="bx bx-edit"></i> 编辑多边形
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="card-body p-0">
                            <div class="building-map-container" id="buildingMap">
                                <!-- Leaflet 地图将在这里渲染 -->
                                <div class="map-loading" id="mapLoading">
                                    <div class="spinner-border text-primary" role="status">
                                        <span class="visually-hidden">加载中...</span>
                                    </div>
                                    <p class="mt-2 mb-0">正在加载地图...</p>
                                </div>
                            </div>

                            <!-- 地图控制面板 -->
                            <div class="map-control-panel">
                                <div class="btn-group-vertical" role="group">
                                    <button type="button" class="btn btn-light btn-sm" onclick="zoomIn()" title="放大">
                                        <i class="bx bx-zoom-in"></i>
                                    </button>
                                    <button type="button" class="btn btn-light btn-sm" onclick="zoomOut()" title="缩小">
                                        <i class="bx bx-zoom-out"></i>
                                    </button>
                                    <button type="button" class="btn btn-light btn-sm" onclick="resetView()" title="重置视图">
                                        <i class="bx bx-reset"></i>
                                    </button>
                                    <button type="button" class="btn btn-light btn-sm" onclick="toggleFullscreen()" title="全屏">
                                        <i class="bx bx-fullscreen"></i>
                                    </button>
                                </div>
                            </div>

                            <!-- 图例 -->
                            <div class="map-legend">
                                <div class="legend-item">
                                    <div class="legend-color" style="background-color: #3498db;"></div>
                                    <span>住宅楼栋</span>
                                </div>
                                <div class="legend-item">
                                    <div class="legend-color" style="background-color: #e74c3c;"></div>
                                    <span>商业楼栋</span>
                                </div>
                                <div class="legend-item">
                                    <div class="legend-color" style="background-color: #2ecc71;"></div>
                                    <span>办公楼栋</span>
                                </div>
                                <div class="legend-item">
                                    <div class="legend-color" style="background-color: #f39c12;"></div>
                                    <span>其他楼栋</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="card building-info-card" id="buildingInfoCard">
                        <div class="card-header">
                            <h5 class="card-title">楼栋详细信息</h5>
                        </div>
                        <div class="card-body">
                            <div class="text-center py-5" id="noBuildingSelected">
                                <i class="bx bx-building-house display-4 text-muted"></i>
                                <h5 class="mt-3">未选择楼栋</h5>
                                <p class="text-muted">请点击左侧地图中的楼栋查看详细信息</p>
                            </div>

                            <div id="buildingDetails" style="display: none;">
                                <div class="text-center mb-4">
                                    <div class="building-icon mb-3" id="buildingIcon"
                                         style="width: 80px; height: 80px; border-radius: 12px; margin: 0 auto;"></div>
                                    <h4 id="buildingTitle">A栋 - A座</h4>
                                    <span class="status-badge" id="buildingStatusBadge">启用</span>
                                </div>

                                <div class="row mb-3">
                                    <div class="col-6">
                                        <div class="d-flex align-items-center">
                                            <i class="bx bx-building me-2 text-primary"></i>
                                            <div>
                                                <small class="text-muted">楼栋编号</small>
                                                <h6 class="mb-0" id="buildingNo">A栋</h6>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="d-flex align-items-center">
                                            <i class="bx bx-rename me-2 text-primary"></i>
                                            <div>
                                                <small class="text-muted">楼栋名称</small>
                                                <h6 class="mb-0" id="buildingName">A座</h6>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <div class="row mb-3">
                                    <div class="col-4">
                                        <div class="text-center">
                                            <div class="display-6 fw-bold" id="totalFloors">30</div>
                                            <small class="text-muted">总层数</small>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="text-center">
                                            <div class="display-6 fw-bold" id="totalUnits">3</div>
                                            <small class="text-muted">总单元数</small>
                                        </div>
                                    </div>
                                    <div class="col-4">
                                        <div class="text-center">
                                            <div class="display-6 fw-bold" id="totalRooms">120</div>
                                            <small class="text-muted">总房间数</small>
                                        </div>
                                    </div>
                                </div>

                                <div class="row mb-3">
                                    <div class="col-6">
                                        <small class="text-muted">楼栋类型</small>
                                        <div>
                                            <span class="type-indicator" id="typeIndicator"></span>
                                            <span id="buildingType">住宅</span>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <small class="text-muted">占地面积</small>
                                        <div id="areaSize">1000 m²</div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <small class="text-muted">地图坐标</small>
                                    <div class="d-flex justify-content-between">
                                        <span>X: <span id="coordX">100</span></span>
                                        <span>Y: <span id="coordY">100</span></span>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <small class="text-muted">创建时间</small>
                                    <div id="createTime">2024-01-01</div>
                                </div>

                                <div class="d-grid gap-2">
                                    <button type="button" class="btn btn-primary" onclick="editBuilding()">
                                        <i class="bx bx-edit"></i> 编辑楼栋
                                    </button>
                                    <button type="button" class="btn btn-outline-danger" onclick="deleteBuilding()">
                                        <i class="bx bx-trash"></i> 删除楼栋
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 楼栋列表表格 -->
            <div class="card mt-4">
                <div class="card-header">
                    <h5 class="card-title">楼栋列表</h5>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table mb-0 table-hover align-middle">
                            <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>楼栋编号</th>
                                <th>楼栋名称</th>
                                <th>楼栋类型</th>
                                <th>总层数</th>
                                <th>总单元数</th>
                                <th>总房间数</th>
                                <th>占地面积</th>
                                <th>状态</th>
                                <th>创建时间</th>
                                <th>操作</th>
                            </tr>
                            </thead>
                            <tbody>
                            <%
                                if (buildingList != null && !buildingList.isEmpty()) {
                                    for (Building building : buildingList) {
                                        String buildingTypeName = "住宅";
                                        switch (building.getBuildingType()) {
                                            case "residential": buildingTypeName = "住宅"; break;
                                            case "commercial": buildingTypeName = "商业"; break;
                                            case "office": buildingTypeName = "办公"; break;
                                            default: buildingTypeName = "其他";
                                        }
                            %>
                            <tr>
                                <td><%= building.getId() %></td>
                                <td><strong><%= building.getBuildingNo() %></strong></td>
                                <td><%= building.getBuildingName() != null ? building.getBuildingName() : "" %></td>
                                <td>
                                    <span class="type-indicator" style="background-color: <%= getBuildingTypeColor(building.getBuildingType()) %>;"></span>
                                    <%= buildingTypeName %>
                                </td>
                                <td><%= building.getTotalFloors() %></td>
                                <td><%= building.getTotalUnits() %></td>
                                <td><%= building.getTotalRooms() %></td>
                                <td><%= building.getAreaSize() != null ? building.getAreaSize() + " m²" : "-" %></td>
                                <td>
                                        <span class="status-badge <%= building.getStatus() == 1 ? "status-active" : "status-inactive" %>">
                                            <%= building.getStatus() == 1 ? "启用" : "停用" %>
                                        </span>
                                </td>
                                <td>
                                    <%
                                        if (building.getCreateTime() != null) {
                                            java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                                            out.print(sdf.format(building.getCreateTime()));
                                        } else {
                                            out.print("-");
                                        }
                                    %>
                                </td>
                                <td class="table-actions">
                                    <div class="btn-group" role="group">
                                        <button type="button"
                                                class="btn btn-outline-primary btn-sm view-building"
                                                data-id="<%= building.getId() %>"
                                                title="查看">
                                            <i class="bx bx-show"></i>
                                        </button>
                                        <button type="button"
                                                class="btn btn-outline-info btn-sm edit-building"
                                                data-id="<%= building.getId() %>"
                                                title="编辑">
                                            <i class="bx bx-edit"></i>
                                        </button>
                                        <button type="button"
                                                class="btn btn-outline-<%= building.getStatus() == 1 ? "warning" : "success" %> btn-sm toggle-building-status"
                                                data-id="<%= building.getId() %>"
                                                data-status="<%= building.getStatus() %>"
                                                title="<%= building.getStatus() == 1 ? "停用" : "启用" %>">
                                            <i class="bx bx-<%= building.getStatus() == 1 ? "power-off" : "check-circle" %>"></i>
                                        </button>
                                        <button type="button"
                                                class="btn btn-outline-danger btn-sm delete-building"
                                                data-id="<%= building.getId() %>"
                                                data-name="<%= building.getBuildingNo() %>"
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
                                <td colspan="11" class="text-center py-5">
                                    <div class="text-muted">
                                        <i class="bx bx-building display-4"></i>
                                        <h5 class="mt-3">暂无楼栋数据</h5>
                                        <p>点击"添加楼栋"按钮创建第一个楼栋</p>
                                    </div>
                                </td>
                            </tr>
                            <%
                                }
                            %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <!--end page wrapper -->

    <!-- 添加楼栋模态框 -->
    <div class="modal fade" id="addBuildingModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">添加新楼栋</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form id="addBuildingForm">
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label for="addBuildingNo" class="form-label">楼栋编号 *</label>
                                <input type="text" class="form-control" id="addBuildingNo" name="buildingNo" required
                                       onblur="checkBuildingNoExists('add')">
                                <div class="invalid-feedback" id="addBuildingNoFeedback">
                                    楼栋编号已存在，请使用其他编号
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label for="addBuildingName" class="form-label">楼栋名称</label>
                                <input type="text" class="form-control" id="addBuildingName" name="buildingName">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label for="addBuildingType" class="form-label">楼栋类型</label>
                                <select class="form-select" id="addBuildingType" name="buildingType">
                                    <option value="residential">住宅</option>
                                    <option value="commercial">商业</option>
                                    <option value="office">办公</option>
                                    <option value="other">其他</option>
                                </select>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="addTotalFloors" class="form-label">总层数</label>
                                <input type="number" class="form-control" id="addTotalFloors" name="totalFloors" value="0" min="0">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="addTotalUnits" class="form-label">总单元数</label>
                                <input type="number" class="form-control" id="addTotalUnits" name="totalUnits" value="0" min="0">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label for="addTotalRooms" class="form-label">总房间数</label>
                                <input type="number" class="form-control" id="addTotalRooms" name="totalRooms" value="0" min="0">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="addAreaSize" class="form-label">占地面积 (m²)</label>
                                <input type="number" class="form-control" id="addAreaSize" name="areaSize" value="0" min="0" step="0.01">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="addColor" class="form-label">楼栋颜色</label>
                                <input type="color" class="form-control form-control-color" id="addColor" name="color" value="#3498db" title="选择楼栋颜色">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label for="addCoordX" class="form-label">X坐标 (0-500)</label>
                                <input type="range" class="form-range" id="addCoordX" name="coordX" min="0" max="500" value="100" oninput="updateCoordXValue(this.value)">
                                <div class="d-flex justify-content-between">
                                    <small>0</small>
                                    <span id="coordXValue">100</span>
                                    <small>500</small>
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label for="addCoordY" class="form-label">Y坐标 (0-400)</label>
                                <input type="range" class="form-range" id="addCoordY" name="coordY" min="0" max="400" value="100" oninput="updateCoordYValue(this.value)">
                                <div class="d-flex justify-content-between">
                                    <small>0</small>
                                    <span id="coordYValue">100</span>
                                    <small>400</small>
                                </div>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label for="addPolygonCoords" class="form-label">多边形坐标 (JSON格式)</label>
                            <textarea class="form-control" id="addPolygonCoords" name="polygonCoords" rows="3" placeholder='[{"lat": 31.2304, "lng": 121.4737}, {"lat": 31.2305, "lng": 121.4738}, ...]'></textarea>
                            <div class="form-text">可以使用地图编辑功能生成多边形坐标</div>
                        </div>

                        <input type="hidden" id="addCommunityId" name="communityId" value="<%= communityId %>">
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="button" class="btn btn-outline-primary" onclick="openPolygonEditor('add')">
                            <i class="bx bx-map"></i> 编辑多边形
                        </button>
                        <button type="submit" class="btn btn-primary" id="addBuildingBtn">添加楼栋</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- 编辑楼栋模态框 -->
    <div class="modal fade" id="editBuildingModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">编辑楼栋信息</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form id="editBuildingForm">
                    <div class="modal-body">
                        <input type="hidden" id="editBuildingId" name="id">
                        <input type="hidden" id="editCommunityId" name="communityId">

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label for="editBuildingNo" class="form-label">楼栋编号 *</label>
                                <input type="text" class="form-control" id="editBuildingNo" name="buildingNo" required
                                       onblur="checkBuildingNoExists('edit')">
                                <div class="invalid-feedback" id="editBuildingNoFeedback">
                                    楼栋编号已存在，请使用其他编号
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label for="editBuildingName" class="form-label">楼栋名称</label>
                                <input type="text" class="form-control" id="editBuildingName" name="buildingName">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label for="editBuildingType" class="form-label">楼栋类型</label>
                                <select class="form-select" id="editBuildingType" name="buildingType">
                                    <option value="residential">住宅</option>
                                    <option value="commercial">商业</option>
                                    <option value="office">办公</option>
                                    <option value="other">其他</option>
                                </select>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="editTotalFloors" class="form-label">总层数</label>
                                <input type="number" class="form-control" id="editTotalFloors" name="totalFloors" min="0">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="editTotalUnits" class="form-label">总单元数</label>
                                <input type="number" class="form-control" id="editTotalUnits" name="totalUnits" min="0">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label for="editTotalRooms" class="form-label">总房间数</label>
                                <input type="number" class="form-control" id="editTotalRooms" name="totalRooms" min="0">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="editAreaSize" class="form-label">占地面积 (m²)</label>
                                <input type="number" class="form-control" id="editAreaSize" name="areaSize" min="0" step="0.01">
                            </div>
                            <div class="col-md-4 mb-3">
                                <label for="editColor" class="form-label">楼栋颜色</label>
                                <input type="color" class="form-control form-control-color" id="editColor" name="color" value="#3498db" title="选择楼栋颜色">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label for="editCoordX" class="form-label">X坐标 (0-500)</label>
                                <input type="range" class="form-range" id="editCoordX" name="coordX" min="0" max="500" oninput="updateEditCoordXValue(this.value)">
                                <div class="d-flex justify-content-between">
                                    <small>0</small>
                                    <span id="editCoordXValue">100</span>
                                    <small>500</small>
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label for="editCoordY" class="form-label">Y坐标 (0-400)</label>
                                <input type="range" class="form-range" id="editCoordY" name="coordY" min="0" max="400" oninput="updateEditCoordYValue(this.value)">
                                <div class="d-flex justify-content-between">
                                    <small>0</small>
                                    <span id="editCoordYValue">100</span>
                                    <small>400</small>
                                </div>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label for="editPolygonCoords" class="form-label">多边形坐标 (JSON格式)</label>
                            <textarea class="form-control" id="editPolygonCoords" name="polygonCoords" rows="3"></textarea>
                            <div class="form-text">可以使用地图编辑功能生成多边形坐标</div>
                        </div>

                        <div class="mb-3">
                            <label for="editStatus" class="form-label">状态</label>
                            <select class="form-select" id="editStatus" name="status">
                                <option value="1">启用</option>
                                <option value="0">停用</option>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="button" class="btn btn-outline-primary" onclick="openPolygonEditor('edit')">
                            <i class="bx bx-map"></i> 编辑多边形
                        </button>
                        <button type="submit" class="btn btn-primary">保存修改</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- 多边形编辑模态框 -->
    <div class="modal fade" id="polygonEditorModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-xl">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">编辑楼栋多边形</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-8">
                            <div id="polygonEditorMap" style="height: 500px; border-radius: 5px;"></div>
                        </div>
                        <div class="col-md-4">
                            <div class="card h-100">
                                <div class="card-body">
                                    <h6 class="card-title">操作指南</h6>
                                    <ol class="small">
                                        <li>点击"开始绘制"按钮</li>
                                        <li>在地图上点击绘制多边形顶点</li>
                                        <li>双击完成绘制</li>
                                        <li>拖动顶点可以调整形状</li>
                                        <li>点击"保存多边形"完成编辑</li>
                                    </ol>
                                    <div class="mb-3">
                                        <label class="form-label">多边形坐标 (JSON格式)</label>
                                        <textarea class="form-control" id="polygonCoordsText" rows="10" readonly></textarea>
                                    </div>
                                    <div class="d-grid gap-2">
                                        <button type="button" class="btn btn-primary" id="startDrawBtn" onclick="startDrawing()">
                                            开始绘制
                                        </button>
                                        <button type="button" class="btn btn-success" id="savePolygonBtn" onclick="savePolygon()" disabled>
                                            保存多边形
                                        </button>
                                        <button type="button" class="btn btn-secondary" onclick="clearPolygon()">
                                            清除重绘
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-primary" onclick="applyPolygon()">应用多边形</button>
                </div>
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
        <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 系统管理平台. All right reserved.</p>
    </footer>
</div>
<!--end wrapper-->

<!-- Bootstrap JS -->
<script src="assets/js/bootstrap.bundle.min.js"></script>
<!--plugins-->
<script src="assets/js/jquery.min.js"></script>
<script src="assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<!-- SweetAlert2 for confirm dialogs -->
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<!-- Leaflet JS -->
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
        integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo="
        crossorigin=""></script>
<!-- Leaflet Draw -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet.draw/1.0.4/leaflet.draw.js"></script>
<!--app JS-->
<script src="assets/js/app.js"></script>

<script>
    // 全局变量
    let map = null;
    let editorMap = null;
    let currentBuildingId = null;
    let buildingLayers = {};
    let drawnItems = null;
    let drawControl = null;
    let isDrawing = false;
    let polygonEditorMode = ''; // 'add' 或 'edit'

    // 楼栋类型颜色映射
    const buildingTypeColors = {
        'residential': '#3498db',
        'commercial': '#e74c3c',
        'office': '#2ecc71',
        'other': '#f39c12'
    };

    // 楼栋类型名称映射
    const buildingTypeNames = {
        'residential': '住宅',
        'commercial': '商业',
        'office': '办公',
        'other': '其他'
    };

    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'admin_building_manage.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
                $(this).parents('.has-arrow').addClass('active');
            }
        });

        // 初始化矢量地图
        initVectorMap();

        // 添加楼栋表单提交
        $('#addBuildingForm').submit(function(e) {
            e.preventDefault();
            addBuilding();
        });

        // 编辑楼栋表单提交
        $('#editBuildingForm').submit(function(e) {
            e.preventDefault();
            updateBuilding();
        });

        // 绑定表格中的按钮事件
        bindTableEvents();

        // 初始化表单验证
        initFormValidation();
    });

    // 初始化矢量地图
    function initVectorMap() {
        // 隐藏加载指示器
        $('#mapLoading').hide();

        // 创建地图实例
        map = L.map('buildingMap', {
            center: [31.2304, 121.4737], // 默认坐标（上海）
            zoom: 16,
            zoomControl: false,
            attributionControl: true
        });

        // 添加OpenStreetMap图层
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
            maxZoom: 19
        }).addTo(map);

        // 加载楼栋数据
        loadBuildingsToMap();

        // 添加比例尺
        L.control.scale({position: 'bottomleft'}).addTo(map);

        // 监听地图点击事件
        map.on('click', function(e) {
            clearBuildingSelection();
        });
    }

    // 加载楼栋数据到地图
    function loadBuildingsToMap() {
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: {
                method: 'getByCommunity',
                communityId: <%= communityId %>
            },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success && data.data) {
                        data.data.forEach(function(building) {
                            addBuildingToMap(building);
                        });
                    }
                } catch (e) {
                    console.error('解析楼栋数据失败:', e);
                }
            },
            error: function() {
                console.error('获取楼栋数据失败');
                Swal.fire('错误', '加载楼栋数据失败，请刷新页面重试', 'error');
            }
        });
    }

    // 添加楼栋到地图
    function addBuildingToMap(building) {
        let polygonLayer = null;
        let popupContent = null;

        // 构建弹出框内容
        popupContent = createBuildingPopup(building);

        // 如果有多边形坐标，使用多边形
        if (building.polygonCoords && building.polygonCoords.trim() !== '') {
            try {
                const polygonData = JSON.parse(building.polygonCoords);
                const latlngs = polygonData.map(coord => [coord.lat, coord.lng]);

                polygonLayer = L.polygon(latlngs, {
                    className: 'building-polygon',
                    fillColor: building.color || buildingTypeColors[building.buildingType] || '#3498db',
                    color: '#ffffff',
                    weight: 2,
                    opacity: 1,
                    fillOpacity: 0.7
                }).addTo(map);

            } catch (e) {
                console.error('解析多边形坐标失败，使用默认矩形:', e);
                polygonLayer = createDefaultRectangle(building);
            }
        } else {
            // 如果没有多边形坐标，使用默认矩形
            polygonLayer = createDefaultRectangle(building);
        }

        // 绑定弹出框
        polygonLayer.bindPopup(popupContent);

        // 添加交互事件
        polygonLayer.on('click', function(e) {
            e.originalEvent.stopPropagation();
            selectBuilding(building.id);
        });

        polygonLayer.on('mouseover', function(e) {
            if (currentBuildingId !== building.id) {
                polygonLayer.setStyle({
                    weight: 3,
                    fillOpacity: 0.9
                });
            }
        });

        polygonLayer.on('mouseout', function(e) {
            if (currentBuildingId !== building.id) {
                polygonLayer.setStyle({
                    weight: 2,
                    fillOpacity: 0.7
                });
            }
        });

        // 存储图层
        buildingLayers[building.id] = polygonLayer;

        // 添加文字标签
        addBuildingLabel(building, polygonLayer);
    }

    // 创建默认矩形
    function createDefaultRectangle(building) {
        // 将平面坐标转换为地理坐标
        const center = convertXYToLatLng(building.coordX, building.coordY);
        const bounds = [
            [center.lat - 0.0001, center.lng - 0.0001],
            [center.lat + 0.0001, center.lng + 0.0001]
        ];

        return L.rectangle(bounds, {
            className: 'building-polygon',
            fillColor: building.color || buildingTypeColors[building.buildingType] || '#3498db',
            color: '#ffffff',
            weight: 2,
            opacity: 1,
            fillOpacity: 0.7
        }).addTo(map);
    }

    // 添加楼栋标签
    function addBuildingLabel(building, polygonLayer) {
        const bounds = polygonLayer.getBounds();
        const center = bounds.getCenter();

        L.marker(center, {
            icon: L.divIcon({
                className: 'building-label',
                html: `<div>${building.buildingNo}</div>`,
                iconSize: [50, 20],
                iconAnchor: [25, 10]
            })
        }).addTo(map);
    }

    // 创建楼栋信息弹出框
    function createBuildingPopup(building) {
        const statusClass = building.status == 1 ? 'status-active' : 'status-inactive';
        const statusText = building.status == 1 ? '启用' : '停用';

        return `
            <div class="building-popup">
                <div class="popup-title">${building.buildingNo} ${building.buildingName ? '- ' + building.buildingName : ''}</div>
                <div class="popup-stats">
                    <div class="popup-stat">
                        <div class="popup-stat-value">${building.totalFloors}</div>
                        <div class="popup-stat-label">层数</div>
                    </div>
                    <div class="popup-stat">
                        <div class="popup-stat-value">${building.totalUnits}</div>
                        <div class="popup-stat-label">单元数</div>
                    </div>
                    <div class="popup-stat">
                        <div class="popup-stat-value">${building.totalRooms}</div>
                        <div class="popup-stat-label">房间数</div>
                    </div>
                </div>
                <div class="mt-2">
                    <span class="popup-status ${statusClass}">${statusText}</span>
                    <span class="ms-2">${buildingTypeNames[building.buildingType] || '其他'}</span>
                </div>
                <div class="mt-2">
                    <button class="btn btn-sm btn-primary w-100" onclick="showBuildingDetails(${building.id})">
                        查看详情
                    </button>
                </div>
            </div>
        `;
    }

    // 选择楼栋
    function selectBuilding(buildingId) {
        // 获取楼栋详细信息
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: {
                method: 'getById',
                id: buildingId
            },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success && data.data) {
                        const building = data.data;
                        currentBuildingId = buildingId;

                        // 高亮选中的楼栋
                        Object.keys(buildingLayers).forEach(id => {
                            const layer = buildingLayers[id];
                            if (parseInt(id) === buildingId) {
                                layer.setStyle({
                                    className: 'building-polygon selected',
                                    weight: 4,
                                    color: '#ffc107',
                                    fillOpacity: 0.9
                                });
                                layer.openPopup();
                                map.fitBounds(layer.getBounds().pad(0.1));
                            } else {
                                layer.setStyle({
                                    className: 'building-polygon',
                                    weight: 2,
                                    color: '#ffffff',
                                    fillOpacity: 0.7
                                });
                            }
                        });

                        // 显示楼栋信息
                        showBuildingInfo(building);
                    }
                } catch (e) {
                    console.error('解析楼栋信息失败:', e);
                }
            },
            error: function() {
                console.error('获取楼栋信息失败');
            }
        });
    }

    // 显示楼栋信息
    function showBuildingInfo(building) {
        $('#noBuildingSelected').hide();
        $('#buildingDetails').show();

        // 更新楼栋图标颜色
        $('#buildingIcon').css('backgroundColor', building.color);

        // 更新楼栋信息
        $('#buildingTitle').text(building.displayName);
        $('#buildingNo').text(building.buildingNo);
        $('#buildingName').text(building.buildingName || '未设置');
        $('#totalFloors').text(building.totalFloors);
        $('#totalUnits').text(building.totalUnits);
        $('#totalRooms').text(building.totalRooms);
        $('#buildingType').text(building.typeName);
        $('#typeIndicator').css('backgroundColor', building.color);
        $('#areaSize').text(building.areaSize > 0 ? building.areaSize + ' m²' : '未设置');
        $('#coordX').text(building.coordX);
        $('#coordY').text(building.coordY);

        // 格式化创建时间
        const createTime = new Date(building.createTime);
        $('#createTime').text(createTime.toLocaleDateString('zh-CN'));

        // 更新状态
        const statusBadge = $('#buildingStatusBadge');
        statusBadge.text(building.statusText);
        statusBadge.removeClass('status-active status-inactive');
        statusBadge.addClass(building.status == 1 ? 'status-active' : 'status-inactive');
    }

    // 清除楼栋选择
    function clearBuildingSelection() {
        Object.values(buildingLayers).forEach(layer => {
            layer.setStyle({
                className: 'building-polygon',
                weight: 2,
                color: '#ffffff',
                fillOpacity: 0.7
            });
            layer.closePopup();
        });
        currentBuildingId = null;

        $('#noBuildingSelected').show();
        $('#buildingDetails').hide();
    }

    // 坐标转换函数
    function convertXYToLatLng(x, y) {
        // 这里需要根据实际情况调整坐标转换逻辑
        // 假设小区地图范围为 500x400 像素，对应经纬度范围 0.01x0.01 度
        const baseLat = 31.2304;
        const baseLng = 121.4737;
        const scale = 0.00002; // 每像素对应的经纬度

        return {
            lat: baseLat + (y * scale),
            lng: baseLng + (x * scale)
        };
    }

    // 地图操作函数
    function zoomIn() {
        map.zoomIn();
    }

    function zoomOut() {
        map.zoomOut();
    }

    function resetView() {
        map.setView([31.2304, 121.4737], 16);
        clearBuildingSelection();
    }

    function toggleFullscreen() {
        const elem = document.getElementById('buildingMap');
        if (!document.fullscreenElement) {
            elem.requestFullscreen().catch(err => {
                console.error(`全屏请求失败: ${err.message}`);
            });
        } else {
            document.exitFullscreen();
        }
    }

    // 初始化多边形编辑器
    function initPolygonEditor() {
        if (editorMap) {
            editorMap.remove();
            editorMap = null;
        }

        // 创建编辑器地图
        editorMap = L.map('polygonEditorMap', {
            center: [31.2304, 121.4737],
            zoom: 16
        });

        // 添加图层
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '&copy; OpenStreetMap contributors'
        }).addTo(editorMap);

        // 初始化绘制控件
        drawnItems = new L.FeatureGroup();
        editorMap.addLayer(drawnItems);

        drawControl = new L.Control.Draw({
            draw: {
                polygon: {
                    allowIntersection: false,
                    showArea: true,
                    shapeOptions: {
                        color: '#3498db',
                        fillColor: '#3498db'
                    }
                },
                rectangle: false,
                circle: false,
                marker: false,
                polyline: false
            },
            edit: {
                featureGroup: drawnItems
            }
        });

        editorMap.addControl(drawControl);

        // 监听绘制事件
        editorMap.on(L.Draw.Event.CREATED, function(event) {
            const layer = event.layer;
            drawnItems.clearLayers();
            drawnItems.addLayer(layer);
            updatePolygonCoordsText();
            $('#savePolygonBtn').prop('disabled', false);
        });

        editorMap.on(L.Draw.Event.EDITED, function(event) {
            updatePolygonCoordsText();
        });

        editorMap.on(L.Draw.Event.DELETED, function(event) {
            $('#polygonCoordsText').val('');
            $('#savePolygonBtn').prop('disabled', true);
        });
    }

    // 打开多边形编辑器
    function openPolygonEditor(mode) {
        polygonEditorMode = mode;

        // 初始化编辑器
        initPolygonEditor();

        // 根据模式加载现有多边形
        if (mode === 'edit' && currentBuildingId) {
            // 获取当前楼栋的多边形数据
            $.ajax({
                url: 'BuildingServlet',
                type: 'POST',
                data: {
                    method: 'getById',
                    id: currentBuildingId
                },
                success: function(response) {
                    try {
                        const data = JSON.parse(response);
                        if (data.success && data.data) {
                            const building = data.data;

                            if (building.polygonCoords && building.polygonCoords.trim() !== '') {
                                const polygonData = JSON.parse(building.polygonCoords);
                                const latlngs = polygonData.map(coord => [coord.lat, coord.lng]);

                                const existingPolygon = L.polygon(latlngs, {
                                    color: building.color || '#3498db',
                                    fillColor: building.color || '#3498db',
                                    fillOpacity: 0.5
                                });

                                drawnItems.addLayer(existingPolygon);
                                editorMap.fitBounds(existingPolygon.getBounds());
                                updatePolygonCoordsText();
                                $('#savePolygonBtn').prop('disabled', false);
                            }
                        }
                    } catch (e) {
                        console.error('加载现有多边形失败:', e);
                    }
                },
                error: function() {
                    console.error('获取楼栋信息失败');
                }
            });
        }

        // 显示模态框
        $('#polygonEditorModal').modal('show');
    }

    // 开始绘制
    function startDrawing() {
        if (!editorMap) return;

        // 清除现有图形
        drawnItems.clearLayers();
        $('#polygonCoordsText').val('');
        $('#savePolygonBtn').prop('disabled', false);

        // 激活多边形绘制工具
        const polygonDrawer = new L.Draw.Polygon(editorMap, drawControl.options.draw.polygon);
        polygonDrawer.enable();
        isDrawing = true;
    }

    // 更新多边形坐标文本
    function updatePolygonCoordsText() {
        const layers = drawnItems.getLayers();
        if (layers.length === 0) return;

        const polygon = layers[0];
        const latlngs = polygon.getLatLngs()[0];

        const coords = latlngs.map(latlng => ({
            lat: latlng.lat.toFixed(6),
            lng: latlng.lng.toFixed(6)
        }));

        $('#polygonCoordsText').val(JSON.stringify(coords, null, 2));
    }

    // 保存多边形
    function savePolygon() {
        updatePolygonCoordsText();
        Swal.fire('保存成功', '多边形已保存，点击"应用多边形"按钮将更新到楼栋信息中', 'success');
    }

    // 清除多边形
    function clearPolygon() {
        drawnItems.clearLayers();
        $('#polygonCoordsText').val('');
        $('#savePolygonBtn').prop('disabled', true);
        isDrawing = false;
    }

    // 应用多边形
    function applyPolygon() {
        const coordsText = $('#polygonCoordsText').val();
        if (!coordsText.trim()) {
            Swal.fire('错误', '请先绘制多边形', 'error');
            return;
        }

        if (polygonEditorMode === 'add') {
            // 将多边形坐标添加到添加表单
            $('#addPolygonCoords').val(coordsText);
            $('#polygonEditorModal').modal('hide');
            Swal.fire('成功', '多边形已应用到添加表单', 'success');
        } else if (polygonEditorMode === 'edit') {
            // 将多边形坐标添加到编辑表单
            $('#editPolygonCoords').val(coordsText);
            $('#polygonEditorModal').modal('hide');
            Swal.fire('成功', '多边形已应用到编辑表单', 'success');
        }
    }

    // 编辑多边形按钮点击事件
    function editPolygon() {
        if (!currentBuildingId) {
            Swal.fire('提示', '请先选择一个楼栋', 'info');
            return;
        }
        openPolygonEditor('edit');
    }

    // 添加楼栋
    function addBuilding() {
        const formData = $('#addBuildingForm').serialize();

        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: formData + '&method=add',
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success) {
                        Swal.fire(
                            '添加成功',
                            data.message,
                            'success'
                        ).then(() => {
                            $('#addBuildingModal').modal('hide');
                            location.reload();
                        });
                    } else {
                        Swal.fire(
                            '添加失败',
                            data.message,
                            'error'
                        );
                    }
                } catch (e) {
                    Swal.fire(
                        '操作完成',
                        response,
                        'info'
                    ).then(() => {
                        location.reload();
                    });
                }
            },
            error: function() {
                Swal.fire(
                    '添加失败',
                    '网络错误，请稍后重试',
                    'error'
                );
            }
        });
    }

    // 编辑楼栋
    function editBuilding() {
        if (!currentBuildingId) {
            Swal.fire('提示', '请先选择一个楼栋', 'info');
            return;
        }

        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: {
                method: 'getById',
                id: currentBuildingId
            },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success && data.data) {
                        const building = data.data;

                        // 填充表单
                        $('#editBuildingId').val(building.id);
                        $('#editCommunityId').val(building.communityId);
                        $('#editBuildingNo').val(building.buildingNo);
                        $('#editBuildingName').val(building.buildingName || '');
                        $('#editBuildingType').val(building.buildingType);
                        $('#editTotalFloors').val(building.totalFloors);
                        $('#editTotalUnits').val(building.totalUnits);
                        $('#editTotalRooms').val(building.totalRooms);
                        $('#editAreaSize').val(building.areaSize || 0);
                        $('#editColor').val(building.color || '#3498db');
                        $('#editCoordX').val(building.coordX);
                        $('#editCoordY').val(building.coordY);
                        $('#editPolygonCoords').val(building.polygonCoords || '');
                        $('#editStatus').val(building.status);

                        // 更新显示值
                        $('#editCoordXValue').text(building.coordX);
                        $('#editCoordYValue').text(building.coordY);

                        // 显示模态框
                        $('#editBuildingModal').modal('show');
                    }
                } catch (e) {
                    console.error('解析楼栋信息失败:', e);
                }
            },
            error: function() {
                Swal.fire(
                    '获取信息失败',
                    '网络错误，请稍后重试',
                    'error'
                );
            }
        });
    }

    // 更新楼栋
    function updateBuilding() {
        const formData = $('#editBuildingForm').serialize();

        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: formData + '&method=update',
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success) {
                        Swal.fire(
                            '更新成功',
                            data.message,
                            'success'
                        ).then(() => {
                            $('#editBuildingModal').modal('hide');
                            location.reload();
                        });
                    } else {
                        Swal.fire(
                            '更新失败',
                            data.message,
                            'error'
                        );
                    }
                } catch (e) {
                    Swal.fire(
                        '操作完成',
                        response,
                        'info'
                    ).then(() => {
                        location.reload();
                    });
                }
            },
            error: function() {
                Swal.fire(
                    '更新失败',
                    '网络错误，请稍后重试',
                    'error'
                );
            }
        });
    }

    // 删除楼栋
    function deleteBuilding() {
        if (!currentBuildingId) {
            Swal.fire('提示', '请先选择一个楼栋', 'info');
            return;
        }

        const buildingName = $('#buildingNo').text();

        Swal.fire({
            title: '确认删除楼栋',
            text: '您确定要删除楼栋"' + buildingName + '"吗？此操作不可恢复！',
            icon: 'error',
            showCancelButton: true,
            confirmButtonColor: '#d33',
            cancelButtonColor: '#3085d6',
            confirmButtonText: '确认删除',
            cancelButtonText: '取消'
        }).then((result) => {
            if (result.isConfirmed) {
                $.ajax({
                    url: 'BuildingServlet',
                    type: 'POST',
                    data: {
                        method: 'delete',
                        id: currentBuildingId
                    },
                    success: function(response) {
                        try {
                            const data = JSON.parse(response);
                            if (data.success) {
                                Swal.fire(
                                    '删除成功',
                                    data.message,
                                    'success'
                                ).then(() => {
                                    location.reload();
                                });
                            } else {
                                Swal.fire(
                                    '删除失败',
                                    data.message,
                                    'error'
                                );
                            }
                        } catch (e) {
                            Swal.fire(
                                '操作完成',
                                response,
                                'info'
                            ).then(() => {
                                location.reload();
                            });
                        }
                    },
                    error: function() {
                        Swal.fire(
                            '删除失败',
                            '网络错误，请稍后重试',
                            'error'
                        );
                    }
                });
            }
        });
    }

    // 检查楼栋编号是否已存在
    function checkBuildingNoExists(mode) {
        const communityId = <%= communityId %>;
        let buildingNo, excludeId;

        if (mode === 'add') {
            buildingNo = $('#addBuildingNo').val();
            excludeId = 0;
        } else {
            buildingNo = $('#editBuildingNo').val();
            excludeId = $('#editBuildingId').val() || 0;
        }

        if (!buildingNo.trim()) return;

        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: {
                method: 'checkBuildingNo',
                communityId: communityId,
                buildingNo: buildingNo,
                excludeId: excludeId
            },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    const feedbackId = mode === 'add' ? '#addBuildingNoFeedback' : '#editBuildingNoFeedback';
                    const inputId = mode === 'add' ? '#addBuildingNo' : '#editBuildingNo';
                    const btnId = mode === 'add' ? '#addBuildingBtn' : '#editBuildingForm button[type="submit"]';

                    if (data.exists) {
                        $(inputId).addClass('is-invalid');
                        $(feedbackId).show();
                        $(btnId).prop('disabled', true);
                    } else {
                        $(inputId).removeClass('is-invalid');
                        $(feedbackId).hide();
                        $(btnId).prop('disabled', false);
                    }
                } catch (e) {
                    console.error('解析响应失败:', e);
                }
            },
            error: function() {
                console.error('检查楼栋编号失败');
            }
        });
    }

    // 初始化表单验证
    function initFormValidation() {
        // 隐藏验证反馈
        $('#addBuildingNoFeedback').hide();
        $('#editBuildingNoFeedback').hide();
    }

    // 绑定表格中的按钮事件
    function bindTableEvents() {
        // 查看按钮
        $('.view-building').click(function() {
            const buildingId = $(this).data('id');
            selectBuilding(buildingId);

            // 滚动到地图区域
            $('html, body').animate({
                scrollTop: $('#buildingMap').offset().top - 100
            }, 500);
        });

        // 编辑按钮
        $('.edit-building').click(function() {
            currentBuildingId = $(this).data('id');
            editBuilding();
        });

        // 切换状态按钮
        $('.toggle-building-status').click(function() {
            const buildingId = $(this).data('id');
            const currentStatus = $(this).data('status');
            const newStatus = currentStatus == 1 ? 0 : 1;
            const actionText = currentStatus == 1 ? '停用' : '启用';
            const buildingName = $(this).closest('tr').find('td:nth-child(2) strong').text();

            Swal.fire({
                title: '确认' + actionText + '楼栋',
                text: '您确定要' + actionText + '楼栋"' + buildingName + '"吗？',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#3085d6',
                cancelButtonColor: '#d33',
                confirmButtonText: '确认',
                cancelButtonText: '取消'
            }).then((result) => {
                if (result.isConfirmed) {
                    $.ajax({
                        url: 'BuildingServlet',
                        type: 'POST',
                        data: {
                            method: 'toggleStatus',
                            id: buildingId,
                            status: newStatus
                        },
                        success: function(response) {
                            try {
                                const data = JSON.parse(response);
                                if (data.success) {
                                    Swal.fire(
                                        '操作成功',
                                        data.message,
                                        'success'
                                    ).then(() => {
                                        location.reload();
                                    });
                                } else {
                                    Swal.fire(
                                        '操作失败',
                                        data.message,
                                        'error'
                                    );
                                }
                            } catch (e) {
                                Swal.fire(
                                    '操作完成',
                                    response,
                                    'info'
                                ).then(() => {
                                    location.reload();
                                });
                            }
                        },
                        error: function() {
                            Swal.fire(
                                '操作失败',
                                '网络错误，请稍后重试',
                                'error'
                            );
                        }
                    });
                }
            });
        });

        // 删除按钮
        $('.delete-building').click(function() {
            const buildingId = $(this).data('id');
            const buildingName = $(this).data('name');

            Swal.fire({
                title: '确认删除楼栋',
                text: '您确定要删除楼栋"' + buildingName + '"吗？此操作不可恢复！',
                icon: 'error',
                showCancelButton: true,
                confirmButtonColor: '#d33',
                cancelButtonColor: '#3085d6',
                confirmButtonText: '确认删除',
                cancelButtonText: '取消'
            }).then((result) => {
                if (result.isConfirmed) {
                    $.ajax({
                        url: 'BuildingServlet',
                        type: 'POST',
                        data: {
                            method: 'delete',
                            id: buildingId
                        },
                        success: function(response) {
                            try {
                                const data = JSON.parse(response);
                                if (data.success) {
                                    Swal.fire(
                                        '删除成功',
                                        data.message,
                                        'success'
                                    ).then(() => {
                                        location.reload();
                                    });
                                } else {
                                    Swal.fire(
                                        '删除失败',
                                        data.message,
                                        'error'
                                    );
                                }
                            } catch (e) {
                                Swal.fire(
                                    '操作完成',
                                    response,
                                    'info'
                                ).then(() => {
                                    location.reload();
                                });
                            }
                        },
                        error: function() {
                            Swal.fire(
                                '删除失败',
                                '网络错误，请稍后重试',
                                'error'
                            );
                        }
                    });
                }
            });
        });
    }

    // 坐标滑块更新函数
    function updateCoordXValue(value) {
        $('#coordXValue').text(value);
    }

    function updateCoordYValue(value) {
        $('#coordYValue').text(value);
    }

    function updateEditCoordXValue(value) {
        $('#editCoordXValue').text(value);
    }

    function updateEditCoordYValue(value) {
        $('#editCoordYValue').text(value);
    }

    // 切换小区
    function changeCommunity(communityId) {
        window.location.href = 'admin_building_manage.jsp?community_id=' + communityId;
    }

    // 导出数据
    function exportData() {
        window.location.href = 'BuildingServlet?method=export&communityId=' + <%= communityId %>;
    }

    // 刷新页面
    function refreshPage() {
        location.reload();
    }
</script>
</body>
</html>

<%!
    // JSP方法：获取楼栋类型对应的颜色
    private String getBuildingTypeColor(String buildingType) {
        switch (buildingType) {
            case "residential": return "#3498db";
            case "commercial": return "#e74c3c";
            case "office": return "#2ecc71";
            default: return "#f39c12";
        }
    }
%>