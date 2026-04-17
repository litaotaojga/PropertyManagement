package com.gzsz.servlet;

import com.gzsz.dao.CommunityDAO;
import com.gzsz.bean.Community;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Date;

@WebServlet("/CommunityServlet")
public class CommunityServlet extends HttpServlet {
    private CommunityDAO communityDAO = new CommunityDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String method = request.getParameter("method");
        PrintWriter out = response.getWriter();
        StringBuilder jsonResponse = new StringBuilder();

        try {
            if ("toggleStatus".equals(method)) {
                handleToggleStatus(request, jsonResponse);
            } else if ("delete".equals(method)) {
                handleDelete(request, jsonResponse);
            } else if ("add".equals(method)) {
                handleAdd(request, jsonResponse);
            } else if ("update".equals(method)) {
                handleUpdate(request, jsonResponse);
            } else {
                jsonResponse.append("{\"success\":false,\"message\":\"无效的操作方法\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.append("{\"success\":false,\"message\":\"系统错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }

        out.print(jsonResponse.toString());
        out.flush();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    private void handleToggleStatus(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            int status = Integer.parseInt(request.getParameter("status"));
            boolean success = communityDAO.toggleStatus(id, status);

            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "状态更新成功" : "状态更新失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleDelete(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            boolean success = communityDAO.deleteCommunity(id);

            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "删除成功" : "删除失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleAdd(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            Community community = extractCommunityFromRequest(request);
            // 获取当前登录用户ID（如果session中有）
            HttpSession session = request.getSession(false);
            if (session != null && session.getAttribute("userId") != null) {
                community.setAdminId((Integer) session.getAttribute("userId"));
            } else {
                community.setAdminId(0); // 默认0表示系统或未知
            }
            // 设置新增时的默认统计值
            community.setTotalBuildings(0);
            community.setTotalRooms(0);
            community.setTotalResidents(0);
            community.setTotalArea(0.0);
            community.setCreateTime(new Date());
            community.setUpdateTime(new Date());

            boolean success = communityDAO.addCommunity(community);

            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "添加成功" : "添加失败")
                    .append("\"}");
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleUpdate(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Community existing = communityDAO.getCommunityById(id);
            if (existing == null) {
                jsonResponse.append("{\"success\":false,\"message\":\"小区不存在\"}");
                return;
            }
            // 从表单提取数据覆盖现有对象（只更新可编辑字段）
            Community formData = extractCommunityFromRequest(request);
            existing.setCommunityName(formData.getCommunityName());
            existing.setAddress(formData.getAddress());
            existing.setCity(formData.getCity());
            existing.setDistrict(formData.getDistrict());
            existing.setPropertyCompany(formData.getPropertyCompany());
            existing.setPropertyFee(formData.getPropertyFee());
            existing.setContactPerson(formData.getContactPerson());
            existing.setContactPhone(formData.getContactPhone());
            existing.setDescription(formData.getDescription());
            existing.setStatus(formData.getStatus());
            existing.setUpdateTime(new Date());
            // 其他字段（统计信息、adminId等）保持不变

            boolean success = communityDAO.updateCommunity(existing);

            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "更新成功" : "更新失败")
                    .append("\"}");
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private Community extractCommunityFromRequest(HttpServletRequest request) {
        Community community = new Community();
        community.setCommunityName(request.getParameter("communityName"));
        community.setAddress(request.getParameter("address"));
        community.setCity(request.getParameter("city"));
        community.setDistrict(request.getParameter("district"));
        community.setPropertyCompany(request.getParameter("propertyCompany"));
        String propertyFeeStr = request.getParameter("propertyFee");
        if (propertyFeeStr != null && !propertyFeeStr.trim().isEmpty()) {
            community.setPropertyFee(Double.parseDouble(propertyFeeStr));
        } else {
            community.setPropertyFee(0.0);
        }
        community.setContactPerson(request.getParameter("contactPerson"));
        community.setContactPhone(request.getParameter("contactPhone"));
        community.setDescription(request.getParameter("description"));
        String statusStr = request.getParameter("status");
        if (statusStr != null && !statusStr.trim().isEmpty()) {
            community.setStatus(Integer.parseInt(statusStr));
        } else {
            community.setStatus(1); // 默认启用
        }
        // 其他字段（id, adminId, 统计等）在此不设置
        return community;
    }

    private String escapeJson(String input) {
        if (input == null) return "";
        return input.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t")
                .replace("/", "\\/");
    }
}