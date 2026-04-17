package com.gzsz.servlet;

import com.gzsz.util.DBUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/permissionPage")
public class PermissionPageServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 获取权限树
        List<Map<String, Object>> tree = DBUtil.getPermissionTree();
        // 获取角色列表
        List<Map<String, Object>> roles = DBUtil.getRoles();
        // 默认获取系统管理员（role=1）的权限，也可以在页面切换时通过刷新页面传递 roleId 参数
        List<Integer> currentRolePerms = DBUtil.getPermissionIdsByRole(1);

        req.setAttribute("permissionTree", tree);
        req.setAttribute("roleList", roles);
        req.setAttribute("currentRolePerms", currentRolePerms);

        req.getRequestDispatcher("/admin/admin_permission_server.jsp").forward(req, resp);
    }
}