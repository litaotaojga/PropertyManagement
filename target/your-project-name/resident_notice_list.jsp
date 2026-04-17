<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="com.gzsz.entity.Notice" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ include file="public_resident_header.jsp" %>

<%
    // 获取当前登录用户的小区ID（假设登录时已存入session）
    Integer communityId = (Integer) session.getAttribute("communityId");
    if (communityId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 获取请求参数（筛选和分页）
    String noticeType = request.getParameter("noticeType");
    String keyword = request.getParameter("keyword");
    int pageNo = 1;
    try {
        pageNo = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException ignored) {}
    int pageSize = 10;
    int offset = (pageNo - 1) * pageSize;

    // 构建基础查询条件（共用）
    StringBuilder whereClause = new StringBuilder(
            " WHERE community_id = ? AND status = 'published' AND (expire_date IS NULL OR expire_date >= CURDATE())"
    );
    List<Object> params = new ArrayList<>();
    params.add(communityId);

    if (noticeType != null && !noticeType.trim().isEmpty()) {
        whereClause.append(" AND notice_type = ?");
        params.add(noticeType);
    }
    if (keyword != null && !keyword.trim().isEmpty()) {
        whereClause.append(" AND (title LIKE ? OR content LIKE ?)");
        String like = "%" + keyword.trim() + "%";
        params.add(like);
        params.add(like);
    }

    int totalRecords = 0;
    List<Notice> noticeList = new ArrayList<>();

    // 使用一个数据库连接完成所有操作
    try (Connection conn = DBUtil.getConnection()) {
        // 1. 查询总数
        String countSql = "SELECT COUNT(*) FROM notices" + whereClause;
        try (PreparedStatement ps = conn.prepareStatement(countSql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) totalRecords = rs.getInt(1);
            }
        }

        // 2. 查询当前页数据（按发布时间倒序）
        if (totalRecords > 0) {
            String dataSql = "SELECT * FROM notices" + whereClause + " ORDER BY publish_time DESC LIMIT ?, ?";
            try (PreparedStatement ps = conn.prepareStatement(dataSql)) {
                int idx = 1;
                for (Object param : params) {
                    ps.setObject(idx++, param);
                }
                ps.setInt(idx++, offset);
                ps.setInt(idx, pageSize);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Notice n = new Notice();
                        n.setId(rs.getInt("id"));
                        n.setTitle(rs.getString("title"));
                        n.setContent(rs.getString("content"));
                        n.setNoticeType(rs.getString("notice_type"));
                        n.setPublishBy(rs.getInt("publish_by"));
                        n.setPublishTime(rs.getTimestamp("publish_time"));
                        n.setExpireDate(rs.getDate("expire_date"));
                        n.setStatus(rs.getString("status"));
                        noticeList.add(n);
                    }
                }
            }
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 存入 request 属性
    request.setAttribute("noticeList", noticeList);
    request.setAttribute("currentPage", pageNo);
    request.setAttribute("totalPages", (int) Math.ceil((double) totalRecords / pageSize));
    request.setAttribute("noticeType", noticeType);
    request.setAttribute("keyword", keyword);
%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-6">
            <h4>小区公告</h4>
        </div>
    </div>

    <!-- 搜索筛选栏 -->
    <div class="card mb-3">
        <div class="card-body">
            <form id="searchForm" class="row g-3" method="get" action="${pageContext.request.contextPath}/resident_notice_list.jsp">
                <div class="col-md-3">
                    <label class="form-label">公告类型</label>
                    <select class="form-select" name="noticeType">
                        <option value="">全部</option>
                        <option value="general" ${param.noticeType == 'general' ? 'selected' : ''}>一般</option>
                        <option value="important" ${param.noticeType == 'important' ? 'selected' : ''}>重要</option>
                        <option value="emergency" ${param.noticeType == 'emergency' ? 'selected' : ''}>紧急</option>
                    </select>
                </div>
                <div class="col-md-5">
                    <label class="form-label">关键词</label>
                    <input type="text" class="form-control" name="keyword" placeholder="标题/内容" value="${param.keyword}">
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <button type="submit" class="btn btn-outline-secondary w-100">搜索</button>
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <a href="resident_notice_list.jsp" class="btn btn-outline-primary w-100">重置</a>
                </div>
            </form>
        </div>
    </div>

    <!-- 公告列表表格 -->
    <div class="card">
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead class="table-light">
                实例
                <th>标题</th>
                <th>类型</th>
                <th>发布时间</th>
                <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${noticeList}" var="n">
                    <tr>
                        <td>
                            <a href="resident_notice_detail.jsp?id=${n.id}" class="text-decoration-none fw-bold">
                                    ${n.title}
                            </a>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${n.noticeType == 'general'}">一般</c:when>
                                <c:when test="${n.noticeType == 'important'}">重要</c:when>
                                <c:when test="${n.noticeType == 'emergency'}">紧急</c:when>
                                <c:otherwise>${n.noticeType}</c:otherwise>
                            </c:choose>
                        </td>
                        <td><fmt:formatDate value="${n.publishTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <a href="resident_notice_detail.jsp?id=${n.id}" class="btn btn-sm btn-outline-primary" title="查看详情">
                                <i class="bx bx-show"></i> 查看
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty noticeList}">
                    <tr><td colspan="4" class="text-center">暂无公告</td></tr>
                </c:if>
                </tbody>
            </table>

            <!-- 分页组件 -->
            <c:if test="${totalPages > 1}">
                <nav>
                    <ul class="pagination justify-content-center">
                        <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                            <a class="page-link" href="${pageContext.request.contextPath}/resident_notice_list.jsp?page=${currentPage-1}&noticeType=${noticeType}&keyword=${keyword}">上一页</a>
                        </li>
                        <c:forEach begin="1" end="${totalPages}" var="i">
                            <li class="page-item ${i == currentPage ? 'active' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/resident_notice_list.jsp?page=${i}&noticeType=${noticeType}&keyword=${keyword}">${i}</a>
                            </li>
                        </c:forEach>
                        <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                            <a class="page-link" href="${pageContext.request.contextPath}/resident_notice_list.jsp?page=${currentPage+1}&noticeType=${noticeType}&keyword=${keyword}">下一页</a>
                        </li>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>

<%@ include file="public_resident_footer.jsp" %>