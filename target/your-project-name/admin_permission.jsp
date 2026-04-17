<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.gzsz.util.DBUtil" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="public_admin_header.jsp"%>

<%
    // 如果后端未设置属性，则使用模拟数据（包含所有侧边栏菜单）
    List<Map<String, Object>> permissionTree = (List<Map<String, Object>>) request.getAttribute("permissionTree");
    List<Map<String, Object>> roleList = (List<Map<String, Object>>) request.getAttribute("roleList");
    List<Integer> currentRolePerms = (List<Integer>) request.getAttribute("currentRolePerms");

    if (permissionTree == null) {
        // ==================== 构建完整的权限树（共9个顶级菜单） ====================
        permissionTree = new ArrayList<>();

        // 1. 系统概览
        Map<String, Object> overview = new HashMap<>();
        overview.put("id", 1);
        overview.put("name", "系统概览");
        overview.put("parentId", 0);
        overview.put("pageUrl", null);
        List<Map<String, Object>> overviewChildren = new ArrayList<>();
        Map<String, Object> overviewLeaf = new HashMap<>();
        overviewLeaf.put("id", 101);
        overviewLeaf.put("name", "系统概览");
        overviewLeaf.put("parentId", 1);
        overviewLeaf.put("pageUrl", "admin_home.jsp");
        overviewLeaf.put("children", new ArrayList<>());
        overviewChildren.add(overviewLeaf);
        overview.put("children", overviewChildren);
        permissionTree.add(overview);

        // 2. 用户管理
        Map<String, Object> userMgr = new HashMap<>();
        userMgr.put("id", 2);
        userMgr.put("name", "用户管理");
        userMgr.put("parentId", 0);
        userMgr.put("pageUrl", null);
        List<Map<String, Object>> userChildren = new ArrayList<>();
        Map<String, Object> userList = new HashMap<>();
        userList.put("id", 201);
        userList.put("name", "用户列表");
        userList.put("parentId", 2);
        userList.put("pageUrl", "admin_user_list.jsp");
        userList.put("children", new ArrayList<>());
        userChildren.add(userList);
        Map<String, Object> permissionSet = new HashMap<>();
        permissionSet.put("id", 202);
        permissionSet.put("name", "权限设置");
        permissionSet.put("parentId", 2);
        permissionSet.put("pageUrl", "admin_permission.jsp");
        permissionSet.put("children", new ArrayList<>());
        userChildren.add(permissionSet);
        userMgr.put("children", userChildren);
        permissionTree.add(userMgr);

        // 3. 审批管理
        Map<String, Object> approvalMgr = new HashMap<>();
        approvalMgr.put("id", 3);
        approvalMgr.put("name", "审批管理");
        approvalMgr.put("parentId", 0);
        approvalMgr.put("pageUrl", null);
        List<Map<String, Object>> approvalChildren = new ArrayList<>();
        String[][] approvalItems = {
                {"301", "待审批列表", "admin_approval_list.jsp"},
                {"302", "审批历史", "admin_approval_history.jsp"},
                {"303", "审批设置", "admin_approval_config.jsp"}
        };
        for (String[] item : approvalItems) {
            Map<String, Object> leaf = new HashMap<>();
            leaf.put("id", Integer.parseInt(item[0]));
            leaf.put("name", item[1]);
            leaf.put("parentId", 3);
            leaf.put("pageUrl", item[2]);
            leaf.put("children", new ArrayList<>());
            approvalChildren.add(leaf);
        }
        approvalMgr.put("children", approvalChildren);
        permissionTree.add(approvalMgr);

        // 4. 小区管理
        Map<String, Object> communityMgr = new HashMap<>();
        communityMgr.put("id", 4);
        communityMgr.put("name", "小区管理");
        communityMgr.put("parentId", 0);
        communityMgr.put("pageUrl", null);
        List<Map<String, Object>> communityChildren = new ArrayList<>();
        String[][] communityItems = {
                {"401", "小区列表", "admin_community_list.jsp"},
                {"402", "添加小区", "admin_community_add.jsp"},
                {"403", "楼栋管理", "admin_building_manage.jsp"},
                {"404", "房间管理", "admin_room_manage.jsp"}
        };
        for (String[] item : communityItems) {
            Map<String, Object> leaf = new HashMap<>();
            leaf.put("id", Integer.parseInt(item[0]));
            leaf.put("name", item[1]);
            leaf.put("parentId", 4);
            leaf.put("pageUrl", item[2]);
            leaf.put("children", new ArrayList<>());
            communityChildren.add(leaf);
        }
        communityMgr.put("children", communityChildren);
        permissionTree.add(communityMgr);

        // 5. 系统配置
        Map<String, Object> systemConfig = new HashMap<>();
        systemConfig.put("id", 5);
        systemConfig.put("name", "系统配置");
        systemConfig.put("parentId", 0);
        systemConfig.put("pageUrl", null);
        List<Map<String, Object>> systemChildren = new ArrayList<>();
        String[][] systemItems = {
                {"501", "系统参数", "admin_system_config.jsp"},
                {"502", "费用设置", "admin_fee_config.jsp"},
                {"503", "通知设置", "admin_notice_config.jsp"},
                {"504", "数据清理", "admin_data_clean.jsp"}
        };
        for (String[] item : systemItems) {
            Map<String, Object> leaf = new HashMap<>();
            leaf.put("id", Integer.parseInt(item[0]));
            leaf.put("name", item[1]);
            leaf.put("parentId", 5);
            leaf.put("pageUrl", item[2]);
            leaf.put("children", new ArrayList<>());
            systemChildren.add(leaf);
        }
        systemConfig.put("children", systemChildren);
        permissionTree.add(systemConfig);

        // 6. 数据监控
        Map<String, Object> dataMonitor = new HashMap<>();
        dataMonitor.put("id", 6);
        dataMonitor.put("name", "数据监控");
        dataMonitor.put("parentId", 0);
        dataMonitor.put("pageUrl", null);
        List<Map<String, Object>> dataChildren = new ArrayList<>();
        String[][] dataItems = {
                {"601", "数据概览", "admin_stat_overview.jsp"},
                {"602", "用户统计", "admin_stat_user.jsp"},
                {"603", "费用统计", "admin_stat_fee.jsp"},
                {"604", "报表导出", "admin_stat_report.jsp"}
        };
        for (String[] item : dataItems) {
            Map<String, Object> leaf = new HashMap<>();
            leaf.put("id", Integer.parseInt(item[0]));
            leaf.put("name", item[1]);
            leaf.put("parentId", 6);
            leaf.put("pageUrl", item[2]);
            leaf.put("children", new ArrayList<>());
            dataChildren.add(leaf);
        }
        dataMonitor.put("children", dataChildren);
        permissionTree.add(dataMonitor);

        // 7. 操作日志
        Map<String, Object> operationLog = new HashMap<>();
        operationLog.put("id", 7);
        operationLog.put("name", "操作日志");
        operationLog.put("parentId", 0);
        operationLog.put("pageUrl", null);
        List<Map<String, Object>> logChildren = new ArrayList<>();
        Map<String, Object> logLeaf = new HashMap<>();
        logLeaf.put("id", 701);
        logLeaf.put("name", "操作日志");
        logLeaf.put("parentId", 7);
        logLeaf.put("pageUrl", "admin_operation_log.jsp");
        logLeaf.put("children", new ArrayList<>());
        logChildren.add(logLeaf);
        operationLog.put("children", logChildren);
        permissionTree.add(operationLog);

        // 8. 系统监控
        Map<String, Object> systemMonitor = new HashMap<>();
        systemMonitor.put("id", 8);
        systemMonitor.put("name", "系统监控");
        systemMonitor.put("parentId", 0);
        systemMonitor.put("pageUrl", null);
        List<Map<String, Object>> monitorChildren = new ArrayList<>();
        Map<String, Object> monitorLeaf = new HashMap<>();
        monitorLeaf.put("id", 801);
        monitorLeaf.put("name", "系统监控");
        monitorLeaf.put("parentId", 8);
        monitorLeaf.put("pageUrl", "admin_system_monitor.jsp");
        monitorLeaf.put("children", new ArrayList<>());
        monitorChildren.add(monitorLeaf);
        systemMonitor.put("children", monitorChildren);
        permissionTree.add(systemMonitor);

        // 9. 个人设置
        Map<String, Object> personal = new HashMap<>();
        personal.put("id", 9);
        personal.put("name", "个人设置");
        personal.put("parentId", 0);
        personal.put("pageUrl", null);
        List<Map<String, Object>> personalChildren = new ArrayList<>();
        String[][] personalItems = {
                {"901", "个人资料", "admin_profile.jsp"},
                {"902", "修改密码", "change-password.jsp"}
        };
        for (String[] item : personalItems) {
            Map<String, Object> leaf = new HashMap<>();
            leaf.put("id", Integer.parseInt(item[0]));
            leaf.put("name", item[1]);
            leaf.put("parentId", 9);
            leaf.put("pageUrl", item[2]);
            leaf.put("children", new ArrayList<>());
            personalChildren.add(leaf);
        }
        personal.put("children", personalChildren);
        permissionTree.add(personal);
    }

    if (roleList == null) {
        roleList = new ArrayList<>();
        Map<String, Object> role1 = new HashMap<>();
        role1.put("id", 1);
        role1.put("name", "系统管理员");
        roleList.add(role1);
        Map<String, Object> role2 = new HashMap<>();
        role2.put("id", 0);
        role2.put("name", "物业管理员");
        roleList.add(role2);
        Map<String, Object> role3 = new HashMap<>();
        role3.put("id", 2);
        role3.put("name", "普通用户");
        roleList.add(role3);
    }

    if (currentRolePerms == null) {
        // 默认系统管理员权限：所有叶子节点ID（>100）
        currentRolePerms = Arrays.asList(101, 201, 202, 301, 302, 303, 401, 402, 403, 404,
                501, 502, 503, 504, 601, 602, 603, 604, 701, 801, 901, 902);
    }

    request.setAttribute("permissionTree", permissionTree);
    request.setAttribute("roleList", roleList);
    request.setAttribute("currentRolePerms", currentRolePerms);

    // 构建所有角色的权限数据，用于前端切换
    Map<Integer, List<Integer>> allRolePerms = new HashMap<>();
    allRolePerms.put(1, Arrays.asList(101, 201, 202, 301, 302, 303, 401, 402, 403, 404,
            501, 502, 503, 504, 601, 602, 603, 604, 701, 801, 901, 902)); // 系统管理员
    allRolePerms.put(0, Arrays.asList(101, 201, 301, 302, 401, 403, 404,
            601, 602, 701, 901, 902)); // 物业管理员（示例）
    allRolePerms.put(2, Arrays.asList(101, 901, 902)); // 普通用户
    request.setAttribute("allRolePermsJson", new com.google.gson.Gson().toJson(allRolePerms));
