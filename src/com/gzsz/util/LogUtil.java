package com.gzsz.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class LogUtil {

    /**
     * 记录操作日志
     * @param userId 操作人ID
     * @param username 操作人账号
     * @param operationType 操作类型
     * @param operationDesc 操作描述
     * @param ip IP地址
     */
    public static void log(int userId, String username, String operationType, String operationDesc, String ip) {
        String sql = "INSERT INTO operation_log (user_id, username, operation_type, operation_desc, ip_address) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setString(2, username);
            stmt.setString(3, operationType);
            stmt.setString(4, operationDesc);
            stmt.setString(5, ip);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace(); // 日志记录失败不影响主业务
        }
    }

    /**
     * 从请求中获取客户端IP
     */
    public static String getClientIp(javax.servlet.http.HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("WL-Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        return ip;
    }
}