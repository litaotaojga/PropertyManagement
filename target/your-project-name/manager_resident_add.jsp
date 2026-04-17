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

    // 获取后台传来的提示消息
    String errorMsg = (String) request.getAttribute("error");
    String successMsg = (String) request.getAttribute("success");
%>
<!doctype html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="icon" href="./assets/images/favicon-32x32.png" type="image/png"/>
    <link href="./assets/plugins/vectormap/jquery-jvectormap-2.0.2.css" rel="stylesheet"/>
    <link href="./assets/plugins/simplebar/css/simplebar.css" rel="stylesheet"/>
    <link href="./assets/plugins/perfect-scrollbar/css/perfect-scrollbar.css" rel="stylesheet"/>
    <link href="./assets/plugins/metismenu/css/metisMenu.min.css" rel="stylesheet"/>
    <link href="./assets/css/pace.min.css" rel="stylesheet"/>
    <script src="./assets/js/pace.min.js"></script>
    <link href="./assets/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500&display=swap" rel="stylesheet">
    <link href="./assets/css/app.css" rel="stylesheet">
    <link href="./assets/css/icons.css" rel="stylesheet">
    <link rel="stylesheet" href="./assets/css/dark-theme.css"/>
    <link rel="stylesheet" href="./assets/css/semi-dark.css"/>
    <link rel="stylesheet" href="./assets/css/header-colors.css"/>
    <title>办理入住 - 理性物业管理系统</title>
    <style>
        .metismenu ul a .bx-right-arrow-alt { display: none; }
        .metismenu ul a { padding-left: 30px !important; }
        .metismenu .has-arrow::after { display: none !important; }
        .form-section {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
        }
        .form-section-title {
            font-size: 18px;
            font-weight: 600;
            color: #495057;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 2px solid #dee2e6;
        }
        .required-field::after {
            content: " *";
            color: #dc3545;
        }
        .avatar-upload {
            text-align: center;
            margin-bottom: 20px;
        }
        .avatar-preview {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            border: 3px solid #e9ecef;
            overflow: hidden;
            margin: 0 auto 10px;
            background-color: #f8f9fa;
        }
        .avatar-preview img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .file-upload-btn {
            display: inline-block;
            padding: 8px 20px;
            background: #6c757d;
            color: white;
            border-radius: 5px;
            cursor: pointer;
            transition: background 0.3s;
        }
        .file-upload-btn:hover {
            background: #5a6268;
        }
        .id-card-preview {
            width: 100%;
            max-width: 300px;
            height: 180px;
            border: 2px dashed #dee2e6;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6c757d;
            font-size: 14px;
            margin-top: 10px;
            background-color: #f8f9fa;
        }
        .form-note {
            background: #e7f3ff;
            border-left: 4px solid #0d6efd;
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 4px;
        }
        .form-note i {
            color: #0d6efd;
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
                        <input type="text" class="form-control search-control" placeholder="搜索住户、费用、报修...">
                        <span class="position-absolute top-50 search-show translate-middle-y"><i class='bx bx-search'></i></span>
                        <span class="position-absolute top-50 search-close translate-middle-y"><i class='bx bx-x'></i></span>
                    </div>
                </div>
                <div class="top-menu ms-auto">
                    <ul class="navbar-nav align-items-center">
                        <!-- 顶部菜单保持不变 -->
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
                        <!-- 下拉菜单保持不变 -->
                    </ul>
                </div>
            </nav>
        </div>
    </header>
    <!--end header -->
    <!--start page wrapper -->
    <div class="page-wrapper">
        <div class="page-content">
            <div class="row">
                <div class="col-xl-12">
                    <div class="d-flex align-items-center justify-content-between">
                        <h3 class="mb-0 text-uppercase">办理入住</h3>
                        <div>
                            <a href="manager_owner_list.jsp" class="btn btn-outline-secondary">
                                <i class='bx bx-list-ul'></i> 查看业主列表
                            </a>
                        </div>
                    </div>
                    <hr/>

                    <!-- 提示信息区域 -->
                    <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class='bx bx-error-circle'></i> <%= errorMsg %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <% } %>
                    <% if (successMsg != null && !successMsg.isEmpty()) { %>
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class='bx bx-check-circle'></i> <%= successMsg %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <% } %>

                    <div class="form-note">
                        <i class='bx bx-info-circle'></i>
                        <strong>温馨提示：</strong>本页面用于登记业主入住信息。业主账户需由业主本人在物业管理平台上自行注册。
                        请确保填写准确的手机号和身份证号，以便业主后续注册账户时验证身份。
                    </div>

                    <div class="card border-top border-0 border-4 border-primary">
                        <div class="card-body p-5">
                            <div class="card-title d-flex align-items-center">
                                <div><i class="bx bxs-user-plus me-1 font-22 text-primary"></i></div>
                                <h5 class="mb-0 text-primary">业主入住信息登记</h5>
                            </div>
                            <hr>

                            <form class="row g-3" action="ManagerResidentServlet" method="post" onsubmit="return validateResidentForm()" enctype="multipart/form-data">
                                <input type="hidden" name="action" value="addResident">
                                <input type="hidden" name="communityId" value="<%= session.getAttribute("communityId") %>">

                                <!-- 第一部分：基本信息 -->
                                <div class="form-section">
                                    <div class="form-section-title">
                                        <i class='bx bx-user-circle me-2'></i>基本信息
                                    </div>
                                    <div class="row">
                                        <div class="col-md-4">
                                            <div class="avatar-upload">
                                                <div class="avatar-preview" id="avatarPreview">
                                                    <img src="./assets/images/avatars/default-avatar.png" alt="头像预览">
                                                </div>
                                                <input type="file" id="avatar" name="avatar" accept="image/*" style="display:none;">
                                                <label for="avatar" class="file-upload-btn">
                                                    <i class='bx bx-camera me-1'></i>上传头像
                                                </label>
                                            </div>
                                        </div>
                                        <div class="col-md-8">
                                            <div class="row">
                                                <div class="col-md-6">
                                                    <label for="ownerName" class="form-label required-field">业主姓名</label>
                                                    <input type="text" class="form-control" id="ownerName" name="ownerName" placeholder="请输入业主姓名" required>
                                                </div>
                                                <div class="col-md-6">
                                                    <label for="gender" class="form-label required-field">性别</label>
                                                    <select id="gender" class="form-select" name="gender" required>
                                                        <option value="">请选择性别</option>
                                                        <option value="男">男</option>
                                                        <option value="女">女</option>
                                                    </select>
                                                </div>
                                                <div class="col-md-6">
                                                    <label for="idCard" class="form-label required-field">身份证号</label>
                                                    <input type="text" class="form-control" id="idCard" name="idCard" placeholder="请输入18位身份证号" required pattern="\d{17}[\dXx]">
                                                    <small class="text-muted">请输入18位有效身份证号码（用于业主注册验证）</small>
                                                </div>
                                                <div class="col-md-6">
                                                    <label for="birthDate" class="form-label">出生日期</label>
                                                    <input type="date" class="form-control" id="birthDate" name="birthDate">
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-4">
                                            <label for="phone" class="form-label required-field">联系电话</label>
                                            <input type="tel" class="form-control" id="phone" name="phone" placeholder="请输入手机号码" required pattern="1[3-9]\d{9}">
                                            <small class="text-muted">请输入11位有效手机号码（用于业主注册验证）</small>
                                        </div>
                                        <div class="col-md-4">
                                            <label for="email" class="form-label">电子邮箱</label>
                                            <input type="email" class="form-control" id="email" name="email" placeholder="请输入邮箱地址">
                                        </div>
                                        <div class="col-md-4">
                                            <label for="wechat" class="form-label">微信号</label>
                                            <input type="text" class="form-control" id="wechat" name="wechat" placeholder="请输入微信号">
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-4">
                                            <label for="emergencyContact" class="form-label">紧急联系人</label>
                                            <input type="text" class="form-control" id="emergencyContact" name="emergencyContact" placeholder="请输入紧急联系人姓名">
                                        </div>
                                        <div class="col-md-4">
                                            <label for="emergencyPhone" class="form-label">紧急联系电话</label>
                                            <input type="tel" class="form-control" id="emergencyPhone" name="emergencyPhone" placeholder="请输入紧急联系电话">
                                        </div>
                                        <div class="col-md-4">
                                            <label for="nationality" class="form-label">国籍/民族</label>
                                            <input type="text" class="form-control" id="nationality" name="nationality" placeholder="如：中国/汉族" value="中国/汉族">
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-12">
                                            <label for="address" class="form-label">联系地址</label>
                                            <input type="text" class="form-control" id="address" name="address" placeholder="请输入详细联系地址">
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-6">
                                            <label for="maritalStatus" class="form-label">婚姻状况</label>
                                            <select id="maritalStatus" class="form-select" name="maritalStatus">
                                                <option value="">请选择</option>
                                                <option value="未婚">未婚</option>
                                                <option value="已婚">已婚</option>
                                                <option value="离异">离异</option>
                                                <option value="丧偶">丧偶</option>
                                            </select>
                                        </div>
                                        <div class="col-md-6">
                                            <label for="education" class="form-label">学历</label>
                                            <select id="education" class="form-select" name="education">
                                                <option value="">请选择</option>
                                                <option value="初中及以下">初中及以下</option>
                                                <option value="高中/中专">高中/中专</option>
                                                <option value="大专">大专</option>
                                                <option value="本科">本科</option>
                                                <option value="硕士">硕士</option>
                                                <option value="博士">博士</option>
                                            </select>
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-12">
                                            <label for="occupation" class="form-label">职业</label>
                                            <input type="text" class="form-control" id="occupation" name="occupation" placeholder="请输入职业信息">
                                        </div>
                                    </div>
                                </div>

                                <!-- 第二部分：房产信息 -->
                                <div class="form-section">
                                    <div class="form-section-title">
                                        <i class='bx bx-home me-2'></i>房产信息
                                    </div>
                                    <div class="row">
                                        <div class="col-md-3">
                                            <label for="buildingNo" class="form-label required-field">楼栋号</label>
                                            <select id="buildingNo" class="form-select" name="buildingNo" required>
                                                <option value="">请选择楼栋</option>
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label for="unitNo" class="form-label">单元号</label>
                                            <select id="unitNo" class="form-select" name="unitNo">
                                                <option value="">请选择单元</option>
                                                <option value="1">1单元</option>
                                                <option value="2">2单元</option>
                                                <option value="3">3单元</option>
                                                <option value="4">4单元</option>
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label for="floorNo" class="form-label">楼层</label>
                                            <input type="number" class="form-control" id="floorNo" name="floorNo" placeholder="如：5" min="1" max="50">
                                        </div>
                                        <div class="col-md-3">
                                            <label for="roomNo" class="form-label required-field">房间号</label>
                                            <input type="text" class="form-control" id="roomNo" name="roomNo" placeholder="如：101、202、1501" required>
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-4">
                                            <label for="roomType" class="form-label">房屋类型</label>
                                            <select id="roomType" class="form-select" name="roomType">
                                                <option value="">请选择类型</option>
                                                <option value="普通住宅">普通住宅</option>
                                                <option value="公寓">公寓</option>
                                                <option value="别墅">别墅</option>
                                                <option value="商铺">商铺</option>
                                                <option value="写字楼">写字楼</option>
                                                <option value="车位">车位</option>
                                            </select>
                                        </div>
                                        <div class="col-md-4">
                                            <label for="area" class="form-label">房屋面积</label>
                                            <div class="input-group">
                                                <input type="number" class="form-control" id="area" name="area" placeholder="请输入面积" step="0.01" min="0">
                                                <span class="input-group-text">平方米</span>
                                            </div>
                                        </div>
                                        <div class="col-md-4">
                                            <label for="roomStatus" class="form-label">房屋状态</label>
                                            <select id="roomStatus" class="form-select" name="roomStatus">
                                                <option value="空置" selected>空置</option>
                                                <option value="已入住">已入住</option>
                                                <option value="装修中">装修中</option>
                                                <option value="待售">待售</option>
                                            </select>
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-4">
                                            <label for="moveInDate" class="form-label required-field">入住日期</label>
                                            <input type="date" class="form-control" id="moveInDate" name="moveInDate" required>
                                        </div>
                                        <div class="col-md-4">
                                            <label for="contractStartDate" class="form-label">合同开始日期</label>
                                            <input type="date" class="form-control" id="contractStartDate" name="contractStartDate">
                                        </div>
                                        <div class="col-md-4">
                                            <label for="contractEndDate" class="form-label">合同结束日期</label>
                                            <input type="date" class="form-control" id="contractEndDate" name="contractEndDate">
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-6">
                                            <label for="ownershipType" class="form-label">产权类型</label>
                                            <select id="ownershipType" class="form-select" name="ownershipType">
                                                <option value="">请选择产权类型</option>
                                                <option value="商品房">商品房</option>
                                                <option value="房改房">房改房</option>
                                                <option value="经济适用房">经济适用房</option>
                                                <option value="公租房">公租房</option>
                                                <option value="廉租房">廉租房</option>
                                                <option value="自建房">自建房</option>
                                            </select>
                                        </div>
                                        <div class="col-md-6">
                                            <label for="propertyRightNo" class="form-label">产权证号</label>
                                            <input type="text" class="form-control" id="propertyRightNo" name="propertyRightNo" placeholder="请输入产权证号">
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-12">
                                            <label for="remark" class="form-label">备注信息</label>
                                            <textarea class="form-control" id="remark" name="remark" rows="3" placeholder="请输入其他备注信息"></textarea>
                                        </div>
                                    </div>
                                </div>

                                <!-- 第三部分：证件上传 -->
                                <div class="form-section">
                                    <div class="form-section-title">
                                        <i class='bx bx-id-card me-2'></i>证件上传
                                    </div>
                                    <div class="row">
                                        <div class="col-md-6">
                                            <label for="idCardFront" class="form-label">身份证正面照</label>
                                            <input type="file" class="form-control" id="idCardFront" name="idCardFront" accept="image/*">
                                            <div class="id-card-preview" id="idCardFrontPreview">身份证正面预览</div>
                                        </div>
                                        <div class="col-md-6">
                                            <label for="idCardBack" class="form-label">身份证背面照</label>
                                            <input type="file" class="form-control" id="idCardBack" name="idCardBack" accept="image/*">
                                            <div class="id-card-preview" id="idCardBackPreview">身份证背面预览</div>
                                        </div>
                                    </div>
                                    <div class="row mt-3">
                                        <div class="col-md-6">
                                            <label for="propertyCertificate" class="form-label">房产证照片</label>
                                            <input type="file" class="form-control" id="propertyCertificate" name="propertyCertificate" accept="image/*">
                                            <div class="id-card-preview" id="propertyCertPreview">房产证预览</div>
                                        </div>
                                        <div class="col-md-6">
                                            <label for="contractFile" class="form-label">合同文件</label>
                                            <input type="file" class="form-control" id="contractFile" name="contractFile" accept=".pdf,.doc,.docx,.jpg,.png">
                                            <small class="text-muted">支持PDF、Word、图片格式</small>
                                        </div>
                                    </div>
                                </div>

                                <!-- 提交按钮 -->
                                <div class="col-12">
                                    <div class="form-note">
                                        <i class='bx bx-bell'></i>
                                        <strong>信息确认：</strong>请确认以上信息填写准确无误。提交后，业主可以使用填写的手机号和身份证号在物业管理平台自行注册账户。
                                    </div>
                                    <div class="form-check mb-3">
                                        <input class="form-check-input" type="checkbox" id="agreeCheck" required>
                                        <label class="form-check-label" for="agreeCheck">
                                            我已确认所有信息真实有效，并已告知业主需自行在物业管理平台注册账户
                                        </label>
                                    </div>
                                    <div class="d-flex justify-content-between">
                                        <button type="button" class="btn btn-secondary" onclick="resetForm()">
                                            <i class='bx bx-reset'></i> 重置表单
                                        </button>
                                        <div>
                                            <button type="submit" class="btn btn-primary px-5">
                                                <i class='bx bx-save'></i> 提交入住信息
                                            </button>
                                            <a href="manager_owner_list.jsp" class="btn btn-outline-secondary px-5 ms-2">
                                                取消返回
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <!--end page wrapper -->
    <div class="overlay toggle-icon"></div>
    <a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
    <footer class="page-footer">
        <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 物业管理平台. All right reserved.</p>
    </footer>