%>

<div class="container-fluid">
    <!-- 页面内容与之前相同，无需修改 -->
    <div class="row">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h5 class="card-title">权限分配管理</h5>
                    <p class="card-text">为不同角色分配菜单页面访问权限。</p>
                </div>
                <div class="card-body">
                    <div class="row">
                        <!-- 角色列表 -->
                        <div class="col-md-3">
                            <div class="list-group" id="roleList" role="tablist">
                                <c:forEach var="role" items="${roleList}" varStatus="status">
                                    <a class="list-group-item list-group-item-action ${status.first ? 'active' : ''}"
                                       data-role-id="${role.id}"
                                       data-role-name="${role.name}"
                                       href="javascript:void(0);"
                                       role="tab">
                                            ${role.name}
                                    </a>
                                </c:forEach>
                            </div>
                        </div>
                        <!-- 权限面板 -->
                        <div class="col-md-9">
                            <div class="tab-content">
                                <div class="tab-pane active" id="permissionPanel" role="tabpanel">
                                    <div class="d-flex justify-content-between mb-3">
                                        <h6>菜单权限列表</h6>
                                        <div>
                                            <button type="button" class="btn btn-sm btn-outline-secondary" id="expandAllBtn">展开全部</button>
                                            <button type="button" class="btn btn-sm btn-outline-secondary" id="collapseAllBtn">折叠全部</button>
                                        </div>
                                    </div>
                                    <div id="permissionTree">
                                        <ul class="permission-tree">
                                            <c:forEach var="node" items="${permissionTree}">
                                                <c:set var="node" value="${node}" scope="request"/>
                                                <c:import url="permission_tree_node.jsp" />
                                            </c:forEach>
                                        </ul>
                                    </div>
                                    <div class="mt-3">
                                        <button type="button" class="btn btn-primary" id="savePermissionBtn">保存权限</button>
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

