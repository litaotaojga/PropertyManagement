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
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Map;

@WebServlet("/manager/export_report")
public class ManagerReportExportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取 type 参数
        String type = request.getParameter("type");
        System.out.println("===== 收到导出请求，type=" + type + " =====");

        if (type == null) {
            System.out.println("错误：缺少 type 参数");
            response.sendError(400, "缺少报表类型参数 type");
            return;
        }

        // 获取当前登录用户信息
        HttpSession session = request.getSession(false);
        if (session == null) {
            System.out.println("错误：session 为 null，未登录");
            response.sendError(401, "未登录或会话过期");
            return;
        }

        Integer userId = (Integer) session.getAttribute("id");
        String username = (String) session.getAttribute("username");
        System.out.println("Session 信息：id=" + userId + ", username=" + username);

        // 如果 session 中有 username 但无 id，尝试通过 DBUtil 获取
        if (userId == null && username != null) {
            System.out.println("session 中没有 id，尝试通过 username 获取用户信息");
            Map<String, Object> userInfo = DBUtil.getUserInfo(username);
            if (userInfo != null) {
                userId = (Integer) userInfo.get("id");
                session.setAttribute("id", userId);
                System.out.println("成功获取用户 id=" + userId);
            } else {
                System.out.println("无法根据 username 获取用户信息");
            }
        }

        if (userId == null) {
            System.out.println("错误：用户 id 为空，未登录");
            response.sendError(401, "未登录或会话过期");
            return;
        }

        // 获取管理员管辖的小区ID列表
        List<Integer> communityIds = DBUtil.getAdminCommunities(userId);
        System.out.println("管辖小区ID列表：" + communityIds);
        if (communityIds == null || communityIds.isEmpty()) {
            System.out.println("错误：当前管理员没有管辖任何小区");
            response.sendError(403, "您没有管辖任何小区，无法导出数据");
            return;
        }

        // 设置 CSV 响应头
        response.setContentType("text/csv;charset=UTF-8");
        String fileName = type + "_报表_" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()) + ".csv";
        try {
            response.setHeader("Content-Disposition", "attachment; filename=" + URLEncoder.encode(fileName, "UTF-8"));
        } catch (Exception e) {
            e.printStackTrace();
        }
        PrintWriter out = response.getWriter();
        out.print("\uFEFF"); // UTF-8 BOM

        try (Connection conn = DBUtil.getConnection()) {
            System.out.println("开始导出报表类型：" + type);
            switch (type) {
                case "building":
                    exportBuilding(conn, communityIds, out);
                    break;
                case "room":
                    exportRoom(conn, communityIds, out);
                    break;
                case "parking":
                    exportParking(conn, communityIds, out);
                    break;
                case "water_bill":
                    exportWaterBill(conn, communityIds, out);
                    break;
                case "electricity_bill":
                    exportElectricityBill(conn, communityIds, out);
                    break;
                case "maintenance_bill":
                    exportMaintenanceBill(conn, communityIds, out);
                    break;
                case "complaint":
                    exportComplaint(conn, communityIds, out);
                    break;
                case "notice":
                    exportNotice(conn, communityIds, out);
                    break;
                default:
                    System.out.println("不支持的报表类型：" + type);
                    out.print("不支持的报表类型");
                    response.setStatus(400);
            }
            System.out.println("导出完成，报表类型：" + type);
        } catch (Exception e) {
            e.printStackTrace();
            out.print("导出失败：" + e.getMessage());
        } finally {
            out.close();
        }
    }

    // 以下是各个导出方法（与之前相同，但添加了注释）
    // 楼栋报表
    private void exportBuilding(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        // 构建SQL
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, b.building_no, b.building_name, b.total_floors, b.total_units, b.total_rooms, " +
                        "CASE b.status WHEN 1 THEN '启用' ELSE '停用' END as status, b.create_time " +
                        "FROM building b JOIN community c ON b.community_id = c.id WHERE b.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, b.building_no");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,楼栋编号,楼栋名称,总层数,总单元数,总房间数,状态,创建时间");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(csvEscape(rs.getString("building_no")) + ",");
                out.print(csvEscape(rs.getString("building_name")) + ",");
                out.print(rs.getInt("total_floors") + ",");
                out.print(rs.getInt("total_units") + ",");
                out.print(rs.getInt("total_rooms") + ",");
                out.print(csvEscape(rs.getString("status")) + ",");
                out.println(sdf.format(rs.getTimestamp("create_time")));
            }
        }
    }

    // 房间报表
    private void exportRoom(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, h.building_no, h.unit_no, h.room_no, h.address, h.area, h.house_type, " +
                        "h.direction, CASE h.status WHEN 'vacant' THEN '空置' WHEN 'occupied' THEN '已入住' WHEN 'rented' THEN '出租' ELSE '出售中' END as status, " +
                        "o.name as owner_name, h.create_time " +
                        "FROM houses h " +
                        "JOIN community c ON h.community_id = c.id " +
                        "LEFT JOIN owner o ON h.owner_id = o.id " +
                        "WHERE h.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, h.building_no, h.unit_no, h.room_no");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,楼栋号,单元号,房间号,地址,面积(㎡),户型,朝向,状态,业主姓名,创建时间");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(csvEscape(rs.getString("building_no")) + ",");
                out.print(csvEscape(rs.getString("unit_no")) + ",");
                out.print(csvEscape(rs.getString("room_no")) + ",");
                out.print(csvEscape(rs.getString("address")) + ",");
                out.print(rs.getDouble("area") + ",");
                out.print(csvEscape(rs.getString("house_type")) + ",");
                out.print(csvEscape(rs.getString("direction")) + ",");
                out.print(csvEscape(rs.getString("status")) + ",");
                out.print(csvEscape(rs.getString("owner_name")) + ",");
                out.println(sdf.format(rs.getTimestamp("create_time")));
            }
        }
    }

    // 车位报表
    private void exportParking(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        // 车位表没有小区字段，因此导出所有车位
        String sql = "SELECT parking_area, space_number, " +
                "CASE status WHEN 0 THEN '占用' WHEN 1 THEN '空闲' WHEN 2 THEN '维修' ELSE '未知' END as status, remarks " +
                "FROM parking_space ORDER BY parking_area, space_number";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            out.println("停车区域,车位编号,状态,备注");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("parking_area")) + ",");
                out.print(csvEscape(rs.getString("space_number")) + ",");
                out.print(csvEscape(rs.getString("status")) + ",");
                out.println(csvEscape(rs.getString("remarks")));
            }
        }
    }

    // 水费报表
    private void exportWaterBill(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, h.address, wb.bill_month, wb.water_usage, wb.water_fee, " +
                        "CASE wb.status WHEN 'paid' THEN '已缴' ELSE '未缴' END as status " +
                        "FROM water_bill wb " +
                        "JOIN houses h ON wb.house_id = h.id " +
                        "JOIN community c ON h.community_id = c.id " +
                        "WHERE h.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, wb.bill_month DESC");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,房屋地址,账单月份,用水量(吨),水费(元),状态");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(csvEscape(rs.getString("address")) + ",");
                out.print(rs.getString("bill_month") + ",");
                out.print(rs.getDouble("water_usage") + ",");
                out.print(rs.getDouble("water_fee") + ",");
                out.println(csvEscape(rs.getString("status")));
            }
        }
    }

    // 电费报表
    private void exportElectricityBill(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, h.address, eb.bill_month, eb.electricity_usage, eb.electricity_fee, " +
                        "CASE eb.status WHEN 'paid' THEN '已缴' ELSE '未缴' END as status " +
                        "FROM electricity_bill eb " +
                        "JOIN houses h ON eb.house_id = h.id " +
                        "JOIN community c ON h.community_id = c.id " +
                        "WHERE h.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, eb.bill_month DESC");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,房屋地址,账单月份,用电量(度),电费(元),状态");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(csvEscape(rs.getString("address")) + ",");
                out.print(rs.getString("bill_month") + ",");
                out.print(rs.getDouble("electricity_usage") + ",");
                out.print(rs.getDouble("electricity_fee") + ",");
                out.println(csvEscape(rs.getString("status")));
            }
        }
    }

    // 维修费报表
    private void exportMaintenanceBill(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, h.address, r.repair_no, r.title, mb.amount, mb.bill_month, " +
                        "CASE mb.status WHEN 'paid' THEN '已缴' ELSE '未缴' END as status " +
                        "FROM maintenance_bill mb " +
                        "JOIN repairs r ON mb.repair_id = r.id " +
                        "JOIN houses h ON r.house_id = h.id " +
                        "JOIN community c ON h.community_id = c.id " +
                        "WHERE h.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, mb.bill_month DESC");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,房屋地址,报修单号,报修标题,维修费用(元),账单月份,状态");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(csvEscape(rs.getString("address")) + ",");
                out.print(rs.getString("repair_no") + ",");
                out.print(csvEscape(rs.getString("title")) + ",");
                out.print(rs.getDouble("amount") + ",");
                out.print(rs.getString("bill_month") + ",");
                out.println(csvEscape(rs.getString("status")));
            }
        }
    }

    // 投诉建议报表
    private void exportComplaint(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, comp.complaint_no, comp.type, comp.title, comp.content, comp.status, " +
                        "u.username as submit_user, comp.create_time, comp.response, comp.response_time " +
                        "FROM complaints comp " +
                        "JOIN community c ON comp.community_id = c.id " +
                        "LEFT JOIN users u ON comp.submit_by = u.id " +
                        "WHERE comp.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, comp.create_time DESC");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,投诉单号,类型,标题,内容,状态,提交人,提交时间,回复内容,回复时间");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(rs.getString("complaint_no") + ",");
                out.print(csvEscape(rs.getString("type")) + ",");
                out.print(csvEscape(rs.getString("title")) + ",");
                out.print(csvEscape(rs.getString("content")) + ",");
                out.print(csvEscape(rs.getString("status")) + ",");
                out.print(csvEscape(rs.getString("submit_user")) + ",");
                out.print(sdf.format(rs.getTimestamp("create_time")) + ",");
                out.print(csvEscape(rs.getString("response")) + ",");
                out.println(rs.getTimestamp("response_time") != null ? sdf.format(rs.getTimestamp("response_time")) : "");
            }
        }
    }

    // 公告报表
    private void exportNotice(Connection conn, List<Integer> communityIds, PrintWriter out) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT c.community_name, n.title, n.notice_type, n.content, n.publish_time, n.expire_date, " +
                        "n.status, u.username as publisher " +
                        "FROM notices n " +
                        "JOIN community c ON n.community_id = c.id " +
                        "LEFT JOIN users u ON n.publish_by = u.id " +
                        "WHERE n.community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sql.append(",");
            sql.append("?");
        }
        sql.append(") ORDER BY c.community_name, n.publish_time DESC");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < communityIds.size(); i++) {
                stmt.setInt(i + 1, communityIds.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            out.println("小区名称,标题,类型,内容,发布时间,过期时间,状态,发布人");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            while (rs.next()) {
                out.print(csvEscape(rs.getString("community_name")) + ",");
                out.print(csvEscape(rs.getString("title")) + ",");
                out.print(csvEscape(rs.getString("notice_type")) + ",");
                out.print(csvEscape(rs.getString("content")) + ",");
                out.print(sdf.format(rs.getTimestamp("publish_time")) + ",");
                out.print(rs.getDate("expire_date") != null ? sdf.format(rs.getDate("expire_date")) : "永久" + ",");
                out.print(csvEscape(rs.getString("status")) + ",");
                out.println(csvEscape(rs.getString("publisher")));
            }
        }
    }

    // CSV 转义
    private String csvEscape(String str) {
        if (str == null) return "";
        if (str.contains(",") || str.contains("\"") || str.contains("\n") || str.contains("\r")) {
            str = str.replace("\"", "\"\"");
            return "\"" + str + "\"";
        }
        return str;
    }
}