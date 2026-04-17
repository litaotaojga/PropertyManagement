<%@ page import="java.sql.*, com.gzsz.util.DBUtil" %>
<%
    // 权限检查
    Integer role = (Integer) session.getAttribute("role");
    if (role == null || role != 0) {
        response.sendRedirect("access_denied.jsp");
        return;
    }

    String idStr = request.getParameter("id");
    String referer = request.getHeader("referer");

    if (idStr == null || idStr.trim().isEmpty()) {
        response.sendRedirect("manager_owner_list.jsp?error=参数错误");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        int ownerId = Integer.parseInt(idStr);
        conn = com.gzsz.util.DBUtil.getConnection();
        String sql = "UPDATE owner SET status = 0, update_time = NOW() WHERE id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, ownerId);

        int rowsAffected = pstmt.executeUpdate();

        if (rowsAffected > 0) {
            response.sendRedirect("manager_owner_list.jsp?success=删除成功");
        } else {
            response.sendRedirect("manager_owner_list.jsp?error=未找到该业主信息");
        }

    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("manager_owner_list.jsp?error=操作失败：" + e.getMessage());
    } finally {
        try {
            if (pstmt != null) pstmt.close();
            if (conn != null) com.gzsz.util.DBUtil.close(null, null, conn);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>