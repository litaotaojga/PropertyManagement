<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.gzsz.bean.Building" %>
<%@ page import="com.gzsz.bean.Community" %>
<%@ page import="com.gzsz.dao.BuildingDAO" %>
<%@ page import="com.gzsz.dao.CommunityDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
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

    // 验证角色 - 物业管理员（假设角色值为0）
    if (role == null || role != 0) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    // 获取物业管理员管理的小区ID（从会话中获取，若没有则从数据库获取）
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        Map<String, Object> userInfo = com.gzsz.util.DBUtil.getUserInfo(username);
        if (userInfo != null) {
            userId = (Integer) userInfo.get("id");
            session.setAttribute("userId", userId);
        }
    }
    List<Integer> communityIds = com.gzsz.util.DBUtil.getAdminCommunities(userId);
    int communityId = (communityIds != null && !communityIds.isEmpty()) ? communityIds.get(0) : 1; // 默认第一个小区
    session.setAttribute("managedCommunityId", communityId); // 存入会话供其他页面使用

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
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="icon" href="assets/images/favicon-32x32.png" type="image/png" />
    <link href="assets/plugins/simplebar/css/simplebar.css" rel="stylesheet" />
    <link href="assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet" />
    <link href="assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet" />
    <link href="assets/css/pace.min.css" rel="stylesheet" />
    <script src="assets/js/pace.min.js"></script>
    <link href="assets/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500&display=swap" rel="stylesheet">
    <link href="assets/css/app.css" rel="stylesheet">
    <link href="assets/css/icons.css" rel="stylesheet">
    <link rel="stylesheet" href="assets/css/dark-theme.css" />
    <link rel="stylesheet" href="assets/css/semi-dark.css" />
    <link rel="stylesheet" href="assets/css/header-colors.css" />
    <title>物业管理员 - 楼栋管理 | 理性物业管理系统</title>
    <style>
        .metismenu ul a .bx-right-arrow-alt { display: none; }
        .metismenu ul a { padding-left: 30px !important; }
        .metismenu .has-arrow::after { display: none !important; }
        .stats-icon {
            width: 60px;
            height: 60px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }
        .stats-number { font-size: 28px; font-weight: 700; margin-bottom: 5px; }
        .stats-label { font-size: 14px; color: #6c757d; }
        .status-badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 500; }
        .status-active { background-color: #d1fae5; color: #065f46; }
        .status-inactive { background-color: #fee2e2; color: #991b1b; }
        .type-indicator {
            display: inline-block;
            width: 12px;
            height: 12px;
            border-radius: 50%;
            margin-right: 5px;
        }
        .table-actions { white-space: nowrap; }
    </style>
</head>
<body>
<div class="wrapper">
    <!-- 侧边栏 -->
    <div class="sidebar-wrapper" data-simplebar="true">
        <div class="sidebar-header">
            <div><img src="./assets/images/logo-icon.png" class="logo-icon" alt="logo icon"></div>
            <div><h4 class="logo-text">物业管理员</h4></div>
            <div class="toggle-icon ms-auto"><i class='bx bx-arrow-to-left'></i></div>
        </div>
        <ul class="metismenu" id="menu">
            <li><a href="manager_home.jsp"><div class="parent-icon"><i class='bx bx-home-circle'></i></div><div class="menu-title">工作台</div></a></li>
            <li class="menu-label">住户管理</li>
            <li><a href="javascript:;" class="has-arrow"><div class="parent-icon"><i class="bx bx-user"></i></div><div class="menu-title">住户管理</div></a>
                <ul><li><a href="manager_resident_add.jsp"><i class='bx bx-right-arrow-alt'></i>入住办理</a></li>
                    <li><a href="manager_visitor_manage.jsp"><i class='bx bx-right-arrow-alt'></i>预定办理</a></li>
                    <li><a href="manager_owner_list.jsp"><i class='bx bx-right-arrow-alt'></i>业主信息</a></li>
                </ul>
            </li>
            <li class="menu-label">系统管理</li>
            <li><a href="javascript:;" class="has-arrow"><div class="parent-icon"><i class='bx bx-buildings'></i></div><div class="menu-title">小区管理</div></a>
                <ul><li><a href="manager_building_manage.jsp" class="active"><i class='bx bx-right-arrow-alt'></i>楼栋管理</a></li>
                    <li><a href="manager_room_manage.jsp"><i class='bx bx-right-arrow-alt'></i>房间管理</a></li>
                    <li><a href="manager_park_manage.jsp"><i class='bx bx-right-arrow-alt'></i>车位管理</a></li>
                </ul>
            </li>
            <li class="menu-label">费用管理</li>
            <li><a href="javascript:;" class="has-arrow"><div class="parent-icon"><i class='bx bx-money'></i></div><div class="menu-title">费用管理</div></a>
                <ul><li><a href="manager_fee_water.jsp"><i class='bx bx-right-arrow-alt'></i>水费</a></li>
                    <li><a href="manager_fee_electricity.jsp"><i class='bx bx-right-arrow-alt'></i>电费</a></li>
                    <li><a href="manager_fee_park.jsp"><i class='bx bx-right-arrow-alt'></i>停车费</a></li>
                    <li><a href="manager_fee_maintenance.jsp"><i class='bx bx-right-arrow-alt'></i>维修费</a></li>
                </ul>
            </li>
            <li class="menu-label">维修管理</li>
            <li><a href="javascript:;" class="has-arrow"><div class="parent-icon"><i class='bx bx-wrench'></i></div><div class="menu-title">维修管理</div></a>
                <ul><li><a href="manager_repair_list.jsp"><i class='bx bx-right-arrow-alt'></i>报修列表</a></li>
                    <li><a href="manager_repair_assign.jsp"><i class='bx bx-right-arrow-alt'></i>维修派单</a></li>
                    <li><a href="manager_facility_manage.jsp"><i class='bx bx-right-arrow-alt'></i>设施管理</a></li>
                </ul>
            </li>
            <li><a href="manager_complaint_list.jsp"><div class="parent-icon"><i class='bx bx-message-error'></i></div><div class="menu-title">投诉建议</div></a></li>
            <li><a href="javascript:;" class="has-arrow"><div class="parent-icon"><i class='bx bx-notification'></i></div><div class="menu-title">公告通知</div></a>
                <ul><li><a href="manager_notice_list.jsp"><i class='bx bx-right-arrow-alt'></i>公告列表</a></li>
                    <li><a href="manager_notice_add.jsp"><i class='bx bx-right-arrow-alt'></i>发布公告</a></li>
                    <li><a href="manager_notice_send.jsp"><i class='bx bx-right-arrow-alt'></i>发送通知</a></li>
                </ul>
            </li>
            <li class="menu-label">统计报表</li>
            <li><a href="javascript:;" class="has-arrow"><div class="parent-icon"><i class='bx bx-chart'></i></div><div class="menu-title">报表统计</div></a>
                <ul><li><a href="manager_report_fee.jsp"><i class='bx bx-right-arrow-alt'></i>费用报表</a></li>
                    <li><a href="manager_report_repair.jsp"><i class='bx bx-right-arrow-alt'></i>维修报表</a></li>
                    <li><a href="manager_report_complaint.jsp"><i class='bx bx-right-arrow-alt'></i>投诉报表</a></li>
                    <li><a href="manager_report_export.jsp"><i class='bx bx-right-arrow-alt'></i>报表导出</a></li>
                </ul>
            </li>
            <li><a href="manager_task_list.jsp"><div class="parent-icon"><i class='bx bx-task'></i></div><div class="menu-title">我的任务</div></a></li>
            <li class="menu-label">个人设置</li>
            <li><a href="manager_profile.jsp"><div class="parent-icon"><i class="bx bx-user-circle"></i></div><div class="menu-title">个人资料</div></a></li>
            <li><a href="change-password.jsp"><div class="parent-icon"><i class="bx bx-lock-alt"></i></div><div class="menu-title">修改密码</div></a></li>
        </ul>
    </div>
    <!-- end sidebar -->

    <!-- start header -->
    <header>
        <div class="topbar d-flex align-items-center">
            <nav class="navbar navbar-expand">
                <div class="mobile-toggle-menu"><i class='bx bx-menu'></i></div>
                <div class="search-bar flex-grow-1">
                    <div class="position-relative search-bar-box">
                        <input type="text" class="form-control search-control" placeholder="搜索楼栋、房间...">
                        <span class="position-absolute top-50 search-show translate-middle-y"><i class='bx bx-search'></i></span>
                        <span class="position-absolute top-50 search-close translate-middle-y"><i class='bx bx-x'></i></span>
                    </div>
                </div>
                <div class="top-menu ms-auto">
                    <ul class="navbar-nav align-items-center">
                        <!-- 通知和消息部分略 -->
                    </ul>
                </div>
                <div class="user-box dropdown">
                    <a class="d-flex align-items-center nav-link dropdown-toggle dropdown-toggle-nocaret" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                        <img src="./assets/images/avatars/avatar-2.png" class="user-img" alt="user avatar">
                        <div class="user-info ps-3">
                            <p class="user-name mb-0"><%= username != null ? username : "物业管理员" %></p>
                            <p class="designattion mb-0">物业管理员
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <br><small class="text-muted"><%= phone %></small>
                                <% } %>
                            </p>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="manager_profile.jsp"><i class="bx bx-user"></i><span>个人资料</span></a></li>
                        <li><a class="dropdown-item" href="change-password.jsp"><i class="bx bx-lock-alt"></i><span>修改密码</span></a></li>
                        <li><div class="dropdown-divider mb-0"></div></li>
                        <li><a class="dropdown-item" href="accuse?method=logout"><i class='bx bx-log-out-circle'></i><span>退出登录</span></a></li>
                    </ul>
                </div>
            </nav>
        </div>
    </header>
    <!-- end header -->

    <div class="page-wrapper">
        <div class="page-content">
            <!-- 面包屑 -->
            <div class="page-breadcrumb d-none d-sm-flex align-items-center mb-3">
                <div class="breadcrumb-title pe-3">楼栋管理</div>
                <div class="ps-3">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0 p-0">
                            <li class="breadcrumb-item"><a href="manager_home.jsp"><i class="bx bx-home-alt"></i></a></li>
                            <li class="breadcrumb-item active" aria-current="page">
                                <% if (community != null) { %>
                                <%= community.getCommunityName() %> - 楼栋管理
                                <% } else { %>楼栋管理<% } %>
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
                            <a class="dropdown-item" href="javascript:void(0)" onclick="exportData()"><i class="bx bx-download"></i> 导出数据</a>
                            <a class="dropdown-item" href="javascript:void(0)" onclick="refreshPage()"><i class="bx bx-refresh"></i> 刷新数据</a>
                        </div>
                    </div>
                </div>
            </div>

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
                                                <div class="stats-icon me-3 bg-gradient-cosmic text-white"><i class="bx bx-building"></i></div>
                                                <div><div class="stats-number"><%= buildingDAO.getBuildingCount(communityId) %></div><div class="stats-label">楼栋总数</div></div>
                                            </div>
                                        </div>
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-burning text-white"><i class="bx bx-home"></i></div>
                                                <div><div class="stats-number"><%= buildingDAO.getTotalRooms(communityId) %></div><div class="stats-label">房间总数</div></div>
                                            </div>
                                        </div>
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-lush text-white"><i class="bx bx-layer"></i></div>
                                                <div><div class="stats-number"><%= buildingDAO.getTotalFloors(communityId) %></div><div class="stats-label">总楼层数</div></div>
                                            </div>
                                        </div>
                                        <div class="col-md-3">
                                            <div class="d-flex align-items-center">
                                                <div class="stats-icon me-3 bg-gradient-kyoto text-white"><i class="bx bx-check-circle"></i></div>
                                                <div>
                                                    <% int activeCount = 0; for (Building building : buildingList) { if (building.getStatus() == 1) activeCount++; } %>
                                                    <div class="stats-number"><%= activeCount %></div><div class="stats-label">启用楼栋</div>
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

            <!-- 楼栋列表和详情卡片两列布局 -->
            <div class="row">
                <div class="col-lg-8">
                    <div class="card">
                        <div class="card-header">
                            <h5 class="card-title">楼栋列表</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table mb-0 table-hover align-middle">
                                    <thead class="table-light">
                                    <tr>
                                        <th>ID</th><th>楼栋编号</th><th>楼栋名称</th><th>楼栋类型</th><th>总层数</th><th>总单元数</th><th>总房间数</th><th>占地面积</th><th>状态</th><th>创建时间</th><th>操作</th>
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
                                    <tr data-building-id="<%= building.getId() %>">
                                        <td><%= building.getId() %></td>
                                        <td><strong><%= building.getBuildingNo() %></strong></td>
                                        <td><%= building.getBuildingName() != null ? building.getBuildingName() : "" %></td>
                                        <td><span class="type-indicator" style="background-color: <%= getBuildingTypeColor(building.getBuildingType()) %>;"></span><%= buildingTypeName %></td>
                                        <td><%= building.getTotalFloors() %></td>
                                        <td><%= building.getTotalUnits() %></td>
                                        <td><%= building.getTotalRooms() %></td>
                                        <td><%= building.getAreaSize() != null ? building.getAreaSize() + " m²" : "-" %></td>
                                        <td><span class="status-badge <%= building.getStatus() == 1 ? "status-active" : "status-inactive" %>"><%= building.getStatus() == 1 ? "启用" : "停用" %></span></td>
                                        <td><%= building.getCreateTime() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd").format(building.getCreateTime()) : "-" %></td>
                                        <td class="table-actions">
                                            <div class="btn-group" role="group">
                                                <button type="button" class="btn btn-outline-primary btn-sm view-building" data-id="<%= building.getId() %>" title="查看详情"><i class="bx bx-show"></i></button>
                                                <button type="button" class="btn btn-outline-info btn-sm edit-building" data-id="<%= building.getId() %>" title="编辑"><i class="bx bx-edit"></i></button>
                                                <button type="button" class="btn btn-outline-<%= building.getStatus() == 1 ? "warning" : "success" %> btn-sm toggle-building-status" data-id="<%= building.getId() %>" data-status="<%= building.getStatus() %>" title="<%= building.getStatus() == 1 ? "停用" : "启用" %>"><i class="bx bx-<%= building.getStatus() == 1 ? "power-off" : "check-circle" %>"></i></button>
                                                <button type="button" class="btn btn-outline-danger btn-sm delete-building" data-id="<%= building.getId() %>" data-name="<%= building.getBuildingNo() %>" title="删除"><i class="bx bx-trash"></i></button>
                                            </div>
                                        </td>
                                    </tr>
                                    <% } } else { %>
                                    <tr><td colspan="11" class="text-center py-5"><div class="text-muted"><i class="bx bx-building display-4"></i><h5 class="mt-3">暂无楼栋数据</h5><p>点击"添加楼栋"按钮创建第一个楼栋</p></div></td></tr>
                                    <% } %>
                                    </tbody>
                                </table>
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
                                <p class="text-muted">请点击表格中的"查看"按钮查看详细信息</p>
                            </div>
                            <div id="buildingDetails" style="display: none;">
                                <div class="text-center mb-4">
                                    <div class="building-icon mb-3" id="buildingIcon" style="width: 80px; height: 80px; border-radius: 12px; margin: 0 auto;"></div>
                                    <h4 id="buildingTitle">A栋 - A座</h4>
                                    <span class="status-badge" id="buildingStatusBadge">启用</span>
                                </div>
                                <div class="row mb-3">
                                    <div class="col-6"><div class="d-flex align-items-center"><i class="bx bx-building me-2 text-primary"></i><div><small class="text-muted">楼栋编号</small><h6 class="mb-0" id="buildingNo">A栋</h6></div></div></div>
                                    <div class="col-6"><div class="d-flex align-items-center"><i class="bx bx-rename me-2 text-primary"></i><div><small class="text-muted">楼栋名称</small><h6 class="mb-0" id="buildingName">A座</h6></div></div></div>
                                </div>
                                <div class="row mb-3">
                                    <div class="col-4"><div class="text-center"><div class="display-6 fw-bold" id="totalFloors">30</div><small class="text-muted">总层数</small></div></div>
                                    <div class="col-4"><div class="text-center"><div class="display-6 fw-bold" id="totalUnits">3</div><small class="text-muted">总单元数</small></div></div>
                                    <div class="col-4"><div class="text-center"><div class="display-6 fw-bold" id="totalRooms">120</div><small class="text-muted">总房间数</small></div></div>
                                </div>
                                <div class="row mb-3">
                                    <div class="col-6"><small class="text-muted">楼栋类型</small><div><span class="type-indicator" id="typeIndicator"></span><span id="buildingType">住宅</span></div></div>
                                    <div class="col-6"><small class="text-muted">占地面积</small><div id="areaSize">1000 m²</div></div>
                                </div>
                                <div class="mb-3"><small class="text-muted">创建时间</small><div id="createTime">2024-01-01</div></div>
                                <div class="d-grid gap-2">
                                    <button type="button" class="btn btn-primary" onclick="editBuilding()"><i class="bx bx-edit"></i> 编辑楼栋</button>
                                    <button type="button" class="btn btn-outline-danger" onclick="deleteBuilding()"><i class="bx bx-trash"></i> 删除楼栋</button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 添加楼栋模态框 -->
    <div class="modal fade" id="addBuildingModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header"><h5 class="modal-title">添加新楼栋</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <form id="addBuildingForm">
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6 mb-3"><label for="addBuildingNo" class="form-label">楼栋编号 *</label><input type="text" class="form-control" id="addBuildingNo" name="buildingNo" required onblur="checkBuildingNoExists('add')"><div class="invalid-feedback" id="addBuildingNoFeedback">楼栋编号已存在，请使用其他编号</div></div>
                            <div class="col-md-6 mb-3"><label for="addBuildingName" class="form-label">楼栋名称</label><input type="text" class="form-control" id="addBuildingName" name="buildingName"></div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3"><label for="addBuildingType" class="form-label">楼栋类型</label><select class="form-select" id="addBuildingType" name="buildingType"><option value="residential">住宅</option><option value="commercial">商业</option><option value="office">办公</option><option value="other">其他</option></select></div>
                            <div class="col-md-4 mb-3"><label for="addTotalFloors" class="form-label">总层数</label><input type="number" class="form-control" id="addTotalFloors" name="totalFloors" value="0" min="0"></div>
                            <div class="col-md-4 mb-3"><label for="addTotalUnits" class="form-label">总单元数</label><input type="number" class="form-control" id="addTotalUnits" name="totalUnits" value="0" min="0"></div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3"><label for="addTotalRooms" class="form-label">总房间数</label><input type="number" class="form-control" id="addTotalRooms" name="totalRooms" value="0" min="0"></div>
                            <div class="col-md-4 mb-3"><label for="addAreaSize" class="form-label">占地面积 (m²)</label><input type="number" class="form-control" id="addAreaSize" name="areaSize" value="0" min="0" step="0.01"></div>
                            <div class="col-md-4 mb-3"><label for="addColor" class="form-label">楼栋颜色</label><input type="color" class="form-control form-control-color" id="addColor" name="color" value="#3498db"></div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3"><label for="addCoordX" class="form-label">X坐标 (0-500)</label><input type="range" class="form-range" id="addCoordX" name="coordX" min="0" max="500" value="100" oninput="updateCoordXValue(this.value)"><div class="d-flex justify-content-between"><small>0</small><span id="coordXValue">100</span><small>500</small></div></div>
                            <div class="col-md-6 mb-3"><label for="addCoordY" class="form-label">Y坐标 (0-400)</label><input type="range" class="form-range" id="addCoordY" name="coordY" min="0" max="400" value="100" oninput="updateCoordYValue(this.value)"><div class="d-flex justify-content-between"><small>0</small><span id="coordYValue">100</span><small>400</small></div></div>
                        </div>
                        <div class="mb-3"><label for="addPolygonCoords" class="form-label">多边形坐标 (JSON格式)</label><textarea class="form-control" id="addPolygonCoords" name="polygonCoords" rows="3" placeholder='[{"lat": 31.2304, "lng": 121.4737}]'></textarea><div class="form-text">可选，用于地图显示（已移除地图功能，此字段可忽略）</div></div>
                        <input type="hidden" id="addCommunityId" name="communityId" value="<%= communityId %>">
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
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
                <div class="modal-header"><h5 class="modal-title">编辑楼栋信息</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <form id="editBuildingForm">
                    <div class="modal-body">
                        <input type="hidden" id="editBuildingId" name="id"><input type="hidden" id="editCommunityId" name="communityId">
                        <div class="row">
                            <div class="col-md-6 mb-3"><label for="editBuildingNo" class="form-label">楼栋编号 *</label><input type="text" class="form-control" id="editBuildingNo" name="buildingNo" required onblur="checkBuildingNoExists('edit')"><div class="invalid-feedback" id="editBuildingNoFeedback">楼栋编号已存在，请使用其他编号</div></div>
                            <div class="col-md-6 mb-3"><label for="editBuildingName" class="form-label">楼栋名称</label><input type="text" class="form-control" id="editBuildingName" name="buildingName"></div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3"><label for="editBuildingType" class="form-label">楼栋类型</label><select class="form-select" id="editBuildingType" name="buildingType"><option value="residential">住宅</option><option value="commercial">商业</option><option value="office">办公</option><option value="other">其他</option></select></div>
                            <div class="col-md-4 mb-3"><label for="editTotalFloors" class="form-label">总层数</label><input type="number" class="form-control" id="editTotalFloors" name="totalFloors" min="0"></div>
                            <div class="col-md-4 mb-3"><label for="editTotalUnits" class="form-label">总单元数</label><input type="number" class="form-control" id="editTotalUnits" name="totalUnits" min="0"></div>
                        </div>
                        <div class="row">
                            <div class="col-md-4 mb-3"><label for="editTotalRooms" class="form-label">总房间数</label><input type="number" class="form-control" id="editTotalRooms" name="totalRooms" min="0"></div>
                            <div class="col-md-4 mb-3"><label for="editAreaSize" class="form-label">占地面积 (m²)</label><input type="number" class="form-control" id="editAreaSize" name="areaSize" min="0" step="0.01"></div>
                            <div class="col-md-4 mb-3"><label for="editColor" class="form-label">楼栋颜色</label><input type="color" class="form-control form-control-color" id="editColor" name="color" value="#3498db"></div>
                        </div>
                        <div class="row">
                            <div class="col-md-6 mb-3"><label for="editCoordX" class="form-label">X坐标 (0-500)</label><input type="range" class="form-range" id="editCoordX" name="coordX" min="0" max="500" oninput="updateEditCoordXValue(this.value)"><div class="d-flex justify-content-between"><small>0</small><span id="editCoordXValue">100</span><small>500</small></div></div>
                            <div class="col-md-6 mb-3"><label for="editCoordY" class="form-label">Y坐标 (0-400)</label><input type="range" class="form-range" id="editCoordY" name="coordY" min="0" max="400" oninput="updateEditCoordYValue(this.value)"><div class="d-flex justify-content-between"><small>0</small><span id="editCoordYValue">100</span><small>400</small></div></div>
                        </div>
                        <div class="mb-3"><label for="editPolygonCoords" class="form-label">多边形坐标 (JSON格式)</label><textarea class="form-control" id="editPolygonCoords" name="polygonCoords" rows="3"></textarea><div class="form-text">可选，用于地图显示（已移除地图功能，此字段可忽略）</div></div>
                        <div class="mb-3"><label for="editStatus" class="form-label">状态</label><select class="form-select" id="editStatus" name="status"><option value="1">启用</option><option value="0">停用</option></select></div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-primary">保存修改</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <div class="overlay toggle-icon"></div>
    <a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
    <footer class="page-footer"><p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 物业管理平台. All right reserved.</p></footer>
