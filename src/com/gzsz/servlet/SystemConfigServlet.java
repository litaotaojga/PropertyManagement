package com.gzsz.servlet;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.sql.DataSource;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/admin/system_config")
public class SystemConfigServlet extends HttpServlet {

    // 获取数据库连接，与监控 Servlet 逻辑一致
    private Connection getConnection() throws Exception {
        Connection conn = null;
        // 尝试 JNDI 数据源
        try {
            Context initCtx = new InitialContext();
            Context envCtx = (Context) initCtx.lookup("java:comp/env");
            DataSource ds = (DataSource) envCtx.lookup("jdbc/rationality"); // 请根据实际 JNDI 名称修改
            conn = ds.getConnection();
        } catch (Exception e) {
            // JNDI 失败，使用直连（请根据实际修改）
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = "jdbc:mysql://localhost:3306/rationality?useSSL=false&serverTimezone=Asia/Shanghai&characterEncoding=UTF-8";
            conn = DriverManager.getConnection(url, "root", "123456");
        }
        return conn;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try (Connection conn = getConnection()) {
            String sql = "SELECT id, config_key, config_value, config_name, config_type, description, sort_order FROM system_config ORDER BY sort_order";
            try (PreparedStatement stmt = conn.prepareStatement(sql);
                 ResultSet rs = stmt.executeQuery()) {

                StringBuilder json = new StringBuilder("[");
                boolean first = true;
                while (rs.next()) {
                    if (!first) json.append(",");
                    first = false;

                    json.append("{");
                    json.append("\"id\":").append(rs.getInt("id")).append(",");
                    json.append("\"config_key\":\"").append(escapeJson(rs.getString("config_key"))).append("\",");
                    json.append("\"config_value\":\"").append(escapeJson(rs.getString("config_value"))).append("\",");
                    json.append("\"config_name\":\"").append(escapeJson(rs.getString("config_name"))).append("\",");
                    json.append("\"config_type\":\"").append(escapeJson(rs.getString("config_type"))).append("\",");
                    json.append("\"description\":\"").append(escapeJson(rs.getString("description"))).append("\",");
                    json.append("\"sort_order\":").append(rs.getInt("sort_order"));
                    json.append("}");
                }
                json.append("]");
                out.write(json.toString());
            }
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

        // 读取请求体
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        String body = sb.toString();

        // 简单解析 JSON（避免依赖 Gson）
        int id = -1;
        String value = null;
        try {
            // 提取 id
            int idStart = body.indexOf("\"id\":") + 5;
            int idEnd = body.indexOf(",", idStart);
            if (idEnd == -1) idEnd = body.indexOf("}", idStart);
            id = Integer.parseInt(body.substring(idStart, idEnd).trim());

            // 提取 value
            int valueStart = body.indexOf("\"value\":") + 8;
            int valueEnd = body.indexOf("\"", valueStart + 1);
            if (valueEnd == -1) valueEnd = body.length();
            value = body.substring(valueStart, valueEnd).trim();
            // 去除可能的引号
            if (value.startsWith("\"") && value.endsWith("\"")) {
                value = value.substring(1, value.length() - 1);
            }
        } catch (Exception e) {
            out.write("{\"success\":false,\"message\":\"参数解析失败\"}");
            return;
        }

        try (Connection conn = getConnection()) {
            String sql = "UPDATE system_config SET config_value = ? WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, value);
                stmt.setInt(2, id);
                int rows = stmt.executeUpdate();
                if (rows > 0) {
                    out.write("{\"success\":true}");
                } else {
                    out.write("{\"success\":false,\"message\":\"参数不存在\"}");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.write("{\"error\":\"" + escapeJson(e.getMessage()) + "\"}");
        } finally {
            out.close();
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}