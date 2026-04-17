package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;

@WebServlet("/ManagerResidentServlet")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 15
)
public class ManagerResidentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        if ("addResident".equals(action)) {
            handleAddResident(request, response);
        } else {
            response.sendRedirect("manager_resident_add.jsp");
        }
    }

    private void handleAddResident(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer communityId = (Integer) session.getAttribute("communityId");
        if (communityId == null) {
            request.setAttribute("error", "您未关联任何小区，请联系管理员");
            request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
            return;
        }

        // 获取表单参数
        String ownerName = request.getParameter("ownerName");
        String genderStr = request.getParameter("gender");
        String idCard = request.getParameter("idCard");
        String birthDate = request.getParameter("birthDate");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String wechat = request.getParameter("wechat");
        String emergencyContact = request.getParameter("emergencyContact");
        String emergencyPhone = request.getParameter("emergencyPhone");
        String nationality = request.getParameter("nationality");
        String address = request.getParameter("address");
        String maritalStatus = request.getParameter("maritalStatus");
        String education = request.getParameter("education");
        String occupation = request.getParameter("occupation");
        String buildingNo = request.getParameter("buildingNo");
        String unitNo = request.getParameter("unitNo");
        String floorNo = request.getParameter("floorNo");
        String roomNo = request.getParameter("roomNo");
        String roomType = request.getParameter("roomType");
        String areaStr = request.getParameter("area");
        String roomStatus = request.getParameter("roomStatus");
        String moveInDate = request.getParameter("moveInDate");
        String contractStartDate = request.getParameter("contractStartDate");
        String contractEndDate = request.getParameter("contractEndDate");
        String ownershipType = request.getParameter("ownershipType");
        String propertyRightNo = request.getParameter("propertyRightNo");
        String remark = request.getParameter("remark");

        // 转换性别
        int gender = 0;
        if ("男".equals(genderStr)) {
            gender = 1;
        } else if ("女".equals(genderStr)) {
            gender = 2;
        }

        // 必填校验
        if (ownerName == null || ownerName.trim().isEmpty() ||
                phone == null || phone.trim().isEmpty() ||
                idCard == null || idCard.trim().isEmpty() ||
                buildingNo == null || buildingNo.trim().isEmpty() ||
                roomNo == null || roomNo.trim().isEmpty() ||
                moveInDate == null || moveInDate.trim().isEmpty()) {
            request.setAttribute("error", "带*号为必填项，请完整填写");
            request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
            return;
        }

        // 根据手机号查找用户
        Integer userId = DBUtil.getUserIdByPhone(phone);
        if (userId == null) {
            request.setAttribute("error", "该手机号尚未注册，请业主先完成账号注册");
            request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 检查业主是否已存在
            int ownerId = -1;
            String checkOwnerSql = "SELECT id FROM owner WHERE user_id = ?";
            pstmt = conn.prepareStatement(checkOwnerSql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                ownerId = rs.getInt("id");
                // 更新业主信息
                String updateOwnerSql = "UPDATE owner SET name=?, gender=?, id_card=?, birth_date=?, phone=?, email=?, wechat=?, " +
                        "emergency_contact=?, emergency_phone=?, nationality=?, address=?, marital_status=?, education=?, " +
                        "occupation=?, remark=?, update_time=NOW() WHERE id=?";
                pstmt = conn.prepareStatement(updateOwnerSql);
                pstmt.setString(1, ownerName);
                pstmt.setInt(2, gender);
                pstmt.setString(3, idCard);
                pstmt.setDate(4, birthDate != null && !birthDate.isEmpty() ? Date.valueOf(birthDate) : null);
                pstmt.setString(5, phone);
                pstmt.setString(6, email);
                pstmt.setString(7, wechat);
                pstmt.setString(8, emergencyContact);
                pstmt.setString(9, emergencyPhone);
                pstmt.setString(10, nationality);
                pstmt.setString(11, address);
                pstmt.setString(12, maritalStatus);
                pstmt.setString(13, education);
                pstmt.setString(14, occupation);
                pstmt.setString(15, remark);
                pstmt.setInt(16, ownerId);
                pstmt.executeUpdate();
            } else {
                // 插入业主信息
                String insertOwnerSql = "INSERT INTO owner (user_id, name, gender, id_card, birth_date, phone, email, wechat, " +
                        "emergency_contact, emergency_phone, nationality, address, marital_status, education, occupation, " +
                        "remark, create_time, update_time) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,NOW(),NOW())";
                pstmt = conn.prepareStatement(insertOwnerSql, Statement.RETURN_GENERATED_KEYS);
                pstmt.setInt(1, userId);
                pstmt.setString(2, ownerName);
                pstmt.setInt(3, gender);
                pstmt.setString(4, idCard);
                pstmt.setDate(5, birthDate != null && !birthDate.isEmpty() ? Date.valueOf(birthDate) : null);
                pstmt.setString(6, phone);
                pstmt.setString(7, email);
                pstmt.setString(8, wechat);
                pstmt.setString(9, emergencyContact);
                pstmt.setString(10, emergencyPhone);
                pstmt.setString(11, nationality);
                pstmt.setString(12, address);
                pstmt.setString(13, maritalStatus);
                pstmt.setString(14, education);
                pstmt.setString(15, occupation);
                pstmt.setString(16, remark);
                pstmt.executeUpdate();
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    ownerId = rs.getInt(1);
                }
            }

            if (ownerId == -1) {
                throw new SQLException("无法获取业主ID");
            }

            // 处理房屋信息
            String houseNo = communityId + "-" + buildingNo + (unitNo != null && !unitNo.isEmpty() ? "-" + unitNo : "") + "-" + roomNo;

            String checkHouseSql = "SELECT id FROM houses WHERE community_id = ? AND building_no = ? AND (unit_no = ? OR (? IS NULL AND unit_no IS NULL)) AND room_no = ?";
            pstmt = conn.prepareStatement(checkHouseSql);
            pstmt.setInt(1, communityId);
            pstmt.setString(2, buildingNo);
            pstmt.setString(3, unitNo);
            pstmt.setString(4, unitNo);
            pstmt.setString(5, roomNo);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                int houseId = rs.getInt("id");
                String updateHouseSql = "UPDATE houses SET owner_id = ?, update_time = NOW() WHERE id = ?";
                pstmt = conn.prepareStatement(updateHouseSql);
                pstmt.setInt(1, ownerId);
                pstmt.setInt(2, houseId);
                pstmt.executeUpdate();
            } else {
                String insertHouseSql = "INSERT INTO houses (house_no, building_no, unit_no, room_no, address, area, house_type, " +
                        "status, monthly_fee, owner_id, community_id, create_time, update_time) VALUES (?,?,?,?,?,?,?,?,?,?,?,NOW(),NOW())";
                pstmt = conn.prepareStatement(insertHouseSql);
                pstmt.setString(1, houseNo);
                pstmt.setString(2, buildingNo);
                pstmt.setString(3, unitNo);
                pstmt.setString(4, roomNo);
                String fullAddress = (address != null && !address.isEmpty()) ? address : communityId + "小区" + buildingNo + (unitNo != null ? unitNo + "单元" : "") + roomNo + "室";
                pstmt.setString(5, fullAddress);
                BigDecimal area = (areaStr != null && !areaStr.isEmpty()) ? new BigDecimal(areaStr) : null;
                pstmt.setBigDecimal(6, area);
                pstmt.setString(7, roomType);
                pstmt.setString(8, roomStatus);
                pstmt.setBigDecimal(9, BigDecimal.ZERO);
                pstmt.setInt(10, ownerId);
                pstmt.setInt(11, communityId);
                pstmt.executeUpdate();
            }

            conn.commit();

            // 成功：先转发到入住办理页面，显示成功消息，然后自动跳转到业主列表
            request.setAttribute("success", "已办理成功");
            request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            request.setAttribute("error", "请检查业主手机号是否正确或查看其他信息是否有误");
            request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}