</div>

<script src="assets/js/bootstrap.bundle.min.js"></script>
<script src="assets/js/jquery.min.js"></script>
<script src="assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<script src="assets/js/app.js"></script>
<script>
    let currentBuildingId = null;

    $(document).ready(function () {
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'manager_building_manage.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
                $(this).parents('.has-arrow').addClass('active');
            }
        });
        bindTableEvents();
        initFormValidation();

        $('#addBuildingForm').submit(function(e) { e.preventDefault(); addBuilding(); });
        $('#editBuildingForm').submit(function(e) { e.preventDefault(); updateBuilding(); });
    });

    // 绑定表格按钮事件
    // 绑定表格中的按钮事件（使用事件委托）
    function bindTableEvents() {
        // 查看按钮
        $(document).on('click', '.view-building', function() {
            const buildingId = $(this).data('id');
            selectBuilding(buildingId);
            // 滚动到地图区域
            $('html, body').animate({
                scrollTop: $('#buildingMap').offset().top - 100
            }, 500);
        });

        // 编辑按钮
        $(document).on('click', '.edit-building', function() {
            currentBuildingId = $(this).data('id');
            editBuilding();
        });

        // 切换状态按钮
        $(document).on('click', '.toggle-building-status', function() {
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
                                    Swal.fire('操作成功', data.message, 'success').then(() => {
                                        location.reload();
                                    });
                                } else {
                                    Swal.fire('操作失败', data.message, 'error');
                                }
                            } catch (e) {
                                Swal.fire('操作完成', response, 'info').then(() => {
                                    location.reload();
                                });
                            }
                        },
                        error: function() {
                            Swal.fire('操作失败', '网络错误，请稍后重试', 'error');
                        }
                    });
                }
            });
        });

        // 删除按钮
        $(document).on('click', '.delete-building', function() {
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
                                    Swal.fire('删除成功', data.message, 'success').then(() => {
                                        location.reload();
                                    });
                                } else {
                                    Swal.fire('删除失败', data.message, 'error');
                                }
                            } catch (e) {
                                Swal.fire('操作完成', response, 'info').then(() => {
                                    location.reload();
                                });
                            }
                        },
                        error: function() {
                            Swal.fire('删除失败', '网络错误，请稍后重试', 'error');
                        }
                    });
                }
            });
        });
    }

    // 显示楼栋详情（通过表格查看按钮）
    function showBuildingDetails(buildingId) {
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: { method: 'getById', id: buildingId },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success && data.data) {
                        const building = data.data;
                        currentBuildingId = buildingId;
                        $('#noBuildingSelected').hide();
                        $('#buildingDetails').show();

                        $('#buildingIcon').css('backgroundColor', building.color);
                        $('#buildingTitle').text(building.displayName || (building.buildingNo + (building.buildingName ? ' - ' + building.buildingName : '')));
                        $('#buildingNo').text(building.buildingNo);
                        $('#buildingName').text(building.buildingName || '未设置');
                        $('#totalFloors').text(building.totalFloors);
                        $('#totalUnits').text(building.totalUnits);
                        $('#totalRooms').text(building.totalRooms);
                        $('#buildingType').text(building.typeName);
                        $('#typeIndicator').css('backgroundColor', building.color);
                        $('#areaSize').text(building.areaSize > 0 ? building.areaSize + ' m²' : '未设置');
                        const createTime = new Date(building.createTime);
                        $('#createTime').text(createTime.toLocaleDateString('zh-CN'));
                        const statusBadge = $('#buildingStatusBadge');
                        statusBadge.text(building.statusText);
                        statusBadge.removeClass('status-active status-inactive');
                        statusBadge.addClass(building.status == 1 ? 'status-active' : 'status-inactive');
                    }
                } catch(e) { console.error('解析楼栋信息失败:', e); }
            },
            error: function() { Swal.fire('错误', '获取楼栋信息失败', 'error'); }
        });
    }

    function editBuilding() {
        if (!currentBuildingId) { Swal.fire('提示', '请先选择楼栋', 'info'); return; }
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: { method: 'getById', id: currentBuildingId },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success && data.data) {
                        const building = data.data;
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
                        $('#editCoordXValue').text(building.coordX);
                        $('#editCoordYValue').text(building.coordY);
                        $('#editBuildingModal').modal('show');
                    }
                } catch(e) { console.error('解析楼栋信息失败:', e); }
            },
            error: function() { Swal.fire('获取信息失败', '网络错误', 'error'); }
        });
    }

    function deleteBuilding() {
        if (!currentBuildingId) { Swal.fire('提示', '请先选择楼栋', 'info'); return; }
        const buildingName = $('#buildingNo').text();
        Swal.fire({
            title: '确认删除楼栋',
            text: '您确定要删除楼栋"' + buildingName + '"吗？此操作不可恢复！',
            icon: 'error',
            showCancelButton: true,
            confirmButtonText: '确认删除',
            cancelButtonText: '取消'
        }).then((result) => {
            if (result.isConfirmed) {
                $.ajax({
                    url: 'BuildingServlet',
                    type: 'POST',
                    data: { method: 'delete', id: currentBuildingId },
                    success: function(response) {
                        try {
                            const data = JSON.parse(response);
                            if (data.success) Swal.fire('删除成功', data.message, 'success').then(() => location.reload());
                            else Swal.fire('删除失败', data.message, 'error');
                        } catch(e) { Swal.fire('操作完成', response, 'info').then(() => location.reload()); }
                    },
                    error: function() { Swal.fire('删除失败', '网络错误', 'error'); }
                });
            }
        });
    }

    function addBuilding() {
        const formData = $('#addBuildingForm').serialize();
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: formData + '&method=add',
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success) Swal.fire('添加成功', data.message, 'success').then(() => location.reload());
                    else Swal.fire('添加失败', data.message, 'error');
                } catch(e) { Swal.fire('操作完成', response, 'info').then(() => location.reload()); }
            },
            error: function() { Swal.fire('添加失败', '网络错误', 'error'); }
        });
    }

    function updateBuilding() {
        const formData = $('#editBuildingForm').serialize();
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: formData + '&method=update',
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    if (data.success) Swal.fire('更新成功', data.message, 'success').then(() => location.reload());
                    else Swal.fire('更新失败', data.message, 'error');
                } catch(e) { Swal.fire('操作完成', response, 'info').then(() => location.reload()); }
            },
            error: function() { Swal.fire('更新失败', '网络错误', 'error'); }
        });
    }

    function checkBuildingNoExists(mode) {
        const communityId = <%= communityId %>;
        let buildingNo, excludeId;
        if (mode === 'add') { buildingNo = $('#addBuildingNo').val(); excludeId = 0; }
        else { buildingNo = $('#editBuildingNo').val(); excludeId = $('#editBuildingId').val() || 0; }
        if (!buildingNo.trim()) return;
        $.ajax({
            url: 'BuildingServlet',
            type: 'POST',
            data: { method: 'checkBuildingNo', communityId: communityId, buildingNo: buildingNo, excludeId: excludeId },
            success: function(response) {
                try {
                    const data = JSON.parse(response);
                    const feedbackId = mode === 'add' ? '#addBuildingNoFeedback' : '#editBuildingNoFeedback';
                    const inputId = mode === 'add' ? '#addBuildingNo' : '#editBuildingNo';
                    const btnId = mode === 'add' ? '#addBuildingBtn' : '#editBuildingForm button[type="submit"]';
                    if (data.exists) { $(inputId).addClass('is-invalid'); $(feedbackId).show(); $(btnId).prop('disabled', true); }
                    else { $(inputId).removeClass('is-invalid'); $(feedbackId).hide(); $(btnId).prop('disabled', false); }
                } catch(e) { console.error('解析响应失败:', e); }
            },
            error: function() { console.error('检查楼栋编号失败'); }
        });
    }

    function initFormValidation() { $('#addBuildingNoFeedback').hide(); $('#editBuildingNoFeedback').hide(); }
    function updateCoordXValue(v) { $('#coordXValue').text(v); }
    function updateCoordYValue(v) { $('#coordYValue').text(v); }
    function updateEditCoordXValue(v) { $('#editCoordXValue').text(v); }
    function updateEditCoordYValue(v) { $('#editCoordYValue').text(v); }
    function exportData() { window.location.href = 'BuildingServlet?method=export&communityId=' + <%= communityId %>; }
    function refreshPage() { location.reload(); }
</script>
<%! private String getBuildingTypeColor(String buildingType) { switch (buildingType) { case "residential": return "#3498db"; case "commercial": return "#e74c3c"; case "office": return "#2ecc71"; default: return "#f39c12"; } } %>
</body>
</html>