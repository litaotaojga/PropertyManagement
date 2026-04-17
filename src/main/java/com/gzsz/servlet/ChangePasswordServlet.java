package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/ChangePasswordServlet")
public class ChangePasswordServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String oldPassword = request.getParameter("oldPassword");
        String newPassword = request.getParameter("newPassword");

        HttpSession session = request.getSession(false);
        String username = (session != null) ? (String) session.getAttribute("username") : null;

        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean success = false;
        String errorMsg = null;

        try {
            conn = DBUtil.getConnection();

            // 验证旧密码
            String checkSql = "SELECT id FROM users WHERE username = ? AND userpassword = MD5(?)";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, username);
            pstmt.setString(2, oldPassword);
            rs = pstmt.executeQuery();

            if (!rs.next()) {
                errorMsg = "当前密码错误";
                return;
            }
            rs.close();
            pstmt.close();

            // 更新新密码
            String updateSql = "UPDATE users SET userpassword = MD5(?) WHERE username = ?";
            pstmt = conn.prepareStatement(updateSql);
            pstmt.setString(1, newPassword);
            pstmt.setString(2, username);
            int rows = pstmt.executeUpdate();
            success = rows > 0;
            if (!success) errorMsg = "更新失败，请重试";

        } catch (Exception e) {
            e.printStackTrace();
            errorMsg = "服务器异常：" + e.getMessage();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }

        if (success) {
            response.sendRedirect("resident_profile.jsp?pwd_success=1");
        } else {
            response.sendRedirect("resident_profile.jsp?pwd_success=0&error_msg=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        }
    }
}