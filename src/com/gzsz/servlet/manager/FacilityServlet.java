package com.gzsz.servlet.manager;

import com.gzsz.entity.Facility;
import com.gzsz.entity.FacilityMaintenance;  // 需要提前创建该实体类
import com.gzsz.entity.Community;              // 需要提前创建该实体类
import com.gzsz.util.DBUtil;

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
import java.util.stream.Collectors;

@WebServlet("/manager/facility/*")
public class FacilityServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendRedirect(request.getContextPath() + "/manager/facility/list");
            return;
        }

        // 处理维保记录相关路径（二级路径）
        if (pathInfo.startsWith("/maintenance/")) {
            if ("/maintenance/list".equals(pathInfo)) {
                maintenanceList(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
            return;
        }

        // 原有的一级路径处理
        switch (pathInfo) {
            case "/list":
                list(request, response);
                break;
            case "/edit":
                showEditForm(request, response);
                break;
            case "/view":
                view(request, response);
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
            case "/changeStatus":
                changeStatus(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ------------------ 业务方法 ------------------

    private void list(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        Integer role = (Integer) session.getAttribute("role");
        System.out.println("=== list方法开始 ===");
        System.out.println("userId: " + userId + ", role: " + role);

        if (userId == null || role == null || role != 0) {
            System.out.println("权限验证失败，重定向到登录页");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");
        System.out.println("从session获取的communityIds: " + communityIds);

        if (communityIds == null || communityIds.isEmpty()) {
            System.out.println("communityIds为空，返回空列表");
            request.setAttribute("facilityList", new ArrayList<>());
            request.getRequestDispatcher("/manager_facility_manage.jsp").forward(request, response);
            return;
        }

        String type = request.getParameter("type");
        String statusParam = request.getParameter("status");
        String keyword = request.getParameter("keyword");
        int pageNo = 1;
        try {
            pageNo = Integer.parseInt(request.getParameter("page"));
        } catch (NumberFormatException ignored) {}
        int pageSize = 10;
        int offset = (pageNo - 1) * pageSize;

        System.out.println("筛选参数: type=" + type + ", status=" + statusParam + ", keyword=" + keyword + ", pageNo=" + pageNo);

        // 构建SQL
        StringBuilder sqlBuilder = new StringBuilder("SELECT * FROM facilities WHERE community_id IN (");
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) sqlBuilder.append(",");
            sqlBuilder.append("?");
        }
        sqlBuilder.append(")");
        List<Object> params = new ArrayList<>(communityIds);

        if (type != null && !type.trim().isEmpty()) {
            sqlBuilder.append(" AND facility_type = ?");
            params.add(type);
        }
        if (statusParam != null && !statusParam.trim().isEmpty() && !statusParam.equals("0")) {
            sqlBuilder.append(" AND status = ?");
            params.add(Integer.parseInt(statusParam));
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sqlBuilder.append(" AND (facility_name LIKE ? OR facility_code LIKE ? OR location LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }

        System.out.println("查询SQL: " + sqlBuilder.toString());
        System.out.println("参数列表: " + params);

        // 查询总数
        String countSql = sqlBuilder.toString().replaceFirst("SELECT \\*", "SELECT COUNT(*)");
        int totalRecords = 0;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(countSql)) {
            System.out.println("执行count查询，连接获取成功？" + (conn != null));
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            ResultSet rs = ps.executeQuery();
            if (rs.next()) totalRecords = rs.getInt(1);
            System.out.println("总记录数: " + totalRecords);
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("count查询异常: " + e.getMessage());
        }

        // 查询数据
        String dataSql = sqlBuilder.toString() + " ORDER BY create_time DESC LIMIT ?, ?";
        params.add(offset);
        params.add(pageSize);
        System.out.println("数据SQL: " + dataSql);
        System.out.println("完整参数列表: " + params);

        List<Facility> facilityList = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(dataSql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Facility f = new Facility();
                // 映射所有字段（确保与数据库列名一致）
                f.setId(rs.getInt("id"));
                f.setCommunityId(rs.getInt("community_id"));
                f.setFacilityCode(rs.getString("facility_code"));
                f.setFacilityName(rs.getString("facility_name"));
                f.setFacilityType(rs.getString("facility_type"));
                f.setBrand(rs.getString("brand"));
                f.setModel(rs.getString("model"));
                f.setLocation(rs.getString("location"));
                f.setInstallDate(rs.getDate("install_date"));
                f.setStatus(rs.getInt("status"));
                f.setWarrantyPeriod(rs.getDate("warranty_period"));
                f.setSupplier(rs.getString("supplier"));
                f.setSupplierPhone(rs.getString("supplier_phone"));
                f.setLastMaintainDate(rs.getDate("last_maintain_date"));
                f.setNextMaintainDate(rs.getDate("next_maintain_date"));
                f.setRemarks(rs.getString("remarks"));
                f.setCreateTime(rs.getTimestamp("create_time"));
                f.setUpdateTime(rs.getTimestamp("update_time"));
                f.setCreateBy(rs.getInt("create_by"));
                facilityList.add(f);
            }
            System.out.println("查询到设施数量: " + facilityList.size());
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("数据查询异常: " + e.getMessage());
        }

        request.setAttribute("facilityList", facilityList);
        request.setAttribute("currentPage", pageNo);
        request.setAttribute("totalPages", (int) Math.ceil((double) totalRecords / pageSize));
        request.setAttribute("type", type);
        request.setAttribute("status", statusParam);
        request.setAttribute("keyword", keyword);

        System.out.println("=== list方法结束，转发到JSP ===\n");
        request.getRequestDispatcher("/manager_facility_manage.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");

        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.isEmpty()) {
            int id = Integer.parseInt(idParam);
            Facility facility = getFacilityById(id);
            if (facility == null || !communityIds.contains(facility.getCommunityId())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("facility", facility);
        }
        // 获取小区列表用于下拉框
        request.setAttribute("communityList", getCommunitiesByIds(communityIds));
        request.getRequestDispatcher("/manager_facility_edit.jsp").forward(request, response);
    }

    private void view(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");

        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        int id = Integer.parseInt(idParam);
        Facility facility = getFacilityById(id);
        if (facility == null || !communityIds.contains(facility.getCommunityId())) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.setAttribute("facility", facility);
        request.getRequestDispatcher("/manager_facility_view.jsp").forward(request, response);
    }

    private void save(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");

        String idParam = request.getParameter("id");
        int communityId = Integer.parseInt(request.getParameter("communityId"));
        if (!communityIds.contains(communityId)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Facility facility = new Facility();
        facility.setCommunityId(communityId);
        facility.setFacilityCode(request.getParameter("facilityCode"));
        facility.setFacilityName(request.getParameter("facilityName"));
        facility.setFacilityType(request.getParameter("facilityType"));
        facility.setBrand(request.getParameter("brand"));
        facility.setModel(request.getParameter("model"));
        facility.setLocation(request.getParameter("location"));

        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        try {
            String install = request.getParameter("installDate");
            if (install != null && !install.isEmpty())
                facility.setInstallDate(sdf.parse(install));
            String warranty = request.getParameter("warrantyPeriod");
            if (warranty != null && !warranty.isEmpty())
                facility.setWarrantyPeriod(sdf.parse(warranty));
            String last = request.getParameter("lastMaintainDate");
            if (last != null && !last.isEmpty())
                facility.setLastMaintainDate(sdf.parse(last));
            String next = request.getParameter("nextMaintainDate");
            if (next != null && !next.isEmpty())
                facility.setNextMaintainDate(sdf.parse(next));
        } catch (Exception e) {
            e.printStackTrace();
        }

        facility.setSupplier(request.getParameter("supplier"));
        facility.setSupplierPhone(request.getParameter("supplierPhone"));
        facility.setStatus(Integer.parseInt(request.getParameter("status")));
        facility.setRemarks(request.getParameter("remarks"));

        boolean success;
        if (idParam == null || idParam.isEmpty()) {
            facility.setCreateBy(userId);
            success = insertFacility(facility);
        } else {
            facility.setId(Integer.parseInt(idParam));
            success = updateFacility(facility);
        }

        if (success) {
            response.sendRedirect(request.getContextPath() + "/manager/facility/list");
        } else {
            request.setAttribute("error", "保存失败，请重试");
            request.setAttribute("facility", facility);
            request.setAttribute("communityList", getCommunitiesByIds(communityIds));
            request.getRequestDispatcher("/manager_facility_edit.jsp").forward(request, response);
        }
    }

    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");
        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        int id = Integer.parseInt(idParam);

        if (!isFacilityInCommunities(id, communityIds)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String sql = "DELETE FROM facilities WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                response.sendRedirect(request.getContextPath() + "/manager/facility/list");
            } else {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void changeStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");
        Integer userId = (Integer) session.getAttribute("userId");

        String idParam = request.getParameter("id");
        String statusParam = request.getParameter("status");
        String remarks = request.getParameter("remarks");

        if (idParam == null || statusParam == null) {
            response.getWriter().write("{\"success\":false,\"message\":\"参数缺失\"}");
            return;
        }

        int id = Integer.parseInt(idParam);
        int newStatus = Integer.parseInt(statusParam);

        if (!isFacilityInCommunities(id, communityIds)) {
            response.getWriter().write("{\"success\":false,\"message\":\"无权操作此设施\"}");
            return;
        }

        String sql = "UPDATE facilities SET status = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, newStatus);
            ps.setInt(2, id);
            int rows = ps.executeUpdate();
            if (rows > 0) {
                insertMaintenanceLog(id, newStatus, remarks, userId);
                response.getWriter().write("{\"success\":true}");
            } else {
                response.getWriter().write("{\"success\":false,\"message\":\"更新失败\"}");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\":false,\"message\":\"数据库错误\"}");
        }
    }

    /**
     * 设施维保记录列表
     */
    private void maintenanceList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        @SuppressWarnings("unchecked")
        List<Integer> communityIds = (List<Integer>) session.getAttribute("communityIds");

        String facilityIdParam = request.getParameter("facilityId");
        if (facilityIdParam == null || facilityIdParam.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "缺少设施ID");
            return;
        }
        int facilityId = Integer.parseInt(facilityIdParam);

        // 检查该设施是否属于当前管理员管理的小区
        if (!isFacilityInCommunities(facilityId, communityIds)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看此设施的维保记录");
            return;
        }

        // 分页参数
        int pageNo = 1;
        try {
            pageNo = Integer.parseInt(request.getParameter("page"));
        } catch (NumberFormatException ignored) {}
        int pageSize = 10;
        int offset = (pageNo - 1) * pageSize;

        // 查询总数
        String countSql = "SELECT COUNT(*) FROM facility_maintenance WHERE facility_id = ?";
        int totalRecords = 0;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(countSql)) {
            ps.setInt(1, facilityId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) totalRecords = rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // 查询维保记录列表（按维保日期倒序）
        String dataSql = "SELECT * FROM facility_maintenance WHERE facility_id = ? ORDER BY maintenance_date DESC LIMIT ?, ?";
        List<FacilityMaintenance> maintenanceList = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(dataSql)) {
            ps.setInt(1, facilityId);
            ps.setInt(2, offset);
            ps.setInt(3, pageSize);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                FacilityMaintenance fm = new FacilityMaintenance();
                fm.setId(rs.getInt("id"));
                fm.setFacilityId(rs.getInt("facility_id"));
                fm.setMaintenanceDate(rs.getDate("maintenance_date"));
                fm.setMaintenanceType(rs.getString("maintenance_type"));
                fm.setDescription(rs.getString("description"));
                fm.setCost(rs.getBigDecimal("cost"));
                fm.setOperator(rs.getString("operator"));
                fm.setResult(rs.getString("result"));
                fm.setNextMaintenanceDate(rs.getDate("next_maintenance_date"));
                fm.setAttachments(rs.getString("attachments"));
                fm.setRemarks(rs.getString("remarks"));
                fm.setCreateTime(rs.getTimestamp("create_time"));
                fm.setCreateBy(rs.getInt("create_by"));
                maintenanceList.add(fm);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // 获取设施基本信息（用于页面标题等）
        Facility facility = getFacilityById(facilityId);

        request.setAttribute("facility", facility);
        request.setAttribute("maintenanceList", maintenanceList);
        request.setAttribute("currentPage", pageNo);
        request.setAttribute("totalPages", (int) Math.ceil((double) totalRecords / pageSize));
        request.setAttribute("facilityId", facilityId);

        request.getRequestDispatcher("/manager_facility_maintenance_list.jsp").forward(request, response);
    }

    // ------------------ 辅助方法 ------------------

    private Facility getFacilityById(int id) {
        String sql = "SELECT * FROM facilities WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Facility f = new Facility();
                f.setId(rs.getInt("id"));
                f.setCommunityId(rs.getInt("community_id"));
                f.setFacilityCode(rs.getString("facility_code"));
                f.setFacilityName(rs.getString("facility_name"));
                f.setFacilityType(rs.getString("facility_type"));
                f.setBrand(rs.getString("brand"));
                f.setModel(rs.getString("model"));
                f.setLocation(rs.getString("location"));
                f.setInstallDate(rs.getDate("install_date"));
                f.setStatus(rs.getInt("status"));
                f.setWarrantyPeriod(rs.getDate("warranty_period"));
                f.setSupplier(rs.getString("supplier"));
                f.setSupplierPhone(rs.getString("supplier_phone"));
                f.setLastMaintainDate(rs.getDate("last_maintain_date"));
                f.setNextMaintainDate(rs.getDate("next_maintain_date"));
                f.setRemarks(rs.getString("remarks"));
                f.setCreateTime(rs.getTimestamp("create_time"));
                f.setUpdateTime(rs.getTimestamp("update_time"));
                f.setCreateBy(rs.getInt("create_by"));
                return f;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private boolean insertFacility(Facility f) {
        String sql = "INSERT INTO facilities (community_id, facility_code, facility_name, facility_type, " +
                "brand, model, location, install_date, status, warranty_period, supplier, supplier_phone, " +
                "last_maintain_date, next_maintain_date, remarks, create_by) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int i = 1;
            ps.setInt(i++, f.getCommunityId());
            ps.setString(i++, f.getFacilityCode());
            ps.setString(i++, f.getFacilityName());
            ps.setString(i++, f.getFacilityType());
            ps.setString(i++, f.getBrand());
            ps.setString(i++, f.getModel());
            ps.setString(i++, f.getLocation());
            ps.setDate(i++, f.getInstallDate() == null ? null : new java.sql.Date(f.getInstallDate().getTime()));
            ps.setInt(i++, f.getStatus());
            ps.setDate(i++, f.getWarrantyPeriod() == null ? null : new java.sql.Date(f.getWarrantyPeriod().getTime()));
            ps.setString(i++, f.getSupplier());
            ps.setString(i++, f.getSupplierPhone());
            ps.setDate(i++, f.getLastMaintainDate() == null ? null : new java.sql.Date(f.getLastMaintainDate().getTime()));
            ps.setDate(i++, f.getNextMaintainDate() == null ? null : new java.sql.Date(f.getNextMaintainDate().getTime()));
            ps.setString(i++, f.getRemarks());
            ps.setInt(i++, f.getCreateBy());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean updateFacility(Facility f) {
        String sql = "UPDATE facilities SET community_id=?, facility_code=?, facility_name=?, facility_type=?, " +
                "brand=?, model=?, location=?, install_date=?, status=?, warranty_period=?, supplier=?, supplier_phone=?, " +
                "last_maintain_date=?, next_maintain_date=?, remarks=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int i = 1;
            ps.setInt(i++, f.getCommunityId());
            ps.setString(i++, f.getFacilityCode());
            ps.setString(i++, f.getFacilityName());
            ps.setString(i++, f.getFacilityType());
            ps.setString(i++, f.getBrand());
            ps.setString(i++, f.getModel());
            ps.setString(i++, f.getLocation());
            ps.setDate(i++, f.getInstallDate() == null ? null : new java.sql.Date(f.getInstallDate().getTime()));
            ps.setInt(i++, f.getStatus());
            ps.setDate(i++, f.getWarrantyPeriod() == null ? null : new java.sql.Date(f.getWarrantyPeriod().getTime()));
            ps.setString(i++, f.getSupplier());
            ps.setString(i++, f.getSupplierPhone());
            ps.setDate(i++, f.getLastMaintainDate() == null ? null : new java.sql.Date(f.getLastMaintainDate().getTime()));
            ps.setDate(i++, f.getNextMaintainDate() == null ? null : new java.sql.Date(f.getNextMaintainDate().getTime()));
            ps.setString(i++, f.getRemarks());
            ps.setInt(i++, f.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private boolean isFacilityInCommunities(int facilityId, List<Integer> communityIds) {
        String sql = "SELECT community_id FROM facilities WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, facilityId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int cid = rs.getInt("community_id");
                return communityIds.contains(cid);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private void insertMaintenanceLog(int facilityId, int newStatus, String remarks, int userId) {
        String sql = "INSERT INTO facility_maintenance (facility_id, maintenance_date, maintenance_type, description, create_by) " +
                "VALUES (?, CURDATE(), 'status_change', ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, facilityId);
            String desc = "状态变更为：" + getStatusText(newStatus);
            if (remarks != null && !remarks.trim().isEmpty()) {
                desc += "，备注：" + remarks;
            }
            ps.setString(2, desc);
            ps.setInt(3, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private String getStatusText(int status) {
        switch (status) {
            case 1: return "正常";
            case 2: return "维护中";
            case 3: return "故障";
            case 4: return "停用";
            case 5: return "已拆除";
            default: return "未知";
        }
    }

    /**
     * 根据小区ID列表查询小区信息（用于下拉框）
     */
    private List<Community> getCommunitiesByIds(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            return new ArrayList<>();
        }
        // 构建IN子句的占位符
        String placeholders = ids.stream().map(id -> "?").collect(Collectors.joining(","));
        String sql = "SELECT id, community_name FROM community WHERE id IN (" + placeholders + ")";
        List<Community> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < ids.size(); i++) {
                ps.setInt(i + 1, ids.get(i));
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Community c = new Community();
                c.setId(rs.getInt("id"));
                c.setCommunityName(rs.getString("community_name"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}