</div>
<!--end wrapper-->
<script src="./assets/js/bootstrap.bundle.min.js"></script>
<script src="./assets/js/jquery.min.js"></script>
<script src="./assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="./assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="./assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<script src="./assets/plugins/chartjs/js/Chart.min.js"></script>
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 自动跳转：如果存在成功消息，3秒后跳转到业主列表页面
        var successMsg = '<%= successMsg != null ? successMsg : "" %>';
        if (successMsg && successMsg.trim() !== "") {
            setTimeout(function() {
                window.location.href = "manager_owner_list.jsp";
            }, 3000);
        }

        // 加载楼栋列表
        function loadBuildings() {
            var communityId = $('input[name="communityId"]').val();
            if (!communityId) return;
            $.ajax({
                url: 'GetBuildingServlet',
                type: 'GET',
                data: { communityId: communityId },
                dataType: 'json',
                success: function(buildings) {
                    var $buildingSelect = $('#buildingNo');
                    $buildingSelect.empty().append('<option value="">请选择楼栋</option>');
                    $.each(buildings, function(i, b) {
                        $buildingSelect.append('<option value="' + b.building_no + '">' + b.building_name + '</option>');
                    });
                },
                error: function(xhr, status, error) {
                    console.error('加载楼栋失败:', error);
                }
            });
        }

        loadBuildings();

        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'manager_resident_add.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 头像预览
        $('#avatar').change(function() {
            readURL(this, '#avatarPreview img');
        });
        $('#idCardFront').change(function() {
            readURL(this, null, '#idCardFrontPreview');
        });
        $('#idCardBack').change(function() {
            readURL(this, null, '#idCardBackPreview');
        });
        $('#propertyCertificate').change(function() {
            readURL(this, null, '#propertyCertPreview');
        });

        // 身份证号自动计算出生日期
        $('#idCard').on('blur', function() {
            var idCard = $(this).val();
            if (idCard.length === 18) {
                var year = idCard.substr(6, 4);
                var month = idCard.substr(10, 2);
                var day = idCard.substr(12, 2);
                $('#birthDate').val(year + '-' + month + '-' + day);
            }
        });

        // 设置默认入住日期为今天
        var today = new Date().toISOString().split('T')[0];
        $('#moveInDate').val(today);

        // 合同日期联动
        $('#contractStartDate').change(function() {
            if ($(this).val() && !$('#contractEndDate').val()) {
                var startDate = new Date($(this).val());
                startDate.setFullYear(startDate.getFullYear() + 1);
                var endDate = startDate.toISOString().split('T')[0];
                $('#contractEndDate').val(endDate);
            }
        });

        // 楼层自动填充（根据房间号）
        $('#roomNo').on('blur', function() {
            var roomNo = $(this).val();
            if (roomNo && roomNo.length >= 2) {
                var floorMatch = roomNo.match(/^(\d{1,2})/);
                if (floorMatch && floorMatch[1]) {
                    var floorNum = parseInt(floorMatch[1]);
                    if (floorNum > 0 && floorNum < 100) {
                        $('#floorNo').val(floorNum);
                    }
                }
            }
        });
    });

    function readURL(input, imgSelector, previewDivSelector) {
        if (input.files && input.files[0]) {
            var reader = new FileReader();
            reader.onload = function(e) {
                if (imgSelector) {
                    $(imgSelector).attr('src', e.target.result);
                }
                if (previewDivSelector) {
                    $(previewDivSelector).html('<img src="' + e.target.result + '" style="max-width:100%;max-height:100%;">');
                }
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    function validateResidentForm() {
        var idCard = $('#idCard').val();
        if (idCard && !isValidIDCard(idCard)) {
            alert('请输入有效的18位身份证号码');
            $('#idCard').focus();
            return false;
        }
        var phone = $('#phone').val();
        if (phone && !isValidPhone(phone)) {
            alert('请输入有效的11位手机号码');
            $('#phone').focus();
            return false;
        }
        var moveInDate = $('#moveInDate').val();
        if (!moveInDate) {
            alert('请选择入住日期');
            $('#moveInDate').focus();
            return false;
        }
        var contractStartDate = $('#contractStartDate').val();
        var contractEndDate = $('#contractEndDate').val();
        if (contractStartDate && contractEndDate) {
            var start = new Date(contractStartDate);
            var end = new Date(contractEndDate);
            if (start >= end) {
                alert('合同结束日期必须晚于开始日期');
                $('#contractEndDate').focus();
                return false;
            }
        }
        return true;
    }

    function isValidIDCard(idCard) {
        var reg = /^\d{17}[\dXx]$/;
        return reg.test(idCard);
    }

    function isValidPhone(phone) {
        var reg = /^1[3-9]\d{9}$/;
        return reg.test(phone);
    }

    function resetForm() {
        if (confirm('确定要重置表单吗？所有已填写的内容将被清空。')) {
            document.querySelector('form').reset();
            $('#avatarPreview img').attr('src', './assets/images/avatars/default-avatar.png');
            $('#idCardFrontPreview').html('身份证正面预览');
            $('#idCardBackPreview').html('身份证背面预览');
            $('#propertyCertPreview').html('房产证预览');
            var today = new Date().toISOString().split('T')[0];
            $('#moveInDate').val(today);
            $('#nationality').val('中国/汉族');
            $('#roomStatus').val('空置');
        }
    }
</script>
</body>
</html>