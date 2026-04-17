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
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/admin/report_export")
public class ReportExportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String type = request.getParameter("type");
        if (type == null || type.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "缺少报表类型参数");
            return;
        }

        // 设置响应头，提示下载文件
        String filename = type + "_report_" + new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date()) + ".csv";
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=" + filename);

        try (Connection conn = DBUtil.getConnection();
             PrintWriter writer = response.getWriter()) {

            switch (type) {
                case "user":
                    exportUserReport(conn, writer);
                    break;
                case "fee":
                    exportFeeReport(conn, writer);
                    break;
                case "notice":
                    exportNoticeReport(conn, writer);
                    break;
                case "repair":
                    exportRepairReport(conn, writer);
                    break;
                case "complaint":
                    exportComplaintReport(conn, writer);
                    break;
                default:
                    writer.write("不支持的报表类型");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "导出失败：" + e.getMessage());
        }
    }

    // 用户报表导出
    private void exportUserReport(Connection conn, PrintWriter writer) throws SQLException {
        String sql = "SELECT id, username, phone, role, status, create_time, last_login_time, login_count FROM users ORDER BY id";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            // 写入标题行
            writer.println("ID,账号,手机号,角色,状态,注册时间,最后登录时间,登录次数");
            while (rs.next()) {
                int role = rs.getInt("role");
                String roleName = role == 1 ? "系统管理员" : (role == 0 ? "物业管理员" : "普通用户");
                int status = rs.getInt("status");
                String statusName = status == 1 ? "正常" : "禁用";
                writer.printf("%d,%s,%s,%s,%s,%s,%s,%d%n",
                        rs.getInt("id"),
                        escapeCsv(rs.getString("username")),
                        escapeCsv(rs.getString("phone")),
                        roleName,
                        statusName,
                        rs.getTimestamp("create_time"),
                        rs.getTimestamp("last_login_time") != null ? rs.getTimestamp("last_login_time") : "",
                        rs.getInt("login_count")
                );
            }
        }
    }

    // 费用报表导出
    private void exportFeeReport(Connection conn, PrintWriter writer) throws SQLException {
        String sql = "SELECT p.id, p.payment_no, p.payment_type, p.amount, p.actual_amount, p.payment_date, " +
                "p.period_start, p.period_end, p.status, p.payment_method, h.address, u.username as payer_name " +
                "FROM payments p " +
                "LEFT JOIN houses h ON p.house_id = h.id " +
                "LEFT JOIN owner o ON h.owner_id = o.id " +
                "LEFT JOIN users u ON o.user_id = u.id " +
                "ORDER BY p.payment_date DESC";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            writer.println("缴费ID,缴费单号,费用类型,应缴金额,实缴金额,缴费日期,计费开始,计费结束,状态,支付方式,房屋地址,缴费人");
            while (rs.next()) {
                String type = rs.getString("payment_type");
                String typeName = "property".equals(type) ? "物业费" : ("water".equals(type) ? "水费" : ("electricity".equals(type) ? "电费" : type));
                writer.printf("%d,%s,%s,%.2f,%.2f,%s,%s,%s,%s,%s,%s,%s%n",
                        rs.getInt("id"),
                        escapeCsv(rs.getString("payment_no")),
                        typeName,
                        rs.getDouble("amount"),
                        rs.getDouble("actual_amount"),
                        rs.getDate("payment_date"),
                        rs.getDate("period_start"),
                        rs.getDate("period_end"),
                        rs.getString("status"),
                        escapeCsv(rs.getString("payment_method")),
                        escapeCsv(rs.getString("address")),
                        escapeCsv(rs.getString("payer_name"))
                );
            }
        }
    }

    // 公告报表导出
    private void exportNoticeReport(Connection conn, PrintWriter writer) throws SQLException {
        String sql = "SELECT n.id, n.title, n.content, n.notice_type, u.username as publisher, n.publish_time, n.expire_date, n.status, c.community_name " +
                "FROM notices n " +
                "LEFT JOIN users u ON n.publish_by = u.id " +
                "LEFT JOIN community c ON n.community_id = c.id " +
                "ORDER BY n.publish_time DESC";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            writer.println("公告ID,标题,内容,公告类型,发布人,发布时间,过期时间,状态,所属小区");
            while (rs.next()) {
                writer.printf("%d,%s,%s,%s,%s,%s,%s,%s,%s%n",
                        rs.getInt("id"),
                        escapeCsv(rs.getString("title")),
                        escapeCsv(rs.getString("content")),
                        rs.getString("notice_type"),
                        escapeCsv(rs.getString("publisher")),
                        rs.getTimestamp("publish_time"),
                        rs.getDate("expire_date"),
                        rs.getString("status"),
                        escapeCsv(rs.getString("community_name"))
                );
            }
        }
    }

    // 报修报表导出
    private void exportRepairReport(Connection conn, PrintWriter writer) throws SQLException {
        String sql = "SELECT r.id, r.repair_no, r.title, r.description, r.status, r.priority, " +
                "u.username as reporter, r.create_time, r.completion_date, r.cost, r.rating, r.feedback, h.address " +
                "FROM repairs r " +
                "LEFT JOIN users u ON r.report_by = u.id " +
                "LEFT JOIN houses h ON r.house_id = h.id " +
                "ORDER BY r.create_time DESC";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            writer.println("报修ID,报修单号,标题,问题描述,状态,优先级,报修人,报修时间,完成时间,维修费用,评分,反馈,房屋地址");
            while (rs.next()) {
                writer.printf("%d,%s,%s,%s,%s,%s,%s,%s,%s,%.2f,%d,%s,%s%n",
                        rs.getInt("id"),
                        escapeCsv(rs.getString("repair_no")),
                        escapeCsv(rs.getString("title")),
                        escapeCsv(rs.getString("description")),
                        rs.getString("status"),
                        rs.getString("priority"),
                        escapeCsv(rs.getString("reporter")),
                        rs.getTimestamp("create_time"),
                        rs.getDate("completion_date"),
                        rs.getDouble("cost"),
                        rs.getInt("rating"),
                        escapeCsv(rs.getString("feedback")),
                        escapeCsv(rs.getString("address"))
                );
            }
        }
    }

    // 投诉建议报表导出
    private void exportComplaintReport(Connection conn, PrintWriter writer) throws SQLException {
        String sql = "SELECT c.id, c.complaint_no, c.type, c.title, c.content, u.username as submitter, c.create_time, " +
                "c.status, c.priority, c.response, c.response_time, com.community_name " +
                "FROM complaints c " +
                "LEFT JOIN users u ON c.submit_by = u.id " +
                "LEFT JOIN community com ON c.community_id = com.id " +
                "ORDER BY c.create_time DESC";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            writer.println("投诉ID,投诉单号,类型,标题,内容,提交人,提交时间,状态,优先级,回复内容,回复时间,所属小区");
            while (rs.next()) {
                String type = rs.getString("type");
                String typeName = "complaint".equals(type) ? "投诉" : ("suggestion".equals(type) ? "建议" : type);
                writer.printf("%d,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s%n",
                        rs.getInt("id"),
                        escapeCsv(rs.getString("complaint_no")),
                        typeName,
                        escapeCsv(rs.getString("title")),
                        escapeCsv(rs.getString("content")),
                        escapeCsv(rs.getString("submitter")),
                        rs.getTimestamp("create_time"),
                        rs.getString("status"),
                        rs.getString("priority"),
                        escapeCsv(rs.getString("response")),
                        rs.getTimestamp("response_time"),
                        escapeCsv(rs.getString("community_name"))
                );
            }
        }
    }

    private String escapeCsv(String str) {
        if (str == null) return "";
        // 如果字段包含逗号、换行符或双引号，则整个字段用双引号包裹，并将内部双引号替换为两个双引号
        if (str.contains(",") || str.contains("\n") || str.contains("\"")) {
            str = str.replace("\"", "\"\"");
            return "\"" + str + "\"";
        }
        return str;
    }
}