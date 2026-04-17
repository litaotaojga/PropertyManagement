package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/operation_log")
public class OperationLogServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("export".equals(action)) {
            exportLogs(request, response);
        } else {
            queryLogs(request, response);
        }
    }

    // 分页查询日志（返回JSON）
    private void queryLogs(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        int page = 1;
        int limit = 20;
        try {
            page = Integer.parseInt(request.getParameter("page"));
            limit = Integer.parseInt(request.getParameter("limit"));
        } catch (NumberFormatException ignored) {}

        String username = request.getParameter("username");
        String operationType = request.getParameter("operationType");
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");

        int offset = (page - 1) * limit;

        try (Connection conn = DBUtil.getConnection()) {
            StringBuilder sql = new StringBuilder("SELECT * FROM operation_log WHERE 1=1");
            StringBuilder countSql = new StringBuilder("SELECT COUNT(*) FROM operation_log WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (username != null && !username.isEmpty()) {
                sql.append(" AND username LIKE ?");
                countSql.append(" AND username LIKE ?");
                params.add("%" + username + "%");
            }
            if (operationType != null && !operationType.isEmpty()) {
                sql.append(" AND operation_type = ?");
                countSql.append(" AND operation_type = ?");
                params.add(operationType);
            }
            if (startDate != null && !startDate.isEmpty()) {
                sql.append(" AND create_time >= ?");
                countSql.append(" AND create_time >= ?");
                params.add(startDate + " 00:00:00");
            }
            if (endDate != null && !endDate.isEmpty()) {
                sql.append(" AND create_time <= ?");
                countSql.append(" AND create_time <= ?");
                params.add(endDate + " 23:59:59");
            }

            // 查询总数
            long total = 0;
            try (PreparedStatement stmtCount = conn.prepareStatement(countSql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    stmtCount.setObject(i + 1, params.get(i));
                }
                try (ResultSet rs = stmtCount.executeQuery()) {
                    if (rs.next()) total = rs.getLong(1);
                }
            }

            // 查询数据
            sql.append(" ORDER BY create_time DESC LIMIT ? OFFSET ?");
            params.add(limit);
            params.add(offset);
            List<Map<String, Object>> list = new ArrayList<>();
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    stmt.setObject(i + 1, params.get(i));
                }
                try (ResultSet rs = stmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> map = new HashMap<>();
                        map.put("id", rs.getInt("id"));
                        map.put("user_id", rs.getInt("user_id"));
                        map.put("username", rs.getString("username"));
                        map.put("operation_type", rs.getString("operation_type"));
                        map.put("operation_desc", rs.getString("operation_desc"));
                        map.put("ip_address", rs.getString("ip_address"));
                        map.put("create_time", sdf.format(rs.getTimestamp("create_time")));
                        list.add(map);
                    }
                }
            }

            // 手动拼接 JSON
            StringBuilder json = new StringBuilder("{");
            json.append("\"total\":").append(total).append(",");
            json.append("\"rows\":[");
            for (int i = 0; i < list.size(); i++) {
                if (i > 0) json.append(",");
                Map<String, Object> row = list.get(i);
                json.append("{");
                json.append("\"id\":").append(row.get("id")).append(",");
                json.append("\"user_id\":").append(row.get("user_id")).append(",");
                json.append("\"username\":\"").append(escapeJson((String) row.get("username"))).append("\",");
                json.append("\"operation_type\":\"").append(escapeJson((String) row.get("operation_type"))).append("\",");
                json.append("\"operation_desc\":\"").append(escapeJson((String) row.get("operation_desc"))).append("\",");
                json.append("\"ip_address\":\"").append(escapeJson((String) row.get("ip_address"))).append("\",");
                json.append("\"create_time\":\"").append(escapeJson((String) row.get("create_time"))).append("\"");
                json.append("}");
            }
            json.append("]}");
            out.write(json.toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.write("{\"error\":\"" + escapeJson(e.getMessage()) + "\"}");
        } finally {
            out.close();
        }
    }

    // 导出日志为 CSV
    private void exportLogs(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment;filename=operation_log_" +
                new SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date()) + ".csv");

        PrintWriter out = response.getWriter();
        // 写入 CSV 头
        out.println("ID,操作人账号,操作类型,操作描述,IP地址,操作时间");

        String username = request.getParameter("username");
        String operationType = request.getParameter("operationType");
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");

        try (Connection conn = DBUtil.getConnection()) {
            StringBuilder sql = new StringBuilder("SELECT * FROM operation_log WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (username != null && !username.isEmpty()) {
                sql.append(" AND username LIKE ?");
                params.add("%" + username + "%");
            }
            if (operationType != null && !operationType.isEmpty()) {
                sql.append(" AND operation_type = ?");
                params.add(operationType);
            }
            if (startDate != null && !startDate.isEmpty()) {
                sql.append(" AND create_time >= ?");
                params.add(startDate + " 00:00:00");
            }
            if (endDate != null && !endDate.isEmpty()) {
                sql.append(" AND create_time <= ?");
                params.add(endDate + " 23:59:59");
            }
            sql.append(" ORDER BY create_time DESC");

            try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    stmt.setObject(i + 1, params.get(i));
                }
                try (ResultSet rs = stmt.executeQuery()) {
                    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                    while (rs.next()) {
                        out.printf("%d,%s,%s,%s,%s,%s%n",
                                rs.getInt("id"),
                                escapeCsv(rs.getString("username")),
                                escapeCsv(rs.getString("operation_type")),
                                escapeCsv(rs.getString("operation_desc")),
                                escapeCsv(rs.getString("ip_address")),
                                sdf.format(rs.getTimestamp("create_time"))
                        );
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            out.close();
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }

    private String escapeCsv(String s) {
        if (s == null) return "";
        // CSV 转义：包含逗号或双引号时用双引号包裹，内部双引号替换为两个双引号
        if (s.contains(",") || s.contains("\"")) {
            return "\"" + s.replace("\"", "\"\"") + "\"";
        }
        return s;
    }
}