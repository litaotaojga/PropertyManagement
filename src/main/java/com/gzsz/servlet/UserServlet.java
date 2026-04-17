package com.gzsz.servlet;

import com.gzsz.util.DBUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

@WebServlet(name = "UserServlet", urlPatterns = {"/user"})  // 修改为 /user
public class UserServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置请求和响应的字符编码为UTF-8
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        String action = request.getParameter("action");

        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "list":
                listUsers(request, response);
                break;
            case "add":
                addUser(request, response);
                break;
            case "delete":
                deleteUser(request, response);
                break;
            case "enable":
                updateUserStatus(request, response, 1);
                break;
            case "disable":
                updateUserStatus(request, response, 0);
                break;
            default:
                listUsers(request, response);
                break;
        }
    }

    // 添加用户方法
    private void addUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            // 获取表单参数
            String username = request.getParameter("username");
            String phone = request.getParameter("phone");
            String password = request.getParameter("password");
            String roleStr = request.getParameter("role");
            String statusStr = request.getParameter("status");

            // 参数验证
            if (username == null || username.trim().isEmpty()) {
                request.setAttribute("message", "用户名不能为空");
                request.setAttribute("messageType", "error");
                forwardToAddPage(request, response);
                return;
            }

            if (password == null || password.trim().isEmpty()) {
                request.setAttribute("message", "密码不能为空");
                request.setAttribute("messageType", "error");
                forwardToAddPage(request, response);
                return;
            }

            // 转换参数类型
            int role = Integer.parseInt(roleStr);
            int status = Integer.parseInt(statusStr);

            // 检查用户名是否已存在
            conn = DBUtil.getConnection();
            String checkSql = "SELECT COUNT(*) as count FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, username);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next() && rs.getInt("count") > 0) {
                request.setAttribute("message", "用户名已存在，请使用其他用户名");
                request.setAttribute("messageType", "error");
                forwardToAddPage(request, response);
                return;
            }
            rs.close();
            pstmt.close();

            // 密码加密
            String encryptedPassword = encryptPassword(password);

            // 获取当前时间
            Timestamp currentTime = new Timestamp(System.currentTimeMillis());

            // 插入用户数据 - 修改这里！将password改为userpassword
            String sql = "INSERT INTO users (username, phone, userpassword, role, status, create_time, last_login_time, login_count) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, phone);
            pstmt.setString(3, encryptedPassword);
            pstmt.setInt(4, role);
            pstmt.setInt(5, status);
            pstmt.setTimestamp(6, currentTime);
            pstmt.setTimestamp(7, null); // 最后登录时间为空
            pstmt.setInt(8, 0); // 登录次数为0

            int result = pstmt.executeUpdate();

            if (result > 0) {
                request.setAttribute("message", "用户添加成功！");
                request.setAttribute("messageType", "success");
                // 添加成功后跳转到用户列表
                listUsers(request, response);
            } else {
                request.setAttribute("message", "用户添加失败！");
                request.setAttribute("messageType", "error");
                forwardToAddPage(request, response);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "数据库操作失败: " + e.getMessage());
            request.setAttribute("messageType", "error");
            forwardToAddPage(request, response);
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("message", "参数格式错误: " + e.getMessage());
            request.setAttribute("messageType", "error");
            forwardToAddPage(request, response);
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 转发到添加用户页面
    private void forwardToAddPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("user_add.jsp");
        dispatcher.forward(request, response);
    }

    // 密码加密方法（使用MD5）
    private String encryptPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            md.update(password.getBytes());
            byte[] digest = md.digest();
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            e.printStackTrace();
            return password; // 如果加密失败，返回原密码（实际项目中应该处理异常）
        }
    }

    // 原有的listUsers方法保持不变
    private void listUsers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            // 获取数据库连接
            conn = DBUtil.getConnection();

            // 调试信息
            System.out.println("UserServlet: 数据库连接成功！");

            // 执行查询
            String sql = "SELECT * FROM users ORDER BY id DESC";
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);

            // 创建一个List来存储用户数据
            List<Map<String, Object>> userList = new ArrayList<>();
            int count = 0;
            while (rs.next()) {
                count++;
                Map<String, Object> user = new HashMap<>();
                user.put("id", rs.getInt("id"));
                user.put("username", rs.getString("username"));
                user.put("phone", rs.getString("phone"));
                user.put("role", rs.getInt("role"));
                user.put("status", rs.getInt("status"));
                user.put("create_time", rs.getTimestamp("create_time"));
                user.put("last_login_time", rs.getTimestamp("last_login_time"));
                user.put("login_count", rs.getInt("login_count"));
                userList.add(user);
            }

            // 调试信息
            System.out.println("UserServlet: 查询到 " + userList.size() + " 条记录");

            // 将List存入request属性
            request.setAttribute("userList", userList);

            // 获取统计信息
            getStatistics(request, conn);

            // 转发到JSP页面
            RequestDispatcher dispatcher = request.getRequestDispatcher("admin_user_list.jsp");
            dispatcher.forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "数据库查询失败: " + e.getMessage());
            RequestDispatcher dispatcher = request.getRequestDispatcher("error.jsp");
            dispatcher.forward(request, response);
        } finally {
            // 关闭资源
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 原有的getStatistics方法保持不变
    private void getStatistics(HttpServletRequest request, Connection conn) {
        Statement stmt = null;
        ResultSet rs = null;

        try {
            stmt = conn.createStatement();

            // 总用户数
            rs = stmt.executeQuery("SELECT COUNT(*) as total FROM users");
            if (rs.next()) {
                int total = rs.getInt("total");
                request.setAttribute("totalUsers", total);
            }
            rs.close();

            // 正常用户数
            rs = stmt.executeQuery("SELECT COUNT(*) as active FROM users WHERE status = 1");
            if (rs.next()) {
                int active = rs.getInt("active");
                request.setAttribute("activeUsers", active);
            }
            rs.close();

            // 禁用用户数
            rs = stmt.executeQuery("SELECT COUNT(*) as inactive FROM users WHERE status = 0");
            if (rs.next()) {
                int inactive = rs.getInt("inactive");
                request.setAttribute("inactiveUsers", inactive);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    // 原有的deleteUser方法保持不变
    private void deleteUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        Connection conn = null;
        Statement stmt = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            String sql = "DELETE FROM users WHERE id = " + id;
            int result = stmt.executeUpdate(sql);

            if (result > 0) {
                request.setAttribute("message", "用户删除成功！");
                request.setAttribute("messageType", "success");
            } else {
                request.setAttribute("message", "用户删除失败！");
                request.setAttribute("messageType", "error");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "操作失败: " + e.getMessage());
            request.setAttribute("messageType", "error");
        } finally {
            try {
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        listUsers(request, response);
    }

    // 原有的updateUserStatus方法保持不变
    private void updateUserStatus(HttpServletRequest request, HttpServletResponse response, int status)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        Connection conn = null;
        Statement stmt = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            String sql = "UPDATE users SET status = " + status + " WHERE id = " + id;
            int result = stmt.executeUpdate(sql);

            if (result > 0) {
                request.setAttribute("message", status == 1 ? "用户已启用！" : "用户已禁用！");
                request.setAttribute("messageType", "success");
            } else {
                request.setAttribute("message", "操作失败！");
                request.setAttribute("messageType", "error");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "操作失败: " + e.getMessage());
            request.setAttribute("messageType", "error");
        } finally {
            try {
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        listUsers(request, response);
    }
}