<!-- 将所有角色的权限数据嵌入页面 -->
<script>
    var allRolePermissions = ${allRolePermsJson};
    var currentRoleId = ${roleList[0].id};
</script>

<style>
    /* 样式保持不变 */
    .permission-tree, .permission-tree ul {
        list-style: none;
        padding-left: 20px;
    }
    .permission-tree li {
        margin: 5px 0;
    }
    .permission-tree .folder {
        cursor: pointer;
        user-select: none;
    }
    .permission-tree .folder i {
        transition: transform 0.2s;
    }
    .permission-tree .folder.open i {
        transform: rotate(90deg);
    }
    .permission-tree .checkbox-item {
        margin-left: 5px;
    }
    .permission-tree .checkbox-item input[type="checkbox"] {
        margin-right: 5px;
    }
    .permission-tree .children {
        margin-left: 20px;
    }
</style>

<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script>
    $(document).ready(function() {
        function setPermissions(permIds) {
            $('#permissionTree input[type="checkbox"]').prop('checked', false).prop('indeterminate', false);
            $('#permissionTree input[type="checkbox"][name="permissionIds"]').each(function() {
                var permId = $(this).data('permission-id');
                if (permIds.indexOf(permId) !== -1) {
                    $(this).prop('checked', true);
                }
            });
            $('#permissionTree .folder').each(function() {
                updateParentCheckbox($(this));
            });
        }

        function updateParentCheckbox(parentDiv) {
            var parentCheckbox = parentDiv.find('> input[type="checkbox"]');
            var childrenCheckboxes = parentDiv.siblings('ul.children').find('> li > div > input[type="checkbox"]');
            var total = childrenCheckboxes.length;
            var checked = childrenCheckboxes.filter(':checked').length;
            if (checked === 0) {
                parentCheckbox.prop('checked', false);
                parentCheckbox.prop('indeterminate', false);
            } else if (checked === total) {
                parentCheckbox.prop('checked', true);
                parentCheckbox.prop('indeterminate', false);
            } else {
                parentCheckbox.prop('checked', false);
                parentCheckbox.prop('indeterminate', true);
            }
        }

        $('#expandAllBtn').on('click', function() {
            $('.permission-tree .children').show();
            $('.permission-tree .folder i').removeClass('bx-chevron-right').addClass('bx-chevron-down');
        });
        $('#collapseAllBtn').on('click', function() {
            $('.permission-tree .children').hide();
            $('.permission-tree .folder i').removeClass('bx-chevron-down').addClass('bx-chevron-right');
        });

        $(document).on('click', '.permission-tree .folder', function(e) {
            if ($(e.target).is('input[type="checkbox"]')) return;
            var icon = $(this).find('i');
            var children = $(this).siblings('ul.children');
            if (children.is(':visible')) {
                children.hide();
                icon.removeClass('bx-chevron-down').addClass('bx-chevron-right');
            } else {
                children.show();
                icon.removeClass('bx-chevron-right').addClass('bx-chevron-down');
            }
        });

        $(document).on('change', '.permission-tree .folder > input[type="checkbox"]', function() {
            var isChecked = $(this).prop('checked');
            $(this).closest('li').find('> ul.children > li > div > input[type="checkbox"]').prop('checked', isChecked);
            var parentFolder = $(this).closest('li').parent().closest('li').find('> .folder');
            if (parentFolder.length) {
                updateParentCheckbox(parentFolder);
            }
        });

        $(document).on('change', '.permission-tree .children input[type="checkbox"]', function() {
            var parentFolder = $(this).closest('ul.children').closest('li').find('> .folder');
            updateParentCheckbox(parentFolder);
            var upperFolder = parentFolder.closest('li').parent().closest('li').find('> .folder');
            if (upperFolder.length) {
                updateParentCheckbox(upperFolder);
            }
        });

        $('#roleList a').on('click', function() {
            $('#roleList a').removeClass('active');
            $(this).addClass('active');
            var roleId = $(this).data('role-id');
            var permIds = allRolePermissions[roleId] || [];
            setPermissions(permIds);
        });

        setPermissions(allRolePermissions[currentRoleId]);

        $('#savePermissionBtn').on('click', function() {
            var roleId = $('#roleList a.active').data('role-id');
            var selectedPerms = [];
            $('#permissionTree input[type="checkbox"][name="permissionIds"]:checked').each(function() {
                selectedPerms.push($(this).data('permission-id'));
            });
            $.ajax({
                url: '${pageContext.request.contextPath}/admin/permission/save',
                method: 'POST',
                data: {
                    roleId: roleId,
                    permissionIds: selectedPerms
                },
                dataType: 'json',
                success: function(res) {
                    if (res.success) {
                        alert('权限保存成功！');
                    } else {
                        alert('保存失败：' + res.message);
                    }
                },
                error: function() {
                    alert('网络错误，请稍后重试。');
                }
            });
        });
    });
</script>

<%@ include file="public_admin_footer.jsp"%>