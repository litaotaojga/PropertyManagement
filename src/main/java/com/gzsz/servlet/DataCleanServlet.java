package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/admin/data_clean")
public class DataCleanServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try (Connection conn = DBUtil.getConnection()) {
            Map<String, Integer> stats = new HashMap<>();

            // 1. 操作日志（3个月前）
            String sqlLog = "SELECT COUNT(*) FROM operation_log WHERE create_time < DATE_SUB(NOW(), INTERVAL 3 MONTH)";
            try (PreparedStatement stmt = conn.prepareStatement(sqlLog);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) stats.put("oldLogs", rs.getInt(1));
            }

            // 2. 过期公告
            String sqlNotice = "SELECT COUNT(*) FROM notices WHERE expire_date IS NOT NULL AND expire_date < CURDATE()";
            try (PreparedStatement stmt = conn.prepareStatement(sqlNotice);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) stats.put("expiredNotices", rs.getInt(1));
            }

            // 3. 历史缴费记录（1年前）
            String sqlPayment = "SELECT COUNT(*) FROM payments WHERE status='paid' AND payment_date < DATE_SUB(NOW(), INTERVAL 1 YEAR)";
            try (PreparedStatement stmt = conn.prepareStatement(sqlPayment);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) stats.put("oldPayments", rs.getInt(1));
            }

            // 4. 历史报修记录（1年前）
            String sqlRepair = "SELECT COUNT(*) FROM repairs WHERE status='completed' AND completion_date < DATE_SUB(NOW(), INTERVAL 1 YEAR)";
            try (PreparedStatement stmt = conn.prepareStatement(sqlRepair);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) stats.put("oldRepairs", rs.getInt(1));
            }

            // 5. 历史投诉建议（1年前）
            String sqlComplaint = "SELECT COUNT(*) FROM complaints WHERE status='completed' AND response_time < DATE_SUB(NOW(), INTERVAL 1 YEAR)";
            try (PreparedStatement stmt = conn.prepareStatement(sqlComplaint);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) stats.put("oldComplaints", rs.getInt(1));
            }

            // 手工拼接 JSON
            StringBuilder json = new StringBuilder("{");
            json.append("\"oldLogs\":").append(stats.getOrDefault("oldLogs", 0)).append(",");
            json.append("\"expiredNotices\":").append(stats.getOrDefault("expiredNotices", 0)).append(",");
            json.append("\"oldPayments\":").append(stats.getOrDefault("oldPayments", 0)).append(",");
            json.append("\"oldRepairs\":").append(stats.getOrDefault("oldRepairs", 0)).append(",");
            json.append("\"oldComplaints\":").append(stats.getOrDefault("oldComplaints", 0));
            json.append("}");
            out.write(json.toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.write("{\"error\":\"" + escapeJson(e.getMessage()) + "\"}");
        } finally {
            out.close();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String type = request.getParameter("type");
        if (type == null) {
            out.write("{\"success\":false, \"message\":\"请指定清理类型\"}");
            return;
        }

        // 获取当前登录用户信息（管理员）
        HttpSession session = request.getSession(false);
        Integer userId = null;
        String username = null;
        if (session != null) {
            userId = (Integer) session.getAttribute("id");      // 登录时需存入 id
            username = (String) session.getAttribute("username");
        }
        if (userId == null) {
            out.write("{\"success\":false, \"message\":\"未登录或会话过期\"}");
            return;
        }

        int affectedRows = 0;
        String operationDesc = "";
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                switch (type) {
                    case "oldLogs":
                        affectedRows = cleanOldLogs(conn);
                        operationDesc = "清理操作日志（3个月前），共删除 " + affectedRows + " 条记录";
                        break;
                    case "expiredNotices":
                        affectedRows = cleanExpiredNotices(conn);
                        operationDesc = "清理过期公告，共删除 " + affectedRows + " 条记录";
                        break;
                    case "oldPayments":
                        affectedRows = cleanOldPayments(conn);
                        operationDesc = "清理历史缴费记录（1年前），共删除 " + affectedRows + " 条记录";
                        break;
                    case "oldRepairs":
                        affectedRows = cleanOldRepairs(conn);
                        operationDesc = "清理历史报修记录（1年前），共删除 " + affectedRows + " 条记录";
                        break;
                    case "oldComplaints":
                        affectedRows = cleanOldComplaints(conn);
                        operationDesc = "清理历史投诉建议（1年前），共删除 " + affectedRows + " 条记录";
                        break;
                    default:
                        out.write("{\"success\":false, \"message\":\"无效的清理类型\"}");
                        return;
                }
                // 记录操作日志
                logOperation(conn, userId, username, type, operationDesc, request.getRemoteAddr());
                conn.commit();
                out.write("{\"success\":true, \"affectedRows\":" + affectedRows + "}");
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.write("{\"success\":false, \"message\":\"" + escapeJson(e.getMessage()) + "\"}");
        } finally {
            out.close();
        }
    }

    // 记录操作日志（在同一个事务中）
    private void logOperation(Connection conn, int userId, String username, String operationType,
                              String operationDesc, String ip) {
        String sql = "INSERT INTO operation_log (user_id, username, operation_type, operation_desc, ip_address) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setString(2, username);
            stmt.setString(3, operationType);
            stmt.setString(4, operationDesc);
            stmt.setString(5, ip);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace(); // 日志记录失败不影响主业务，但打印异常便于排查
        }
    }

    private int cleanOldLogs(Connection conn) throws SQLException {
        String sql = "DELETE FROM operation_log WHERE create_time < DATE_SUB(NOW(), INTERVAL 3 MONTH)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            return stmt.executeUpdate();
        }
    }

    private int cleanExpiredNotices(Connection conn) throws SQLException {
        String sql = "DELETE FROM notices WHERE expire_date IS NOT NULL AND expire_date < CURDATE()";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            return stmt.executeUpdate();
        }
    }

    private int cleanOldPayments(Connection conn) throws SQLException {
        String sql = "DELETE FROM payments WHERE status='paid' AND payment_date < DATE_SUB(NOW(), INTERVAL 1 YEAR)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            return stmt.executeUpdate();
        }
    }

    private int cleanOldRepairs(Connection conn) throws SQLException {
        String sql = "DELETE FROM repairs WHERE status='completed' AND completion_date < DATE_SUB(NOW(), INTERVAL 1 YEAR)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            return stmt.executeUpdate();
        }
    }

    private int cleanOldComplaints(Connection conn) throws SQLException {
        String sql = "DELETE FROM complaints WHERE status='completed' AND response_time < DATE_SUB(NOW(), INTERVAL 1 YEAR)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            return stmt.executeUpdate();
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}