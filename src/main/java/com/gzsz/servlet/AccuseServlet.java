package com.gzsz.servlet;

import com.gzsz.util.DBUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "AccuseServlet", urlPatterns = "/accuse")
public class AccuseServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String method = request.getParameter("method");

        if ("login".equals(method)) {
            handleLogin(request, response);
        } else if ("logout".equals(method)) {
            handleLogout(request, response);
        } else if ("register".equals(method)) {
            handleRegister(request, response);
        } else if ("changepwd".equals(method)) {
            handleChangePassword(request, response);
        } else {
            response.sendRedirect("login.jsp");
        }
    }

    // ==================== 登录处理 ====================
    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("userpassword");

        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "用户名和密码不能为空");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        try {
            if (DBUtil.validateUser(username, password)) {
                Map<String, Object> userInfo = DBUtil.getUserInfo(username);

                if (userInfo != null) {
                    HttpSession session = request.getSession();
                    Integer userId = (Integer) userInfo.get("id");
                    Integer role = (Integer) userInfo.get("role");

                    session.setAttribute("user_id", userId);
                    session.setAttribute("userId", userId);
                    session.setAttribute("username", userInfo.get("username"));
                    session.setAttribute("phone", userInfo.get("phone"));
                    session.setAttribute("role", role);

                    DBUtil.updateLoginInfo(username);

                    // 物业管理员特殊处理：获取管辖的小区列表
                    if (role == 0 && userId != null) {
                        Connection conn = null;
                        PreparedStatement pstmt = null;
                        ResultSet rs = null;
                        List<Integer> communityIds = new ArrayList<>();
                        Integer primaryCommunityId = null;
                        String primaryCommunityName = null;

                        try {
                            String sql = "SELECT c.id, c.community_name FROM community c " +
                                    "JOIN admin_community ac ON c.id = ac.community_id " +
                                    "WHERE ac.admin_id = ? ORDER BY ac.is_primary DESC, ac.id";
                            conn = DBUtil.getConnection();
                            pstmt = conn.prepareStatement(sql);
                            pstmt.setInt(1, userId);
                            rs = pstmt.executeQuery();

                            while (rs.next()) {
                                int cid = rs.getInt("id");
                                communityIds.add(cid);
                                if (primaryCommunityId == null) {
                                    primaryCommunityId = cid;
                                    primaryCommunityName = rs.getString("community_name");
                                }
                            }

                            session.setAttribute("communityIds", communityIds);
                            session.setAttribute("communityId", primaryCommunityId);
                            session.setAttribute("communityName", primaryCommunityName);

                        } catch (SQLException e) {
                            e.printStackTrace();
                            session.setAttribute("communityIds", new ArrayList<>());
                            session.setAttribute("communityId", null);
                            session.setAttribute("communityName", null);
                        } finally {
                            DBUtil.close(rs, pstmt, conn);
                        }
                    }

                    // 住户特殊处理：获取业主和房屋信息
                    if (role == 2 && userId != null) {
                        Map<String, Object> ownerInfo = DBUtil.getOwnerByUserId(userId);
                        if (ownerInfo != null) {
                            session.setAttribute("residentName", ownerInfo.get("name"));
                            Integer ownerId = (Integer) ownerInfo.get("id");
                            // 获取房屋信息
                            Map<String, Object> houseInfo = DBUtil.getHouseByOwnerId(ownerId);
                            if (houseInfo != null) {
                                String building = (String) houseInfo.get("building_no");
                                String unit = (String) houseInfo.get("unit_no");
                                String room = (String) houseInfo.get("room_no");
                                String roomNumber = building;
                                if (unit != null && !unit.isEmpty()) {
                                    roomNumber += unit + "单元";
                                }
                                roomNumber += room + "室";
                                session.setAttribute("roomNumber", roomNumber);
                                Integer communityId = (Integer) houseInfo.get("community_id");
                                session.setAttribute("communityId", communityId);
                                session.setAttribute("communityName", DBUtil.getCommunityNameById(communityId));
                            } else {
                                session.setAttribute("roomNumber", null);
                                session.setAttribute("communityName", null);
                            }
                        } else {
                            session.setAttribute("residentName", null);
                            session.setAttribute("roomNumber", null);
                            session.setAttribute("communityName", null);
                        }
                    }

                    // 根据角色重定向
                    if (role == 1) {
                        response.sendRedirect("admin_home.jsp");
                    } else if (role == 0) {
                        response.sendRedirect("manager_home.jsp");
                    } else {
                        response.sendRedirect("resident_home.jsp");
                    }
                } else {
                    request.setAttribute("error", "获取用户信息异常");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                }
            } else {
                request.setAttribute("error", "用户名或密码错误");
                request.setAttribute("username", username);
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "系统错误：" + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    // ==================== 注册处理 ====================
    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String phone = request.getParameter("phone");
        String roleStr = request.getParameter("role");
        String password = request.getParameter("userpassword");
        String confirmPwd = request.getParameter("confirmpassword");

        // 1. 基础非空校验
        if (username == null || username.trim().isEmpty() ||
                phone == null || phone.trim().isEmpty() ||
                roleStr == null || roleStr.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                confirmPwd == null || confirmPwd.trim().isEmpty()) {
            request.setAttribute("regError", "所有字段均为必填项");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // 2. 用户名长度校验
        if (username.length() > 20) {
            request.setAttribute("regError", "用户名不能超过20个字符");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // 3. 手机号格式校验
        if (!phone.matches("^1[3-9]\\d{9}$")) {
            request.setAttribute("regError", "手机号格式不正确（11位数字，以1开头）");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // 4. 角色转换
        int role;
        if ("owner".equals(roleStr)) {
            role = 2; // 住户
        } else if ("staff".equals(roleStr)) {
            role = 0; // 物业管理人员
        } else {
            request.setAttribute("regError", "请选择有效的角色");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // 5. 密码校验
        if (password.length() < 6) {
            request.setAttribute("regError", "密码长度至少为6位");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        if (!password.equals(confirmPwd)) {
            request.setAttribute("regError", "两次输入的密码不一致");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        try {
            // 6. 检查用户名是否已存在
            if (DBUtil.checkUsernameExists(username)) {
                request.setAttribute("regError", "用户名已存在，请换一个");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            // 7. 执行注册（密码自动 MD5 加密）
            int result = DBUtil.addUser(username, password, phone, role);
            if (result > 0) {
                request.setAttribute("success", "注册成功！请登录");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            } else {
                request.setAttribute("regError", "注册失败，请稍后重试");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("regError", "系统错误：" + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    // ==================== 修改密码处理 ====================
    private void handleChangePassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String oldPwd = request.getParameter("oldPassword");
        String newPwd = request.getParameter("newPassword");
        String confirmPwd = request.getParameter("confirmPassword");

        if (oldPwd == null || newPwd == null || confirmPwd == null ||
                oldPwd.trim().isEmpty() || newPwd.trim().isEmpty() || confirmPwd.trim().isEmpty()) {
            request.setAttribute("error", "所有密码字段不能为空");
            request.getRequestDispatcher("change-password.jsp").forward(request, response);
            return;
        }

        if (newPwd.length() < 6) {
            request.setAttribute("error", "新密码长度至少6位");
            request.getRequestDispatcher("change-password.jsp").forward(request, response);
            return;
        }

        if (!newPwd.equals(confirmPwd)) {
            request.setAttribute("error", "两次输入的新密码不一致");
            request.getRequestDispatcher("change-password.jsp").forward(request, response);
            return;
        }

        int result = DBUtil.changePassword(username, oldPwd, newPwd);
        if (result > 0) {
            request.setAttribute("success", "密码修改成功，请重新登录");
            session.invalidate();
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "原密码错误");
            request.getRequestDispatcher("change-password.jsp").forward(request, response);
        }
    }

    // ==================== 退出处理 ====================
    private void handleLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}