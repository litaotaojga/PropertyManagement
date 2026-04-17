<%@ page import="java.sql.*, com.gzsz.util.DBUtil" %>
<%@ page contentType="application/json; charset=UTF-8" %>
<%
    // 确保只输出JSON
    response.setContentType("application/json;charset=UTF-8");
    out.clear();

    // 检查权限
    Integer role = (Integer) session.getAttribute("role");
    if (role == null || role != 0) {
        out.print("{\"success\": false, \"message\": \"权限不足\"}");
        out.flush();
        return;
    }

    String idStr = request.getParameter("id");

    if (idStr == null || idStr.trim().isEmpty()) {
        out.print("{\"success\": false, \"message\": \"参数错误\"}");
        out.flush();
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        int ownerId = Integer.parseInt(idStr);

        // 使用DBUtil获取连接
        conn = DBUtil.getConnection();

        // 先检查业主是否存在
        String checkSql = "SELECT id, name FROM owner WHERE id = ? AND status = 1";
        pstmt = conn.prepareStatement(checkSql);
        pstmt.setInt(1, ownerId);
        rs = pstmt.executeQuery();

        if (!rs.next()) {
            out.print("{\"success\": false, \"message\": \"未找到该业主信息或业主已被删除\"}");
            out.flush();
            return;
        }

        String ownerName = rs.getString("name");

        // 关闭查询相关资源
        rs.close();
        pstmt.close();

        // 使用软删除（更新状态为0）
        String sql = "UPDATE owner SET status = 0, update_time = NOW() WHERE id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, ownerId);

        int rowsAffected = pstmt.executeUpdate();

        if (rowsAffected > 0) {
            out.print("{\"success\": true, \"message\": \"业主 '" + ownerName + "' 已成功删除\"}");
        } else {
            out.print("{\"success\": false, \"message\": \"删除失败，请重试\"}");
        }

    } catch (NumberFormatException e) {
        out.print("{\"success\": false, \"message\": \"参数格式错误，ID必须是数字\"}");
    } catch (SQLException e) {
        e.printStackTrace();
        // 避免错误信息包含特殊字符破坏JSON格式
        String errorMsg = e.getMessage();
        errorMsg = errorMsg != null ? errorMsg.replace("\"", "'").replace("\n", " ").replace("\r", " ") : "数据库错误";
        out.print("{\"success\": false, \"message\": \"数据库操作失败: " + errorMsg + "\"}");
    } catch (Exception e) {
        e.printStackTrace();
        String errorMsg = e.getMessage();
        errorMsg = errorMsg != null ? errorMsg.replace("\"", "'").replace("\n", " ").replace("\r", " ") : "未知错误";
        out.print("{\"success\": false, \"message\": \"系统错误: " + errorMsg + "\"}");
    } finally {
        // 使用DBUtil的close方法关闭资源
        DBUtil.close(rs, pstmt, conn);
        out.flush();
    }
%>