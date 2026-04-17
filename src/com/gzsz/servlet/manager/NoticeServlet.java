package com.gzsz.servlet.manager;

import com.gzsz.entity.Notice;
import com.gzsz.util.DBUtil;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/manager/notice/*")
public class NoticeServlet extends HttpServlet {

    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        switch (pathInfo) {
            case "/list":
                list(request, response);
                break;
            case "/edit":
                showEditForm(request, response);
                break;
            case "/view":
                showView(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        switch (pathInfo) {
            case "/save":
                save(request, response);
                break;
            case "/delete":
                delete(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ------------------ 业务方法 ------------------

    /**
     * 公告列表
     */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取请求参数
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

        // 转发到 JSP
        request.getRequestDispatcher("/manager_notice_list.jsp").forward(request, response);
    }

    /**
     * 显示编辑表单（新增或编辑）
     */
    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.isEmpty()) {
            // 编辑：根据ID加载公告
            int id = Integer.parseInt(idParam);
            Notice notice = getNoticeById(id);
            if (notice == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("notice", notice);
        }
        // 转发到编辑页面
        request.getRequestDispatcher("/manager_notice_edit.jsp").forward(request, response);
    }

    /**
     * 显示公告详情
     */
    private void showView(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        int id = Integer.parseInt(idParam);
        Notice notice = getNoticeById(id);
        if (notice == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("notice", notice);
        request.getRequestDispatcher("/manager_notice_view.jsp").forward(request, response);
    }

    /**
     * 保存公告（新增或更新）
     */
    private void save(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String noticeType = request.getParameter("noticeType");
        String expireDateStr = request.getParameter("expireDate");
        String status = request.getParameter("status");

        // 简单校验
        if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
            request.setAttribute("error", "标题和内容不能为空");
            request.getRequestDispatcher("/manager_notice_edit.jsp").forward(request, response);
            return;
        }

        Notice notice = new Notice();
        notice.setTitle(title.trim());
        notice.setContent(content.trim());
        notice.setNoticeType(noticeType != null ? noticeType : "general");
        notice.setStatus(status != null ? status : "draft");
        notice.setPublishBy(userId);

        // 处理过期时间
        if (expireDateStr != null && !expireDateStr.isEmpty()) {
            try {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                java.util.Date expireDate = sdf.parse(expireDateStr);
                notice.setExpireDate(new java.sql.Date(expireDate.getTime()));
            } catch (Exception e) {
                e.printStackTrace();
                notice.setExpireDate(null);
            }
        } else {
            notice.setExpireDate(null);
        }

        boolean success;
        if (idParam == null || idParam.isEmpty()) {
            // 新增
            notice.setPublishTime(new Timestamp(System.currentTimeMillis()));
            success = insertNotice(notice);
        } else {
            // 更新
            notice.setId(Integer.parseInt(idParam));
            success = updateNotice(notice);
        }

        if (success) {
            response.sendRedirect(request.getContextPath() + "/manager/notice/list");
        } else {
            request.setAttribute("error", "保存失败，请重试");
            request.setAttribute("notice", notice);
            request.getRequestDispatcher("/manager_notice_edit.jsp").forward(request, response);
        }
    }

    /**
     * 删除公告（AJAX）
     */
    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.getWriter().write("{\"success\":false,\"message\":\"参数缺失\"}");
            return;
        }
        int id = Integer.parseInt(idParam);

        String sql = "DELETE FROM notices WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                response.getWriter().write("{\"success\":true}");
            } else {
                response.getWriter().write("{\"success\":false,\"message\":\"公告不存在\"}");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\":false,\"message\":\"数据库错误\"}");
        }
    }

    // ------------------ 辅助方法 ------------------

    private Notice getNoticeById(int id) {
        String sql = "SELECT * FROM notices WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Notice n = new Notice();
                n.setId(rs.getInt("id"));
                n.setTitle(rs.getString("title"));
                n.setContent(rs.getString("content"));
                n.setNoticeType(rs.getString("notice_type"));
                n.setPublishBy(rs.getInt("publish_by"));
                n.setPublishTime(rs.getTimestamp("publish_time"));
                n.setExpireDate(rs.getDate("expire_date"));
                n.setStatus(rs.getString("status"));
                return n;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private boolean insertNotice(Notice n) {
        String sql = "INSERT INTO notices (title, content, notice_type, publish_by, publish_time, expire_date, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int i = 1;
            ps.setString(i++, n.getTitle());
            ps.setString(i++, n.getContent());
            ps.setString(i++, n.getNoticeType());
            ps.setInt(i++, n.getPublishBy());
            ps.setTimestamp(i++, n.getPublishTime() != null ? new Timestamp(n.getPublishTime().getTime()) : null);
            ps.setDate(i++, n.getExpireDate() != null ? new java.sql.Date(n.getExpireDate().getTime()) : null);
            ps.setString(i++, n.getStatus());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean updateNotice(Notice n) {
        String sql = "UPDATE notices SET title=?, content=?, notice_type=?, expire_date=?, status=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int i = 1;
            ps.setString(i++, n.getTitle());
            ps.setString(i++, n.getContent());
            ps.setString(i++, n.getNoticeType());
            ps.setDate(i++, n.getExpireDate() != null ? new java.sql.Date(n.getExpireDate().getTime()) : null);
            ps.setString(i++, n.getStatus());
            ps.setInt(i++, n.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}