<%@ include file="public_manager_header_new.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="com.gzsz.entity.Notice" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%
    // 获取请求参数（筛选和分页）
    String noticeType = request.getParameter("noticeType");
    String status = request.getParameter("status");
    String keyword = request.getParameter("keyword");
    int pageNo = 1;
    try {
        pageNo = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException ignored) {}
    int pageSize = 10;
    int offset = (pageNo - 1) * pageSize;

    // 构建查询SQL
    StringBuilder sqlBuilder = new StringBuilder("SELECT * FROM notices WHERE 1=1");
    List<Object> params = new ArrayList<>();

    if (noticeType != null && !noticeType.trim().isEmpty()) {
        sqlBuilder.append(" AND notice_type = ?");
        params.add(noticeType);
    }
    if (status != null && !status.trim().isEmpty()) {
        sqlBuilder.append(" AND status = ?");
        params.add(status);
    }
    if (keyword != null && !keyword.trim().isEmpty()) {
        sqlBuilder.append(" AND (title LIKE ? OR content LIKE ?)");
        String like = "%" + keyword.trim() + "%";
        params.add(like);
        params.add(like);
    }

    // 查询总数
    String countSql = sqlBuilder.toString().replaceFirst("SELECT \\*", "SELECT COUNT(*)");
    int totalRecords = 0;
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(countSql)) {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        ResultSet rs = ps.executeQuery();
        if (rs.next()) totalRecords = rs.getInt(1);
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 查询当前页数据（按发布时间倒序）
    String dataSql = sqlBuilder.toString() + " ORDER BY publish_time DESC LIMIT ?, ?";
    params.add(offset);
    params.add(pageSize);
    List<Notice> noticeList = new ArrayList<>();
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(dataSql)) {
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        ResultSet rs = ps.executeQuery();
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
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // 存入 request 属性
    request.setAttribute("noticeList", noticeList);
    request.setAttribute("currentPage", pageNo);
    request.setAttribute("totalPages", (int) Math.ceil((double) totalRecords / pageSize));
    request.setAttribute("noticeType", noticeType);
    request.setAttribute("status", status);
    request.setAttribute("keyword", keyword);
%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-6">
            <h4>公告列表</h4>
        </div>
        <div class="col-md-6 text-end">
            <a href="${pageContext.request.contextPath}/manager/notice/edit" class="btn btn-primary">
                <i class="bx bx-plus"></i> 发布公告
            </a>
        </div>
    </div>

    <!-- 搜索筛选栏 -->
    <div class="card mb-3">
        <div class="card-body">
            <!-- 表单提交到当前 JSP 自身 -->
            <form id="searchForm" class="row g-3" method="get" action="${pageContext.request.contextPath}/manager_notice_list.jsp">
                <div class="col-md-3">
                    <label class="form-label">公告类型</label>
                    <select class="form-select" name="noticeType">
                        <option value="">全部</option>
                        <option value="general" ${param.noticeType == 'general' ? 'selected' : ''}>一般</option>
                        <option value="important" ${param.noticeType == 'important' ? 'selected' : ''}>重要</option>
                        <option value="emergency" ${param.noticeType == 'emergency' ? 'selected' : ''}>紧急</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label">状态</label>
                    <select class="form-select" name="status">
                        <option value="">全部</option>
                        <option value="published" ${param.status == 'published' ? 'selected' : ''}>已发布</option>
                        <option value="draft" ${param.status == 'draft' ? 'selected' : ''}>草稿</option>
                        <option value="expired" ${param.status == 'expired' ? 'selected' : ''}>已过期</option>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label">关键词</label>
                    <input type="text" class="form-control" name="keyword" placeholder="标题/内容" value="${param.keyword}">
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <button type="submit" class="btn btn-outline-secondary w-100">搜索</button>
                </div>
            </form>
        </div>
    </div>

    <!-- 公告列表表格 -->
    <div class="card">
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead class="table-light">
                <tr>
                    <th>ID</th>
                    <th>标题</th>
                    <th>类型</th>
                    <th>发布时间</th>
                    <th>过期时间</th>
                    <th>状态</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${noticeList}" var="n">
                    <tr>
                        <td>${n.id}</td>
                        <td>${n.title}</td>
                        <td>
                            <c:choose>
                                <c:when test="${n.noticeType == 'general'}">一般</c:when>
                                <c:when test="${n.noticeType == 'important'}">重要</c:when>
                                <c:when test="${n.noticeType == 'emergency'}">紧急</c:when>
                                <c:otherwise>${n.noticeType}</c:otherwise>
                            </c:choose>
                        </td>
                        <td><fmt:formatDate value="${n.publishTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td><fmt:formatDate value="${n.expireDate}" pattern="yyyy-MM-dd"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${n.status == 'published'}"><span class="badge bg-success">已发布</span></c:when>
                                <c:when test="${n.status == 'draft'}"><span class="badge bg-secondary">草稿</span></c:when>
                                <c:when test="${n.status == 'expired'}"><span class="badge bg-danger">已过期</span></c:when>
                                <c:otherwise>${n.status}</c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <a href="${pageContext.request.contextPath}/manager/notice/view?id=${n.id}" class="btn btn-sm btn-outline-primary" title="查看"><i class="bx bx-show"></i></a>
                            <a href="${pageContext.request.contextPath}/manager/notice/edit?id=${n.id}" class="btn btn-sm btn-outline-success" title="编辑"><i class="bx bx-edit"></i></a>
                            <a href="javascript:void(0)" onclick="deleteNotice(${n.id})" class="btn btn-sm btn-outline-danger" title="删除"><i class="bx bx-trash"></i></a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty noticeList}">
                    <tr><td colspan="7" class="text-center">暂无公告</td></tr>
                </c:if>
                </tbody>
            </table>
            <!-- 分页组件，链接指向 JSP 自身 -->
            <c:if test="${totalPages > 1}">
                <nav>
                    <ul class="pagination justify-content-center">
                        <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                            <a class="page-link" href="${pageContext.request.contextPath}/manager_notice_list.jsp?page=${currentPage-1}&noticeType=${noticeType}&status=${status}&keyword=${keyword}">上一页</a>
                        </li>
                        <c:forEach begin="1" end="${totalPages}" var="i">
                            <li class="page-item ${i == currentPage ? 'active' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/manager_notice_list.jsp?page=${i}&noticeType=${noticeType}&status=${status}&keyword=${keyword}">${i}</a>
                            </li>
                        </c:forEach>
                        <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                            <a class="page-link" href="${pageContext.request.contextPath}/manager_notice_list.jsp?page=${currentPage+1}&noticeType=${noticeType}&status=${status}&keyword=${keyword}">下一页</a>
                        </li>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>

<script>
    function deleteNotice(id) {
        if (confirm('确定要删除该公告吗？')) {
            $.post('${pageContext.request.contextPath}/manager/notice/delete', {id: id}, function(res) {
                if (res.success) {
                    location.reload();
                } else {
                    alert('删除失败：' + res.message);
                }
            }, 'json');
        }
    }
</script>

<%@ include file="public_manager_footer.jsp"%>