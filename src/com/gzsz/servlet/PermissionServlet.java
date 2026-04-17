package com.gzsz.servlet;

import com.google.gson.Gson;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;

@WebServlet("/admin/permission/*")
public class PermissionServlet extends HttpServlet {
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json;charset=UTF-8");

        try {
            if ("/tree".equals(pathInfo)) {
                // 返回模拟权限树
                resp.getWriter().write(gson.toJson(buildMockTree()));
            } else if ("/roles".equals(pathInfo)) {
                // 返回模拟角色列表
                resp.getWriter().write(gson.toJson(buildMockRoles()));
            } else if ("/rolePermissions".equals(pathInfo)) {
                // 根据角色ID返回模拟权限ID列表
                String roleIdStr = req.getParameter("roleId");
                int roleId = (roleIdStr == null) ? 1 : Integer.parseInt(roleIdStr);
                resp.getWriter().write(gson.toJson(getMockPermIdsByRole(roleId)));
            } else if ("/init".equals(pathInfo)) {
                // 返回合并的初始化数据
                String roleIdStr = req.getParameter("roleId");
                int roleId = (roleIdStr == null) ? 1 : Integer.parseInt(roleIdStr);
                Map<String, Object> initData = new HashMap<>();
                initData.put("tree", buildMockTree());
                initData.put("roles", buildMockRoles());
                initData.put("currentRolePerms", getMockPermIdsByRole(roleId));
                resp.getWriter().write(gson.toJson(initData));
            } else {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Server error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json;charset=UTF-8");

        if ("/save".equals(pathInfo)) {
            // 模拟保存成功
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", "保存成功（模拟）");
            resp.getWriter().write(gson.toJson(result));
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- 模拟数据生成方法 ----------
    private List<Map<String, Object>> buildMockTree() {
        List<Map<String, Object>> tree = new ArrayList<>();

        // 系统概览
        Map<String, Object> overview = new HashMap<>();
        overview.put("id", 1);
        overview.put("name", "系统概览");
        overview.put("parentId", 0);
        overview.put("pageUrl", null);
        overview.put("children", Arrays.asList(createLeaf(101, "系统概览", "admin_home.jsp")));
        tree.add(overview);

        // 用户管理
        Map<String, Object> userMgr = new HashMap<>();
        userMgr.put("id", 2);
        userMgr.put("name", "用户管理");
        userMgr.put("parentId", 0);
        userMgr.put("pageUrl", null);
        userMgr.put("children", Arrays.asList(
                createLeaf(201, "用户列表", "admin_user_list.jsp"),
                createLeaf(202, "权限设置", "admin_permission.jsp")
        ));
        tree.add(userMgr);

        // 个人设置
        Map<String, Object> profile = new HashMap<>();
        profile.put("id", 9);
        profile.put("name", "个人设置");
        profile.put("parentId", 0);
        profile.put("pageUrl", null);
        profile.put("children", Arrays.asList(
                createLeaf(901, "个人资料", "admin_profile.jsp"),
                createLeaf(902, "修改密码", "change-password.jsp")
        ));
        tree.add(profile);

        return tree;
    }

    private Map<String, Object> createLeaf(int id, String name, String pageUrl) {
        Map<String, Object> leaf = new HashMap<>();
        leaf.put("id", id);
        leaf.put("name", name);
        leaf.put("parentId", id / 100); // 简单父ID
        leaf.put("pageUrl", pageUrl);
        leaf.put("children", new ArrayList<>());
        return leaf;
    }

    private List<Map<String, Object>> buildMockRoles() {
        List<Map<String, Object>> roles = new ArrayList<>();
        roles.add(createRole(1, "系统管理员"));
        roles.add(createRole(0, "物业管理员"));
        roles.add(createRole(2, "普通用户"));
        return roles;
    }

    private Map<String, Object> createRole(int id, String name) {
        Map<String, Object> role = new HashMap<>();
        role.put("id", id);
        role.put("name", name);
        return role;
    }

    private List<Integer> getMockPermIdsByRole(int roleId) {
        if (roleId == 1) {
            return Arrays.asList(101, 201, 202, 901, 902); // 系统管理员
        } else if (roleId == 0) {
            return Arrays.asList(101, 201, 901, 902); // 物业管理员
        } else {
            return Arrays.asList(101, 901, 902); // 普通用户
        }
    }
}