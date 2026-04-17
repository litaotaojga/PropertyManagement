<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="com.gzsz.entity.Notice" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ include file="public_resident_header.jsp" %>

<%
    // 获取当前登录用户的小区ID（从session获取，若不存在则重定向）
    Integer communityId = (Integer) session.getAttribute("communityId");
    if (communityId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取公告ID参数
    String idParam = request.getParameter("id");
    if (idParam == null || idParam.trim().isEmpty()) {
        response.sendRedirect("resident_notice_list.jsp");
        return;
    }

    int noticeId = 0;
    try {
        noticeId = Integer.parseInt(idParam);
    } catch (NumberFormatException e) {
        response.sendRedirect("resident_notice_list.jsp");
        return;
    }

    Notice notice = null;
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = DBUtil.getConnection();
        // 查询公告，同时验证该公告属于当前小区且已发布（未过期或过期日期为空）
        String sql = "SELECT * FROM notices WHERE id = ? AND community_id = ? AND status = 'published' " +
                "AND (expire_date IS NULL OR expire_date >= CURDATE())";
        ps = conn.prepareStatement(sql);
        ps.setInt(1, noticeId);
        ps.setInt(2, communityId);
        rs = ps.executeQuery();

        if (rs.next()) {
            notice = new Notice();
            notice.setId(rs.getInt("id"));
            notice.setTitle(rs.getString("title"));
            notice.setContent(rs.getString("content"));
            notice.setNoticeType(rs.getString("notice_type"));
            notice.setPublishBy(rs.getInt("publish_by"));
            notice.setPublishTime(rs.getTimestamp("publish_time"));
            notice.setExpireDate(rs.getDate("expire_date"));
            notice.setStatus(rs.getString("status"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, ps, conn);
    }

    if (notice == null) {
        // 公告不存在或无权限查看，跳转回列表页
        response.sendRedirect("resident_notice_list.jsp");
        return;
    }

    request.setAttribute("notice", notice);
%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>公告详情</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="resident_notice_list.jsp" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <h3 class="card-title">${notice.title}</h3>
            <p class="text-muted">
                类型：
                <c:choose>
                    <c:when test="${notice.noticeType == 'general'}">一般</c:when>
                    <c:when test="${notice.noticeType == 'important'}">重要</c:when>
                    <c:when test="${notice.noticeType == 'emergency'}">紧急</c:when>
                    <c:otherwise>${notice.noticeType}</c:otherwise>
                </c:choose>
                &nbsp;&nbsp;|&nbsp;&nbsp;
                发布时间：<fmt:formatDate value="${notice.publishTime}" pattern="yyyy-MM-dd HH:mm" />
                <c:if test="${not empty notice.expireDate}">
                    &nbsp;&nbsp;|&nbsp;&nbsp;
                    有效至：<fmt:formatDate value="${notice.expireDate}" pattern="yyyy-MM-dd" />
                </c:if>
            </p>
            <hr>
            <div class="notice-content" style="font-size: 1.1rem; line-height: 1.8; white-space: pre-wrap;">
                ${notice.content}
            </div>
        </div>
    </div>
</div>

<%@ include file="public_resident_footer.jsp" %>