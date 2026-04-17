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
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/admin/stat_overview")
public class StatOverviewServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try (Connection conn = DBUtil.getConnection()) {
            Map<String, Object> stats = new HashMap<>();

            // 1. 用户统计
            stats.put("userTotal", getUserTotal(conn));
            stats.put("userByRole", getUserByRole(conn));
            stats.put("userActiveInactive", getUserActiveInactive(conn));
            stats.put("userRecent7Days", getUserRecent7Days(conn));

            // 2. 小区统计
            stats.put("communityTotal", getCommunityTotal(conn));
            stats.put("buildingTotal", getBuildingTotal(conn));
            stats.put("roomTotal", getRoomTotal(conn));
            stats.put("totalArea", getTotalArea(conn));

            // 3. 缴费统计
            stats.put("totalFeePaid", getTotalFeePaid(conn));
            stats.put("feeByMonth", getFeeByMonth(conn));
            stats.put("feeByType", getFeeByType(conn));

            // 4. 报修统计
            stats.put("repairTotal", getRepairTotal(conn));
            stats.put("repairStatus", getRepairStatus(conn));
            stats.put("avgRating", getAvgRating(conn));

            // 5. 投诉建议统计
            stats.put("complaintTotal", getComplaintTotal(conn));
            stats.put("complaintStatus", getComplaintStatus(conn));

            // 6. 其他统计
            stats.put("noticeTotal", getNoticeTotal(conn));
            stats.put("facilityTotal", getFacilityTotal(conn));

            // 构造 JSON
            String json = buildJson(stats);
            out.write(json);

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(500);
            out.write("{\"error\":\"" + escapeJson(e.getMessage()) + "\"}");
        } finally {
            out.close();
        }
    }

    // 用户总数
    private int getUserTotal(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE status = 1";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 按角色统计用户数
    private Map<String, Integer> getUserByRole(Connection conn) throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        String sql = "SELECT role, COUNT(*) FROM users WHERE status = 1 GROUP BY role";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                int role = rs.getInt(1);
                int count = rs.getInt(2);
                String roleName = role == 1 ? "系统管理员" : (role == 0 ? "物业管理员" : "普通用户");
                map.put(roleName, count);
            }
        }
        return map;
    }

    // 活跃/禁用用户统计
    private Map<String, Integer> getUserActiveInactive(Connection conn) throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        String sql = "SELECT status, COUNT(*) FROM users GROUP BY status";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                int status = rs.getInt(1);
                int count = rs.getInt(2);
                String statusName = status == 1 ? "正常" : "禁用";
                map.put(statusName, count);
            }
        }
        return map;
    }

    // 近7天新增用户
    private int getUserRecent7Days(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE create_time >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 小区总数
    private int getCommunityTotal(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM community WHERE status = 1";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 楼栋总数
    private int getBuildingTotal(Connection conn) throws SQLException {
        String sql = "SELECT SUM(total_buildings) FROM community WHERE status = 1";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 房间总数
    private int getRoomTotal(Connection conn) throws SQLException {
        String sql = "SELECT SUM(total_rooms) FROM community WHERE status = 1";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 总面积
    private double getTotalArea(Connection conn) throws SQLException {
        String sql = "SELECT SUM(total_area) FROM community WHERE status = 1";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    // 已缴费用总额（实际支付金额）
    private double getTotalFeePaid(Connection conn) throws SQLException {
        String sql = "SELECT SUM(actual_amount) FROM payments WHERE status = 'paid'";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    // 近6个月缴费趋势（按月统计实际缴费金额）
    private List<Map<String, Object>> getFeeByMonth(Connection conn) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT DATE_FORMAT(payment_date, '%Y-%m') as month, SUM(actual_amount) as total " +
                "FROM payments WHERE status = 'paid' AND payment_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
                "GROUP BY month ORDER BY month ASC";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                item.put("month", rs.getString("month"));
                item.put("total", rs.getDouble("total"));
                list.add(item);
            }
        }
        return list;
    }

    // 按费用类型统计金额
    private List<Map<String, Object>> getFeeByType(Connection conn) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT payment_type, SUM(actual_amount) as total FROM payments WHERE status = 'paid' GROUP BY payment_type";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                String type = rs.getString("payment_type");
                String typeName = "property".equals(type) ? "物业费" : ("water".equals(type) ? "水费" : ("electricity".equals(type) ? "电费" : "其他"));
                item.put("type", typeName);
                item.put("total", rs.getDouble("total"));
                list.add(item);
            }
        }
        return list;
    }

    // 报修总数
    private int getRepairTotal(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM repairs";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 报修状态统计
    private Map<String, Integer> getRepairStatus(Connection conn) throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        String sql = "SELECT status, COUNT(*) FROM repairs GROUP BY status";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                String status = rs.getString(1);
                int count = rs.getInt(2);
                map.put(status, count);
            }
        }
        return map;
    }

    // 平均评分（只统计有评分的）
    private double getAvgRating(Connection conn) throws SQLException {
        String sql = "SELECT AVG(rating) FROM repairs WHERE rating IS NOT NULL";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0;
        }
    }

    // 投诉建议总数
    private int getComplaintTotal(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM complaints";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 投诉建议状态统计
    private Map<String, Integer> getComplaintStatus(Connection conn) throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        String sql = "SELECT status, COUNT(*) FROM complaints GROUP BY status";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                String status = rs.getString(1);
                int count = rs.getInt(2);
                map.put(status, count);
            }
        }
        return map;
    }

    // 公告总数（未过期的）
    private int getNoticeTotal(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM notices WHERE status = 'published' AND (expire_date IS NULL OR expire_date >= CURDATE())";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    // 设施设备总数（正常+维护中）
    private int getFacilityTotal(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM facilities WHERE status IN (1,2)";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private String buildJson(Map<String, Object> stats) {
        StringBuilder sb = new StringBuilder("{");

        // 用户统计
        sb.append("\"userTotal\":").append(stats.get("userTotal")).append(",");
        sb.append("\"userByRole\":").append(mapToJson((Map<String, Integer>) stats.get("userByRole"))).append(",");
        sb.append("\"userActiveInactive\":").append(mapToJson((Map<String, Integer>) stats.get("userActiveInactive"))).append(",");
        sb.append("\"userRecent7Days\":").append(stats.get("userRecent7Days")).append(",");

        // 小区统计
        sb.append("\"communityTotal\":").append(stats.get("communityTotal")).append(",");
        sb.append("\"buildingTotal\":").append(stats.get("buildingTotal")).append(",");
        sb.append("\"roomTotal\":").append(stats.get("roomTotal")).append(",");
        sb.append("\"totalArea\":").append(stats.get("totalArea")).append(",");

        // 缴费统计
        sb.append("\"totalFeePaid\":").append(stats.get("totalFeePaid")).append(",");
        sb.append("\"feeByMonth\":").append(listToJson((List<Map<String, Object>>) stats.get("feeByMonth"))).append(",");
        sb.append("\"feeByType\":").append(listToJson((List<Map<String, Object>>) stats.get("feeByType"))).append(",");

        // 报修统计
        sb.append("\"repairTotal\":").append(stats.get("repairTotal")).append(",");
        sb.append("\"repairStatus\":").append(mapToJson((Map<String, Integer>) stats.get("repairStatus"))).append(",");
        sb.append("\"avgRating\":").append(stats.get("avgRating")).append(",");

        // 投诉建议统计
        sb.append("\"complaintTotal\":").append(stats.get("complaintTotal")).append(",");
        sb.append("\"complaintStatus\":").append(mapToJson((Map<String, Integer>) stats.get("complaintStatus"))).append(",");

        // 其他
        sb.append("\"noticeTotal\":").append(stats.get("noticeTotal")).append(",");
        sb.append("\"facilityTotal\":").append(stats.get("facilityTotal"));

        sb.append("}");
        return sb.toString();
    }

    private String mapToJson(Map<String, Integer> map) {
        if (map == null || map.isEmpty()) return "{}";
        StringBuilder sb = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<String, Integer> entry : map.entrySet()) {
            if (!first) sb.append(",");
            first = false;
            sb.append("\"").append(escapeJson(entry.getKey())).append("\":").append(entry.getValue());
        }
        sb.append("}");
        return sb.toString();
    }

    private String listToJson(List<Map<String, Object>> list) {
        if (list == null || list.isEmpty()) return "[]";
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(",");
            Map<String, Object> item = list.get(i);
            sb.append("{");
            boolean first = true;
            for (Map.Entry<String, Object> entry : item.entrySet()) {
                if (!first) sb.append(",");
                first = false;
                sb.append("\"").append(escapeJson(entry.getKey())).append("\":");
                Object val = entry.getValue();
                if (val instanceof Number) sb.append(val);
                else sb.append("\"").append(escapeJson(val.toString())).append("\"");
            }
            sb.append("}");
        }
        sb.append("]");
        return sb.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}